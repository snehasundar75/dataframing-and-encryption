//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 16.06.2026 15:31:25
// Design Name: 
// Module Name: tb_dds
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module tb_dds;

    reg clk;
    reg tick_500k;
    
    reg rst;
    reg [7:0] tick_counter;
    
    wire [7:0] sig_50k;
    wire [7:0] sig_10k;

    dds_signal_generator_wrapper uut (
        .clk(clk),
        .tick_500k(tick_500k),
        .sig_50k(sig_50k),
        .sig_10k(sig_10k)
    );

    always #5 clk = ~clk;
    always @(posedge clk) begin
        if (rst) begin
            tick_counter <= 0;
            tick_500k <= 0;
        end else begin
            if (tick_counter == 199) begin
                tick_counter <= 0;
                tick_500k <= 1;
            end else begin
                tick_counter <= tick_counter + 1;
                tick_500k <= 0;
            end
        end
    end

    integer file_id;
    initial begin
        clk = 0;
        rst = 1;
        
        file_id = $fopen("dds_blockdesign_output.txt", "w");
        $fdisplay(file_id, "Time_us,Sig_50k,Sig_10k");

        #100;
        rst = 0;

        #2000000; 
        
        $fclose(file_id);
        $finish;
    end

    always @(posedge clk) begin
        if (tick_500k && !rst) begin
            $fdisplay(file_id, "%f, %d, %d", $time/1000.0, sig_50k, sig_10k);
        end
    end

endmodule