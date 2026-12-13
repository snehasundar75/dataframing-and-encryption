`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// buffer_rx.v
// Ping-Pong FIFO Receive Buffer - 500 samples (1ms frame at 500kHz)
// Writer: 1.25MHz fast burst from demultiplexer
// Reader: 500kHz continuous output to reconstruction
//////////////////////////////////////////////////////////////////////////////////

module buffer_rx(
    input wire clk,
    input wire rst,
    input wire tick_write,   // 1.25MHz fast burst clock
    input wire write_en,     // High for 500 ticks
    input wire [7:0] din,
    input wire tick_read,    // 500kHz continuous read clock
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

    // 1.25MHz burst writer
    always @(posedge clk) begin
        if (rst) begin
            write_addr <= 0;
            active_write_bank <= 0;
        end else if (tick_write) begin
            if (write_en) begin
                if (active_write_bank == 0)
                    bank0[write_addr] <= din;
                else
                    bank1[write_addr] <= din;

                if (write_addr == 499) begin
                    write_addr <= 0;
                    active_write_bank <= ~active_write_bank;
                end else begin
                    write_addr <= write_addr + 1;
                end
            end else begin
                write_addr <= 0;
            end
        end
    end

    // 500kHz continuous reader
    always @(posedge clk) begin
        if (rst) begin
            read_addr <= 0;
            active_read_bank <= 1; // Start reading bank 1 while bank 0 is written
            dout <= 8'd0;
        end else if (tick_read) begin
            if (active_read_bank == 0)
                dout <= bank0[read_addr];
            else
                dout <= bank1[read_addr];

            if (read_addr == 499) begin
                read_addr <= 0;
                active_read_bank <= ~active_read_bank;
            end else begin
                read_addr <= read_addr + 1;
            end
        end
    end

endmodule
