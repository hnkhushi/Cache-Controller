`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/04/2026 10:07:00 PM
// Design Name: 
// Module Name: tb_cache_top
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

module tb_cache_top;

    // ----------------------------------------
    // Clock and reset
    // ----------------------------------------

    reg clk;
    reg rst;

    // CPU request interface
    reg cpu_req_valid;
    reg [15:0] cpu_req_addr;
    reg [3:0] cpu_req_id;
    wire cpu_req_ready;

    // CPU response interface
    wire cpu_resp_valid;
    wire [31:0] cpu_resp_data;
    wire [3:0] cpu_resp_id;
    reg cpu_resp_ready;

    // Memory interface
    wire mem_req_valid;
    wire mem_req_ready;
    wire [15:0] mem_req_addr;

    wire mem_resp_valid;
    wire mem_resp_ready;
    wire [127:0] mem_resp_data;

    // Verification variables
    integer error_count;
    integer request_count;
    integer response_count;
    integer memory_request_count;
    integer stall_count;
    integer previous_stall_count;
    integer i;

    reg [31:0] expected_data [0:15];
    reg pending [0:15];

    reg [3:0] response_order [0:31];

    reg [31:0] held_data;
    reg [3:0] held_id;

    // ----------------------------------------
    // Cache DUT
    // ----------------------------------------

    cache_top dut (
        .clk(clk),
        .rst(rst),

        .cpu_req_valid(cpu_req_valid),
        .cpu_req_addr(cpu_req_addr),
        .cpu_req_id(cpu_req_id),
        .cpu_req_ready(cpu_req_ready),

        .cpu_resp_valid(cpu_resp_valid),
        .cpu_resp_data(cpu_resp_data),
        .cpu_resp_id(cpu_resp_id),
        .cpu_resp_ready(cpu_resp_ready),

        .mem_req_valid(mem_req_valid),
        .mem_req_ready(mem_req_ready),
        .mem_req_addr(mem_req_addr),

        .mem_resp_valid(mem_resp_valid),
        .mem_resp_ready(mem_resp_ready),
        .mem_resp_data(mem_resp_data)
    );

    // ----------------------------------------
    // Main memory
    // ----------------------------------------

    main_memory #(
        .MEM_LATENCY(10)
    ) u_main_memory (
        .clk(clk),
        .rst(rst),

        .mem_req_valid(mem_req_valid),
        .mem_req_ready(mem_req_ready),
        .mem_req_addr(mem_req_addr),

        .mem_resp_valid(mem_resp_valid),
        .mem_resp_ready(mem_resp_ready),
        .mem_resp_data(mem_resp_data)
    );

    // ----------------------------------------
    // Clock generation: 10 ns period
    // ----------------------------------------

    initial clk = 1'b0;

    always #5 clk = ~clk;

    // ----------------------------------------
    // Task: Send a CPU request
    // ----------------------------------------

    task send_request;
        input [15:0] addr;
        input [3:0] id;

        begin
            @(negedge clk);

            cpu_req_valid = 1'b1;
            cpu_req_addr  = addr;
            cpu_req_id    = id;

            // Wait until request is accepted
            @(posedge clk);

            while (cpu_req_ready !== 1'b1)
                @(posedge clk);

            @(negedge clk);

            cpu_req_valid = 1'b0;
        end
    endtask

    // ----------------------------------------
    // Task: Wait for N completed responses
    // ----------------------------------------

    task wait_responses;
        input integer count;

        begin
            @(negedge clk);

            while (response_count < count)
                @(negedge clk);
        end
    endtask

    // ----------------------------------------
    // Task: Check memory request count
    // ----------------------------------------

    task check_memory_count;
        input integer expected;

        begin
            if (memory_request_count != expected) begin
                $display(
                    "FAIL: Memory requests = %0d, expected = %0d",
                    memory_request_count, expected
                );

                error_count = error_count + 1;
            end
            else begin
                $display(
                    "PASS: Memory request count = %0d",
                    expected
                );
            end
        end
    endtask

    // ----------------------------------------
    // Task: Check response ordering
    // ----------------------------------------

    task check_order;
        input integer position;
        input [3:0] expected_id;

        begin
            if (response_order[position] !== expected_id) begin
                $display(
                    "FAIL: Response position %0d: got ID %0d, expected ID %0d",
                    position,
                    response_order[position],
                    expected_id
                );

                error_count = error_count + 1;
            end
            else begin
                $display(
                    "PASS: Response position %0d: ID %0d",
                    position, expected_id
                );
            end
        end
    endtask

    // ----------------------------------------
    // Request and response scoreboard
    // ----------------------------------------

    always @(posedge clk) begin
        if (!rst) begin

            // Check accepted CPU responses
            if (cpu_resp_valid && cpu_resp_ready) begin

                $display(
                    "[%0t] CPU RESPONSE: ID=%0d DATA=%08h",
                    $time, cpu_resp_id, cpu_resp_data
                );

                if (pending[cpu_resp_id] !== 1'b1) begin
                    $display(
                        "FAIL: Unexpected response ID %0d",
                        cpu_resp_id
                    );

                    error_count = error_count + 1;
                end
                else if (
                    cpu_resp_data !== expected_data[cpu_resp_id]
                ) begin

                    $display(
                        "FAIL: ID=%0d expected=%08h received=%08h",
                        cpu_resp_id,
                        expected_data[cpu_resp_id],
                        cpu_resp_data
                    );

                    error_count = error_count + 1;
                end
                else begin
                    $display(
                        "PASS: Correct response for ID %0d",
                        cpu_resp_id
                    );
                end

                pending[cpu_resp_id] = 1'b0;

                response_order[response_count] = cpu_resp_id;

                response_count = response_count + 1;
            end

            // Record accepted CPU requests
            if (cpu_req_valid && cpu_req_ready) begin

                $display(
                    "[%0t] CPU REQUEST: ID=%0d ADDR=%04h",
                    $time, cpu_req_id, cpu_req_addr
                );

                if (pending[cpu_req_id] === 1'b1) begin
                    $display(
                        "FAIL: Transaction ID reused while pending"
                    );

                    error_count = error_count + 1;
                end

                // Main memory stores the byte address as data
                expected_data[cpu_req_id] = {16'b0, cpu_req_addr};

                pending[cpu_req_id] = 1'b1;

                request_count = request_count + 1;
            end

            // Monitor stalled CPU requests
            if (cpu_req_valid && !cpu_req_ready)
                stall_count = stall_count + 1;

            // Monitor accepted memory requests
            if (mem_req_valid && mem_req_ready) begin

                memory_request_count =
                    memory_request_count + 1;

                $display(
                    "[%0t] MEMORY REQUEST: ADDR=%04h",
                    $time, mem_req_addr
                );

                if (mem_req_addr[3:0] !== 4'b0000) begin
                    $display(
                        "FAIL: Memory request is not block aligned"
                    );

                    error_count = error_count + 1;
                end
            end

            // Monitor accepted memory responses
            if (mem_resp_valid && mem_resp_ready) begin
                $display(
                    "[%0t] MEMORY RESPONSE: BLOCK=%032h",
                    $time, mem_resp_data
                );
            end

        end
    end

    // ----------------------------------------
    // Main test stimulus
    // ----------------------------------------

    initial begin

        rst = 1'b1;

        cpu_req_valid = 1'b0;
        cpu_req_addr  = 16'b0;
        cpu_req_id    = 4'b0;

        cpu_resp_ready = 1'b1;

        error_count = 0;
        request_count = 0;
        response_count = 0;
        memory_request_count = 0;
        stall_count = 0;

        for (i = 0; i < 16; i = i + 1) begin
            pending[i] = 1'b0;
            expected_data[i] = 32'b0;
        end

        for (i = 0; i < 32; i = i + 1)
            response_order[i] = 4'b0;

        // Reset for three clock cycles
        repeat (3) @(negedge clk);

        rst = 1'b0;

        // ====================================
        // TEST 1: Cold miss
        // ====================================

        $display("\n===== TEST 1: COLD MISS =====");

        send_request(16'h0000, 4'd0);

        wait_responses(1);

        check_memory_count(1);

        // ====================================
        // TEST 2: Normal cache hit
        // ====================================

        $display("\n===== TEST 2: CACHE HIT =====");

        send_request(16'h0008, 4'd1);

        wait_responses(2);

        // No additional memory request
        check_memory_count(1);

        // ====================================
        // TEST 3: Populate cache line 2
        // ====================================

        $display("\n===== TEST 3: POPULATE LINE 2 =====");

        send_request(16'h0020, 4'd2);

        wait_responses(3);

        check_memory_count(2);

        // ====================================
        // TEST 4: Hit-under-miss
        // ====================================

        $display("\n===== TEST 4: HIT UNDER MISS =====");

        // Miss in cache line 1
        send_request(16'h0014, 4'd3);

        // Hit in cache line 0
        send_request(16'h0004, 4'd4);

        // Hit in cache line 2
        send_request(16'h002C, 4'd5);

        wait_responses(6);

        // Expected response order: 4, 5, 3
        check_order(3, 4'd4);
        check_order(4, 4'd5);
        check_order(5, 4'd3);

        // Only one new memory request
        check_memory_count(3);

        // ====================================
        // TEST 5: Second miss must stall
        // ====================================

        $display("\n===== TEST 5: SECOND MISS STALL =====");

        // First miss in cache line 3
        send_request(16'h0030, 4'd6);

        previous_stall_count = stall_count;

        // Second miss while MSHR is occupied
        send_request(16'h0070, 4'd7);

        wait_responses(8);

        if (stall_count > previous_stall_count)
            $display("PASS: Second miss was stalled");
        else begin
            $display("FAIL: Second miss did not stall");
            error_count = error_count + 1;
        end

        check_order(6, 4'd6);
        check_order(7, 4'd7);

        check_memory_count(5);

        // ====================================
        // TEST 6: Conflict miss and replacement
        // ====================================

        $display("\n===== TEST 6: CONFLICT MISS =====");

        // 0x0040 maps to the same index as 0x0000
        send_request(16'h0040, 4'd8);

        wait_responses(9);

        check_memory_count(6);

        // Original block must have been evicted
        send_request(16'h0000, 4'd9);

        wait_responses(10);

        check_memory_count(7);

        // Verify reinstalled block
        send_request(16'h000C, 4'd10);

        wait_responses(11);

        check_memory_count(7);

        // ====================================
        // TEST 7: CPU response backpressure
        // ====================================

        $display("\n===== TEST 7: BACKPRESSURE =====");

        @(negedge clk);

        cpu_resp_ready = 1'b0;

        // Hit in cache line 2
        send_request(16'h0024, 4'd11);

        // Wait until response becomes valid
        while (cpu_resp_valid !== 1'b1)
            @(negedge clk);

        held_data = cpu_resp_data;
        held_id   = cpu_resp_id;

        // Hold CPU not ready for five cycles
        repeat (5) begin

            @(negedge clk);

            if (
                cpu_resp_valid !== 1'b1 ||
                cpu_resp_data !== held_data ||
                cpu_resp_id !== held_id
            ) begin

                $display(
                    "FAIL: Response changed during backpressure"
                );

                error_count = error_count + 1;
            end
        end

        $display("Backpressure holding check completed");

        cpu_resp_ready = 1'b1;

        wait_responses(12);

        check_memory_count(7);

        // ====================================
        // TEST 8: Refill response arbitration
        // ====================================

        $display("\n===== TEST 8: RESPONSE ARBITRATION =====");

        // New miss in cache line 1
        send_request(16'h0050, 4'd12);

        // Wait for refill response to become valid
        while (dut.refill_resp_valid !== 1'b1)
            @(negedge clk);

        // Present a hit while refill response is valid
        cpu_req_valid = 1'b1;
        cpu_req_addr  = 16'h0028;
        cpu_req_id    = 4'd13;

        // Allow combinational logic to settle
        #1;

        if (
            cpu_req_ready !== 1'b0 ||
            dut.refill_resp_ready !== 1'b1
        ) begin
            $display("FAIL: Refill priority incorrect");
            error_count = error_count + 1;
        end
        else begin
            $display("PASS: Refill has priority over hit");
        end

        // Hold hit request until accepted
        @(posedge clk);

        while (cpu_req_ready !== 1'b1)
            @(posedge clk);

        @(negedge clk);

        cpu_req_valid = 1'b0;

        wait_responses(14);

        check_order(12, 4'd12);
        check_order(13, 4'd13);

        check_memory_count(8);

        // ====================================
        // Final verification
        // ====================================

        repeat (5) @(negedge clk);

        for (i = 0; i < 16; i = i + 1) begin
            if (pending[i] === 1'b1) begin
                $display(
                    "FAIL: ID %0d still outstanding", i
                );

                error_count = error_count + 1;
            end
        end

        if (
            request_count != 14 ||
            response_count != 14
        ) begin

            $display("FAIL: Incorrect transaction count");

            error_count = error_count + 1;
        end

        $display("\n====================================");
        $display("           TEST SUMMARY             ");
        $display("====================================");
        $display("CPU requests    : %0d", request_count);
        $display("CPU responses   : %0d", response_count);
        $display("Memory requests : %0d", memory_request_count);
        $display("Stall cycles    : %0d", stall_count);
        $display("Errors          : %0d", error_count);

        if (error_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED");

        $display("====================================");

        $finish;
    end

    // ----------------------------------------
    // Simulation timeout
    // ----------------------------------------

    initial begin
        #100000;

        $display("FAIL: Simulation timeout");
        $finish;
    end

endmodule

