`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/04/2026 09:42:07 PM
// Design Name: 
// Module Name: main_memory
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



`timescale 1ns / 1ps

module main_memory(
    input clk, rst,
    input mem_req_valid, mem_resp_ready,
    input [15:0] mem_req_addr,

    output reg mem_req_ready, mem_resp_valid,
    output reg [127:0] mem_resp_data
);

    parameter MEM_LATENCY = 10;

    localparam [1:0] IDLE         = 2'b00,
                     WAIT_LATENCY = 2'b01,
                     RESP         = 2'b10;

    reg [31:0] memory [0:16383];

    integer i;
    integer latency_counter;

    reg [1:0] current_state, next_state;
    reg [15:0] saved_addr;

    wire [13:0] base_word_index;

    assign base_word_index = saved_addr[15:2];

    // Memory initialization
    initial begin
        for (i = 0; i < 16384; i = i + 1) begin
            memory[i] = i * 4;
        end
    end

    // FSM state register
    always @(posedge clk) begin
        if (rst)
            current_state <= IDLE;
        else
            current_state <= next_state;
    end

    // Sequential datapath logic
    always @(posedge clk) begin
        if (rst) begin
            saved_addr      <= 16'b0;
            latency_counter <= 0;
            mem_resp_data   <= 128'b0;
        end
        else begin
            case (current_state)

                IDLE: begin
                    if (mem_req_valid && mem_req_ready) begin
                        saved_addr <= mem_req_addr;
                        latency_counter <= MEM_LATENCY;
                    end
                end

                WAIT_LATENCY: begin
                    if (latency_counter > 0)
                        latency_counter <= latency_counter - 1;

                    if (latency_counter == 1) begin
                        mem_resp_data <= {
                            memory[base_word_index + 3],
                            memory[base_word_index + 2],
                            memory[base_word_index + 1],
                            memory[base_word_index]
                        };
                    end
                end

                RESP: begin
                    // Retain response data until accepted
                end

                default: begin
                end

            endcase
        end
    end

    // FSM next-state logic
    always @(*) begin
        next_state = current_state;

        case (current_state)

            IDLE: begin
                if (mem_req_valid && mem_req_ready)
                    next_state = WAIT_LATENCY;
            end

            WAIT_LATENCY: begin
                if (latency_counter == 1)
                    next_state = RESP;
            end

            RESP: begin
                if (mem_resp_valid && mem_resp_ready)
                    next_state = IDLE;
            end

            default: next_state = IDLE;

        endcase
    end

    // FSM control output logic
    always @(*) begin
        mem_req_ready  = 1'b0;
        mem_resp_valid = 1'b0;

        if (!rst) begin
            case (current_state)

                IDLE: begin
                    mem_req_ready = 1'b1;
                end

                WAIT_LATENCY: begin
                end

                RESP: begin
                    mem_resp_valid = 1'b1;
                end

                default: begin
                end

            endcase
        end
    end

endmodule

