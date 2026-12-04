`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/04/2026 08:52:39 PM
// Design Name: 
// Module Name: cache_top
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


module cache_top(
    input clk, rst,
    input cpu_req_valid,
    input [15:0] cpu_req_addr,
    input [3:0] cpu_req_id,
    output cpu_req_ready,

    output cpu_resp_valid,
    output [31:0] cpu_resp_data,
    output [3:0] cpu_resp_id,
    input cpu_resp_ready,

    output mem_req_valid,
    output [15:0] mem_req_addr,
    input mem_req_ready,

    input mem_resp_valid,
    input [127:0] mem_resp_data,
    output mem_resp_ready
    );
    
    
    wire [9:0] req_tag;
    wire [1:0] req_index;
    wire [1:0] req_word;
    wire [1:0] byte_offset;

    wire [9:0] stored_tag;
    wire line_valid;
    wire [31:0] read_data;

    wire allocate_en;
    wire clear_en;

    wire miss_valid;
    wire [9:0] miss_tag;
    wire [1:0] miss_index;
    wire [1:0] miss_word;
    wire [3:0] miss_req_id;

    wire install_en;
    wire [1:0] install_index;
    wire [9:0] install_tag;
    wire [127:0] install_block;

    wire refill_resp_valid;
    wire refill_resp_ready;
    wire [31:0] refill_resp_data;
    wire [3:0] refill_resp_id;

    
    addr_decoder addr_decoder(
    .addr(cpu_req_addr),
    .addr_valid(cpu_req_valid),
    .tag(req_tag),
    .byte_offset(byte_offset),
    .line(req_index),
    .word(req_word)
    );
    
    cache_data_array cache_data_array(
    .clk(clk), 
    .read_line(req_index),
    .read_word(req_word),
    .install_en(install_en),
    .install_index(install_index),
    .install_block(install_block),
    .read_data(read_data)
    );
    
    tag_valid_array tag_valid_array(
    .clk(clk),.rst(rst),
    .read_index(req_index),
    .install_en(install_en),
    .install_index(install_index),
    .install_tag(install_tag),
    .stored_tag(stored_tag),
    .line_valid(line_valid)
    );
    
    miss_status_reg miss_status_reg(
    .clk(clk),.rst(rst),.allocate_en(allocate_en),.clear_en(clear_en),
    .req_tag(req_tag),
    .req_index(req_index), .req_word(req_word),
    .req_id(cpu_req_id), 
    .miss_valid(miss_valid),
    .miss_tag(miss_tag),
    .miss_index(miss_index), .miss_word(miss_word),
    .miss_req_id(miss_req_id)  
    );
    
    refill_controller refill_controller(
    .clk(clk),.rst(rst),
    .miss_valid(miss_valid),
    .miss_tag(miss_tag),
    .miss_index(miss_index),
    .miss_word(miss_word),
    .miss_req_id(miss_req_id),
    .mem_req_ready(mem_req_ready), .mem_resp_valid(mem_resp_valid),
    .mem_resp_data(mem_resp_data),
    .refill_resp_ready(refill_resp_ready),
    .mem_req_valid(mem_req_valid), .mem_resp_ready(mem_resp_ready),
    .mem_req_addr(mem_req_addr),
    .install_en(install_en),
    .install_index(install_index),
    .install_tag(install_tag),
    .install_block(install_block),
    .refill_resp_valid(refill_resp_valid),
    .refill_resp_data(refill_resp_data),
    .refill_resp_id(refill_resp_id),
    .clear_en(clear_en)
    );
    
    cache_controller cache_controller(
    .clk(clk), .rst(rst),
    .cpu_req_valid(cpu_req_valid), .cpu_resp_ready(cpu_resp_ready),
    .cpu_req_id(cpu_req_id),
    .req_tag(req_tag),
    .req_index(req_index),
    .stored_tag(stored_tag),
    .line_valid(line_valid),
    .read_data(read_data),
    .miss_valid(miss_valid),
    .miss_index(miss_index),
    .refill_resp_valid(refill_resp_valid),
    .refill_resp_data(refill_resp_data),
    .refill_resp_id(refill_resp_id),
    .cpu_req_ready(cpu_req_ready),
    .cpu_resp_valid(cpu_resp_valid),
    .cpu_resp_data(cpu_resp_data),
    .cpu_resp_id(cpu_resp_id),
    .allocate_en(allocate_en), .refill_resp_ready(refill_resp_ready)
    );
endmodule
