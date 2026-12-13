`timescale 1ns / 1ps


module aes_ctr_wrapper (
    input wire clk,
    input wire rst,
    input wire tick_clk,
    input wire [7:0] stream_in,    
    output reg [7:0] stream_out    
);

    //  The 128-bit Secret Key 
    wire [127:0] secret_key = 128'h00112233445566778899AABBCCDDEEFF;

    // . The 128-bit Counter 
    reg [127:0] counter;

    //  The 128-bit  Output 
    wire [127:0] aes_noise_block;

    reg [3:0] byte_index;

    reg aes_start;
    wire aes_done;

    aes_128 my_aes_engine (
        .clk(clk),
        .rst(rst),
        .start(aes_start),           
        .plaintext(counter),         //  COUNTER to the plaintext port
        .key(secret_key),
        .encrypt(1'b1),              //  Always Encrypt
        .ciphertext(aes_noise_block),
        .done(aes_done)
    );

    wire [7:0] current_noise_byte;
    assign current_noise_byte = aes_noise_block[(byte_index * 8) +: 8];

    always @(posedge clk) begin
        if (rst) begin
            counter <= 128'd0;
            byte_index <= 4'd0;
            stream_out <= 8'd0;
            aes_start <= 1'b1;  
        end else begin
            
            if (aes_start) begin
                aes_start <= 1'b0;
            end

            if (tick_clk) begin
                
                stream_out <= stream_in ^ current_noise_byte;
                
                if (byte_index == 15) begin
                    byte_index <= 0;           
                    counter <= counter + 1;    
                    aes_start <= 1'b1;        
                end else begin
                    byte_index <= byte_index + 1; 
                end
                
            end
        end
    end

endmodule