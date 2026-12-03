`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03.12.2026 15:53:28
// Design Name: 
// Module Name: uart_tx_tb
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


module uart_tx_tb();
reg clk,reset,start;
reg [7:0] data;
wire tx;

uart_tx dut(clk,reset,data,start,tx);

initial begin
clk = 0;
end
always #52 clk = ~clk;

initial begin
        $monitor("Time=%0t | clk=%b reset=%b start=%b | data=%b tx=%b", 
                 $time, clk, reset, start, data, tx);
    end
    
initial begin
data = 8'b11001100;
reset = 1;
start = 0;
#104;
reset = 0;
#104;
start = 1;
#104;
start = 0;
#1040 $finish;
end
endmodule
