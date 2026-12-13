`timescale 1ns / 1ps

module unified_buffer_rx(
    input wire clk,
    input wire rst,
    input wire tick_write,   // 2MHz fast burst clock
    input wire write_en,     // Active when synced
    input wire [10:0] rx_count, // 0 to 499
    input wire [7:0] din,
    input wire tick_read,    // 500kHz continuous read clock
    output reg [31:0] dout
    );

    reg [31:0] bank0 [0:124];
    reg [31:0] bank1 [0:124];
    reg active_write_bank;
    reg active_read_bank;
    reg [6:0] read_addr;

    integer i;
    initial begin
        for (i = 0; i < 125; i = i + 1) begin
            bank0[i] = 0;
            bank1[i] = 0;
        end
    end

    wire [1:0] channel = (rx_count < 125) ? 2'd0 :
                         (rx_count < 250) ? 2'd1 :
                         (rx_count < 375) ? 2'd2 : 2'd3;
    wire [6:0] index =   (rx_count < 125) ? rx_count :
                         (rx_count < 250) ? rx_count - 125 :
                         (rx_count < 375) ? rx_count - 250 : rx_count - 375;

    // 2MHz burst writer
    always @(posedge clk) begin
        if (rst) begin
            active_write_bank <= 0;
        end else if (tick_write && write_en) begin
            if (active_write_bank == 0) begin
                case(channel)
                    2'd0: bank0[index][31:24] <= din;
                    2'd1: bank0[index][23:16] <= din;
                    2'd2: bank0[index][15:8]  <= din;
                    2'd3: bank0[index][7:0]   <= din;
                endcase
            end else begin
                case(channel)
                    2'd0: bank1[index][31:24] <= din;
                    2'd1: bank1[index][23:16] <= din;
                    2'd2: bank1[index][15:8]  <= din;
                    2'd3: bank1[index][7:0]   <= din;
                endcase
            end
            
            // Swap write bank when full frame is received
            if (rx_count == 499) begin
                active_write_bank <= ~active_write_bank;
            end
        end
    end

    // 500kHz continuous reader
    always @(posedge clk) begin
        if (rst) begin
            read_addr <= 0;
            active_read_bank <= 0; // Fix: Start at 0 to avoid read-while-write conflict (writer starts at 1)
            dout <= 32'd0;
        end else if (tick_read) begin
            if (active_read_bank == 0)
                dout <= bank0[read_addr];
            else
                dout <= bank1[read_addr];

            if (read_addr == 124) begin
                read_addr <= 0;
                active_read_bank <= ~active_read_bank;
            end else begin
                read_addr <= read_addr + 1;
            end
        end
    end

endmodule
