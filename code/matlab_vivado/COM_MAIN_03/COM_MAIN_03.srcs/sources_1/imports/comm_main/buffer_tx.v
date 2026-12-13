`timescale 1ns / 1ps

module unified_buffer_tx(
    input wire clk,
    input wire rst,
    input wire tick_write,   // 500kHz continuous
    input wire [31:0] din,   // {sig_50k, sig_10k, dc_high, dc_low}
    input wire tick_read,    // 2MHz fast burst clock
    input wire [10:0] master_count, // 0 to 499
    output reg [7:0] dout
    );
    
    reg [31:0] bank0 [0:124];
    reg [31:0] bank1 [0:124];
    reg active_write_bank;
    reg active_read_bank;
    reg [6:0] write_addr;

    integer i;
    initial begin
        for (i = 0; i < 125; i = i + 1) begin
            bank0[i] = 0;
            bank1[i] = 0;
        end
    end

    // 500kHz continuous writer
    always @(posedge clk) begin
        if (rst) begin
            write_addr <= 0;
            active_write_bank <= 0;
        end else if (tick_write) begin
            if (active_write_bank == 0)
                bank0[write_addr] <= din;
            else
                bank1[write_addr] <= din;

            if (write_addr == 124) begin
                write_addr <= 0;
                active_write_bank <= ~active_write_bank;
            end else begin
                write_addr <= write_addr + 1;
            end
        end
    end

    // Determine exactly which channel and index we are pre-fetching for
    wire [10:0] next_mc = (master_count == 499) ? 11'd0 : master_count + 1;
    wire [1:0] channel = (next_mc < 125) ? 2'd0 :
                         (next_mc < 250) ? 2'd1 :
                         (next_mc < 375) ? 2'd2 : 2'd3;
    wire [6:0] index =   (next_mc < 125) ? next_mc :
                         (next_mc < 250) ? next_mc - 125 :
                         (next_mc < 375) ? next_mc - 250 : next_mc - 375;

    reg current_bank;

    // 2MHz burst reader
    always @(posedge clk) begin
        if (rst) begin
            active_read_bank <= 0; // Starts at 0 so it swaps to 1 on the very first mc=499 tick!
            dout <= 0;
        end else if (tick_read) begin
            // We swap read bank right as we finish reading master_count 499
            if (master_count == 499) begin
                current_bank = ~active_read_bank;
                active_read_bank <= current_bank;
            end else begin
                current_bank = active_read_bank;
            end
            
            if (current_bank == 0) begin
                case(channel)
                    2'd0: dout <= bank0[index][31:24];
                    2'd1: dout <= bank0[index][23:16];
                    2'd2: dout <= bank0[index][15:8];
                    2'd3: dout <= bank0[index][7:0];
                endcase
            end else begin
                case(channel)
                    2'd0: dout <= bank1[index][31:24];
                    2'd1: dout <= bank1[index][23:16];
                    2'd2: dout <= bank1[index][15:8];
                    2'd3: dout <= bank1[index][7:0];
                endcase
            end
        end
    end

endmodule
