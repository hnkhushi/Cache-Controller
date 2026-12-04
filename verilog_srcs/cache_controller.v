`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/04/2026 07:07:18 PM
// Design Name: 
// Module Name: cache_controller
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


module cache_controller(
    input clk, rst,
    input cpu_req_valid, cpu_resp_ready,
    input [3:0] cpu_req_id,
    input [9:0] req_tag,
    input [1:0] req_index,
    input [9:0] stored_tag,
    input line_valid,
    input [31:0] read_data,
    input miss_valid,
    input [1:0] miss_index,
    input refill_resp_valid,
    input [31:0] refill_resp_data,
    input [3:0] refill_resp_id,
    output cpu_req_ready,
    output reg cpu_resp_valid,
    output reg [31:0] cpu_resp_data,
    output reg [3:0] cpu_resp_id,
    output allocate_en, refill_resp_ready
    );
    
    wire cache_hit, 
        index_conflict,
        hit_allowed,
        miss_allowed,
        resp_slot_available,
        req_fire,
        hit_fire,
        miss_fire,
        refill_fire,
        resp_fire;
     
        assign cache_hit = line_valid && (stored_tag == req_tag);
        assign index_conflict = miss_valid && (req_index==miss_index);
        assign hit_allowed = cache_hit && !index_conflict;
        assign miss_allowed = !cache_hit && !miss_valid;
        assign resp_slot_available = !cpu_resp_valid || cpu_resp_ready;
        assign refill_resp_ready = resp_slot_available && !rst;
        assign refill_fire = refill_resp_valid && refill_resp_ready;
        assign cpu_req_ready = !rst &&
                       ((hit_allowed &&
                         resp_slot_available &&
                         !refill_resp_valid)
                         || miss_allowed);
        assign req_fire = cpu_req_valid && cpu_req_ready; 
        assign miss_fire = req_fire && miss_allowed;
        assign allocate_en = miss_fire;
        assign hit_fire = req_fire && hit_allowed;
        assign resp_fire = cpu_resp_valid && cpu_resp_ready;
    always @(posedge clk) begin
        if (rst) cpu_resp_valid <= 1'b0;
        else if (refill_fire) begin
            cpu_resp_valid<=1'b1;
            cpu_resp_data<=refill_resp_data;
            cpu_resp_id<=refill_resp_id;
        end
        else if (hit_fire) begin
            cpu_resp_valid<=1'b1;
            cpu_resp_data<=read_data;
            cpu_resp_id<=cpu_req_id;
        end
        else if (resp_fire) begin
            cpu_resp_valid<=1'b0;
        end
    end
endmodule
