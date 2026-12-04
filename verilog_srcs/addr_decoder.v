`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/01/2026 03:57:02 PM
// Design Name: 
// Module Name: addr_decoder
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


module addr_decoder(
    input [15:0] addr,
    input addr_valid,
    output [9:0] tag,
    output [1:0] byte_offset, line, word
    );
        assign tag = addr_valid ? addr[15:6] : 10'b0;
        assign line = addr_valid ? addr[5:4] : 2'b0;
        assign word = addr_valid ? addr[3:2] : 2'b0;
        assign byte_offset = addr_valid ? addr[1:0] : 2'b0;
endmodule
