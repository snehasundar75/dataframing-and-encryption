`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// buffer_tx.v
// Ping-Pong FIFO Transmit Buffer - 500 samples (1ms frame at 500kHz)
// Writer: 500kHz continuous DDS input
// Reader: 1.25MHz fast burst output to multiplexer
//////////////////////////////////////////////////////////////////////////////////

module buffer_tx(
    input wire clk,
    input wire rst,
    input wire tick_write,   // 500kHz continuous
    input wire [7:0] din,
    input wire tick_read,    // 1.25MHz fast burst clock
    input wire read_en,      // High for 500 ticks
    output reg [7:0] dout
    );
    
    reg [7:0] bank0 [0:499];
    reg [7:0] bank1 [0:499];
    reg active_write_bank;
    reg active_read_bank;
    reg [8:0] write_addr;
    reg [8:0] read_addr;

    // Initialize banks to 0 to prevent 'X' states during the first frame
    integer i;
    initial begin
        for (i = 0; i < 500; i = i + 1) begin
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

            if (write_addr == 499) begin
                write_addr <= 0;
                active_write_bank <= ~active_write_bank; // Swap banks every 500 samples
            end else begin
                write_addr <= write_addr + 1;
            end
        end
    end

    // 1.25MHz burst reader
    always @(posedge clk) begin
        if (rst) begin
            read_addr <= 0;
            active_read_bank <= 1; // Start reading from bank 1 while bank 0 fills
            dout <= 0;
        end else if (tick_read) begin
            if (read_en) begin
                if (active_read_bank == 0)
                    dout <= bank0[read_addr];
                else
                    dout <= bank1[read_addr];

                if (read_addr == 499) begin
                    read_addr <= 0;
                    active_read_bank <= ~active_read_bank; // Swap read bank when burst finishes
                end else begin
                    read_addr <= read_addr + 1;
                end
            end else begin
                read_addr <= 0;
            end
        end
    end

endmodule
