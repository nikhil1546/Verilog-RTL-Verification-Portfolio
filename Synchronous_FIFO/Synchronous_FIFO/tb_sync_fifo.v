`timescale 1ns / 1ps

module tb_sync_fifo;

    parameter DATA_WIDTH = 8;
    parameter DEPTH = 8; // Small depth (8) makes full/empty waveforms easy to capture

    reg                   clk;
    reg                   rst_n;
    reg                   wr_en;
    reg                   rd_en;
    reg  [DATA_WIDTH-1:0] din;
    wire [DATA_WIDTH-1:0] dout;
    wire                  full;
    wire                  empty;

    // Reference model to auto-check read data
    reg [DATA_WIDTH-1:0] expected_mem [0:127];
    integer exp_wr_idx = 0;
    integer exp_rd_idx = 0;
    integer errors = 0;
    integer i;

    // Instantiate DUT (Device Under Test)
    sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .din(din),
        .dout(dout),
        .full(full),
        .empty(empty)
    );

    // 100 MHz clock generation (10ns period)
    always #5 clk = ~clk;

    initial begin
        // Dump waveforms for GTKWave / EPWave
        $dumpfile("sync_fifo.vcd");
        $dumpvars(0, tb_sync_fifo);

        // Initialize signals
        clk = 0; rst_n = 0; wr_en = 0; rd_en = 0; din = 0;
        #20 rst_n = 1;

        // Test 1: Fill the FIFO completely to trigger FULL flag
        $display("--- Test 1: Filling FIFO ---");
        for (i = 0; i < DEPTH; i = i + 1) begin
            @(negedge clk);
            wr_en = 1;
            din = 8'hA0 + i;
            expected_mem[exp_wr_idx] = din;
            exp_wr_idx = exp_wr_idx + 1;
        end
        @(negedge clk);
        wr_en = 0;

        #10;
        if (!full) begin
            $display("ERROR: FIFO should be FULL!");
            errors = errors + 1;
        end else begin
            $display("PASS: FIFO FULL flag asserted properly.");
        end

        // Test 2: Attempt write when FULL (Overflow protection check)
        @(negedge clk);
        wr_en = 1; din = 8'hFF;
        @(negedge clk);
        wr_en = 0;

        // Test 3: Read all elements and verify against reference model
        $display("--- Test 3: Draining FIFO & Self-Checking ---");
        for (i = 0; i < DEPTH; i = i + 1) begin
            @(negedge clk);
            rd_en = 1;
            @(posedge clk);
            #1; // Wait for non-blocking assignment
            if (dout !== expected_mem[exp_rd_idx]) begin
                $display("ERROR at index %0d: Expected %h, Got %h", i, expected_mem[exp_rd_idx], dout);
                errors = errors + 1;
            end
            exp_rd_idx = exp_rd_idx + 1;
        end
        @(negedge clk);
        rd_en = 0;

        #10;
        if (!empty) begin
            $display("ERROR: FIFO should be EMPTY!");
            errors = errors + 1;
        end else begin
            $display("PASS: FIFO EMPTY flag asserted properly.");
        end

        // Final Summary
        #20;
        if (errors == 0)
            $display("=== ALL TESTS PASSED WITH 0 ERRORS ===");
        else
            $display("=== TEST FAILED WITH %0d ERRORS ===", errors);

        $finish;
    end

endmodule
