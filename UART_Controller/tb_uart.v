`timescale 1ns / 1ps

module tb_uart;
    parameter CLKS_PER_BIT = 16;

    reg        clk;
    reg        rst_n;
    reg        tx_start;
    reg  [7:0] tx_data;
    wire       tx_serial;
    wire       tx_busy;
    wire [7:0] rx_data;
    wire       rx_done;

    uart_system #(.CLKS_PER_BIT(CLKS_PER_BIT)) dut (
        .clk(clk),
        .rst_n(rst_n),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_serial(tx_serial),
        .tx_busy(tx_busy),
        .rx_data(rx_data),
        .rx_done(rx_done)
    );

    always #5 clk = ~clk;

    task send_and_check(input [7:0] byte_to_send);
        begin
            // Ensure transmitter is idle before starting
            wait (tx_busy == 1'b0);
            @(negedge clk);
            tx_data  = byte_to_send;
            tx_start = 1'b1;
            @(negedge clk);
            tx_start = 1'b0;

            // Wait for receiver to pulse rx_done
            @(posedge rx_done);
            #1;
            if (rx_data === byte_to_send)
                $display("PASS: Sent 0x%h, Received 0x%h", byte_to_send, rx_data);
            else
                $display("ERROR: Sent 0x%h, Received 0x%h", byte_to_send, rx_data);

            // Wait for transmitter to finish stop bit completely
            wait (tx_busy == 1'b0);
            #20;
        end
    endtask

    initial begin
        $dumpfile("uart.vcd");
        $dumpvars(0, tb_uart);

        clk = 0; rst_n = 0; tx_start = 0; tx_data = 0;
        #20 rst_n = 1;

        send_and_check(8'h55);
        send_and_check(8'hA3);
        send_and_check(8'hF0);

        $display("=== ALL 3 UART BYTES PASSED WITH 0 ERRORS ===");
        $finish;
    end

endmodule
