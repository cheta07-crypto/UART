`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10.12.2026 10:39:42
// Design Name: 
// Module Name: uart_top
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


module uart_top(
input clk,reset,send,
input [7:0] data,
output [7:0] data_out,
output error
    );
    wire tx;
    uart_tx dut1 (.clk(clk),.reset(reset),.data(data),.send(send),.tx(tx),.busy());
    uart_rx dut2 (.clk(clk),.reset(reset),.data(data_out),.rx(tx),.error(error));
endmodule
