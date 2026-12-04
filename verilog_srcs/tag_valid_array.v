`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/02/2026 03:27:18 PM
// Design Name: 
// Module Name: tag_valid_array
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


module tag_valid_array(
    input clk,rst,
    input [1:0] read_index,
    input install_en,
    input [1:0] install_index,
    input [9:0] install_tag,
    output [9:0] stored_tag,
    output line_valid
    );
    
    reg [9:0] tag [0:3];
    reg [0:0] valid [0:3];
    
    
    assign stored_tag = tag[read_index];
    assign line_valid = valid[read_index];

    always @ (posedge clk) begin
        if (rst) begin
            valid[0] <= 0;
            valid[1] <= 0;
            valid[2] <= 0;
            valid[3] <= 0;
        end
        else if (install_en) begin
            tag[install_index]<=install_tag;
            valid[install_index]<=1'b1;
        end
    end
endmodule
