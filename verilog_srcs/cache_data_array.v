`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/01/2026 04:27:57 PM
// Design Name: 
// Module Name: cache_data_array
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


module cache_data_array(
    input clk, 
    input [1:0] read_line, read_word,
    input install_en,
    input [1:0] install_index,
    input [127:0] install_block,
    output [31:0] read_data
    );
    reg [31:0] cache_mem [0:3][0:3];
    
    assign read_data = cache_mem[read_line][read_word];
    
    always @(posedge clk) begin
        if (install_en) begin
            cache_mem[install_index][0] <= install_block[31:0];
            cache_mem[install_index][1] <= install_block[63:32];
            cache_mem[install_index][2] <= install_block[95:64];
            cache_mem[install_index][3] <= install_block[127:96];
        end
        else begin
            cache_mem[install_index][0] <= cache_mem[install_index][0];
            cache_mem[install_index][1] <= cache_mem[install_index][1];
            cache_mem[install_index][2] <= cache_mem[install_index][2];
            cache_mem[install_index][3] <= cache_mem[install_index][3];
        end
    end
endmodule
