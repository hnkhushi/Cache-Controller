`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 07:19:15 PM
// Design Name: 
// Module Name: miss_status_reg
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


module miss_status_reg(
    input clk,rst,allocate_en,clear_en,
    input [9:0] req_tag,
    input [1:0] req_index, req_word,
    input [3:0] req_id, 
    output reg miss_valid,
    output reg [9:0] miss_tag,
    output reg [1:0] miss_index, miss_word,
    output reg [3:0] miss_req_id  
    );
    
    always @(posedge clk) begin
        if (rst) begin
            miss_valid<=1'b0;
            
        end
        else if (clear_en) miss_valid<=1'b0;
        else if (allocate_en && !miss_valid) begin
            miss_valid<=1'b1;
            miss_tag<=req_tag;
            miss_index<=req_index;
            miss_word<=req_word;
            miss_req_id<=req_id;
        end 
    end
endmodule
