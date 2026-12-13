`timescale 1ns / 1ps


module aes_ctr_wrapper (
    input wire clk,
    input wire rst,
    input wire tick_aes,
    input wire [7:0] stream_in,    // The 8-bit plaintext sine wave from DDS
    output reg [7:0] stream_out    // The 8-bit encrypted ciphertext
);

    // The 128-bit Secret Key 
    wire [127:0] secret_key = 128'h00112233445566778899AABBCCDDEEFF;

    // The 128-bit Counter (Increments every 16 samples)
    reg [127:0] counter;

    // The 128-bit AES Output (The secure random noise block)
    wire [127:0] aes_noise_block;

    // The Tracker (Counts 0 to 15 to track which byte of noise we are using)
    reg [3:0] byte_index;

    // AES Engine Control Signals
    reg aes_start;
    wire aes_done;

    aes_128 my_aes_engine (
        .clk(clk),
        .rst(rst),
        .start(aes_start),           // The trigger pulse
        .plaintext(counter),         // We feed the COUNTER to the plaintext port
        .key(secret_key),
        .encrypt(1'b1),              // Always Encrypt
        .ciphertext(aes_noise_block),// the noise block
        .done(aes_done)
    );

    wire [7:0] current_noise_byte;
    assign current_noise_byte = aes_noise_block[(byte_index * 8) +: 8];

    always @(posedge clk) begin
        if (rst) begin
            counter <= 128'd0;
            byte_index <= 4'd0;
            stream_out <= 8'd0;
            aes_start <= 1'b1;  // Trigger the very first encryption block
        end else begin
            
            // Turn off the start pulse immediately so the AES engine can run
            if (aes_start) begin
                aes_start <= 1'b0;
            end

            if (tick_aes) begin
                
                // 1. The Encryption: XOR the incoming wave with the noise byte
                stream_out <= stream_in ^ current_noise_byte;
                
                // 2. Advance the tracker
                if (byte_index == 15) begin
                    byte_index <= 0;           // Reset tracker
                    counter <= counter + 1;    // Advance the Counter
                    aes_start <= 1'b1;      
                end else begin
                    byte_index <= byte_index + 1; // Move to the next noise byte
                end
                
            end
        end
    end

endmodule