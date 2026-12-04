`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 07:58:03 PM
// Design Name: 
// Module Name: refill_controller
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


module refill_controller(
    input clk,rst,
    input miss_valid,
    input [9:0] miss_tag,
    input [1:0] miss_index,
    input [1:0] miss_word,
    input [3:0] miss_req_id,
    input mem_req_ready, mem_resp_valid,
    input [127:0] mem_resp_data,
    input refill_resp_ready,
    output reg mem_req_valid, mem_resp_ready,
    output  [15:0] mem_req_addr,
    output reg install_en,
    output  [1:0] install_index,
    output  [9:0] install_tag,
    output  [127:0] install_block,
    output reg refill_resp_valid,
    output [31:0] refill_resp_data,
    output [3:0] refill_resp_id,
    output reg clear_en
    );
    
    parameter [1:0] IDLE=2'b00, MEM_REQ=2'b01, MEM_WAIT=2'b10, REFILL=2'b11;
    reg [127:0] refill_block;
    reg [1:0] current_state, next_state;
    assign mem_req_addr = {miss_tag, miss_index, 4'b0000};

    assign install_index = miss_index;
    assign install_tag = miss_tag;
    assign install_block = refill_block;
    
    assign refill_resp_id = miss_req_id;
    assign refill_resp_data = refill_block[(miss_word * 32) +: 32];
    always @(posedge clk) begin
        if (rst) current_state<=IDLE;
        else current_state<=next_state;
    end
    always @(posedge clk) begin
    if (!rst && mem_resp_valid && mem_resp_ready)
        refill_block <= mem_resp_data;
    end
    always @(*) begin
        next_state = current_state;

        case (current_state)
            IDLE: if (miss_valid) next_state=MEM_REQ;
            MEM_REQ: begin
                if (mem_req_valid && mem_req_ready) next_state = MEM_WAIT;
            end
            MEM_WAIT: begin
                if (mem_resp_valid && mem_resp_ready) begin
                    next_state=REFILL;
                end
            end
            REFILL: begin
                if (refill_resp_ready && refill_resp_valid) begin
                    next_state = IDLE;
                end
            end
            default: next_state=IDLE;
        endcase
    end
    always @(*) begin
        mem_req_valid = 1'b0;
        mem_resp_ready = 1'b0;
        refill_resp_valid = 1'b0;
        install_en = 1'b0;
        clear_en = 1'b0;
        if (!rst) begin
            case (current_state) 
                IDLE: begin
                end
                
                MEM_REQ: mem_req_valid=1'b1;
                
                MEM_WAIT: mem_resp_ready=1'b1;
                
                REFILL: begin
                    refill_resp_valid=1'b1;
                    if (refill_resp_ready) begin
                        install_en=1'b1;
                        clear_en=1'b1;
                    end
                end
                default: begin end
            endcase
        end
    end
endmodule


