`timescale 1ns / 1ps

module uart_system #(
    parameter CLKS_PER_BIT = 16
)(
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tx_start,
    input  wire [7:0] tx_data,
    output reg        tx_serial,
    output reg        tx_busy,
    output reg  [7:0] rx_data,
    output reg        rx_done
);

    localparam IDLE  = 2'b00,
               START = 2'b01,
               DATA  = 2'b10,
               STOP  = 2'b11;

    // UART Transmitter FSM
    reg [1:0] tx_state;
    reg [7:0] tx_clk_cnt;
    reg [2:0] tx_bit_idx;
    reg [7:0] tx_shift;

    always @(posedge clk) begin
        if (!rst_n) begin
            tx_state   <= IDLE;
            tx_serial  <= 1'b1;
            tx_busy    <= 1'b0;
            tx_clk_cnt <= 0;
            tx_bit_idx <= 0;
            tx_shift   <= 8'h00;
        end else begin
            case (tx_state)
                IDLE: begin
                    tx_serial  <= 1'b1;
                    tx_clk_cnt <= 0;
                    tx_bit_idx <= 0;
                    if (tx_start) begin
                        tx_busy  <= 1'b1;
                        tx_shift <= tx_data;
                        tx_state <= START;
                    end else begin
                        tx_busy <= 1'b0;
                    end
                end
                START: begin
                    tx_serial <= 1'b0;
                    if (tx_clk_cnt < CLKS_PER_BIT - 1)
                        tx_clk_cnt <= tx_clk_cnt + 1;
                    else begin
                        tx_clk_cnt <= 0;
                        tx_state   <= DATA;
                    end
                end
                DATA: begin
                    tx_serial <= tx_shift[tx_bit_idx];
                    if (tx_clk_cnt < CLKS_PER_BIT - 1)
                        tx_clk_cnt <= tx_clk_cnt + 1;
                    else begin
                        tx_clk_cnt <= 0;
                        if (tx_bit_idx < 7)
                            tx_bit_idx <= tx_bit_idx + 1;
                        else begin
                            tx_bit_idx <= 0;
                            tx_state   <= STOP;
                        end
                    end
                end
                STOP: begin
                    tx_serial <= 1'b1;
                    if (tx_clk_cnt < CLKS_PER_BIT - 1)
                        tx_clk_cnt <= tx_clk_cnt + 1;
                    else begin
                        tx_clk_cnt <= 0;
                        tx_busy    <= 1'b0;
                        tx_state   <= IDLE;
                    end
                end
            endcase
        end
    end

    // UART Receiver FSM (Mid-bit sampling)
    reg [1:0] rx_state;
    reg [7:0] rx_clk_cnt;
    reg [2:0] rx_bit_idx;
    reg [7:0] rx_shift;

    always @(posedge clk) begin
        if (!rst_n) begin
            rx_state   <= IDLE;
            rx_done    <= 1'b0;
            rx_clk_cnt <= 0;
            rx_bit_idx <= 0;
            rx_shift   <= 8'h00;
            rx_data    <= 8'h00;
        end else begin
            rx_done <= 1'b0;
            case (rx_state)
                IDLE: begin
                    rx_clk_cnt <= 0;
                    rx_bit_idx <= 0;
                    if (tx_serial == 1'b0)
                        rx_state <= START;
                end
                START: begin
                    if (rx_clk_cnt == (CLKS_PER_BIT / 2) - 1) begin
                        if (tx_serial == 1'b0) begin
                            rx_clk_cnt <= 0;
                            rx_state   <= DATA;
                        end else
                            rx_state   <= IDLE;
                    end else
                        rx_clk_cnt <= rx_clk_cnt + 1;
                end
                DATA: begin
                    if (rx_clk_cnt < CLKS_PER_BIT - 1)
                        rx_clk_cnt <= rx_clk_cnt + 1;
                    else begin
                        rx_clk_cnt           <= 0;
                        rx_shift[rx_bit_idx] <= tx_serial;
                        if (rx_bit_idx < 7)
                            rx_bit_idx <= rx_bit_idx + 1;
                        else begin
                            rx_bit_idx <= 0;
                            rx_state   <= STOP;
                        end
                    end
                end
                STOP: begin
                    if (rx_clk_cnt < (CLKS_PER_BIT / 2) - 1)
                        rx_clk_cnt <= rx_clk_cnt + 1;
                    else begin
                        rx_done    <= 1'b1;
                        rx_data    <= rx_shift;
                        rx_clk_cnt <= 0;
                        rx_state   <= IDLE;
                    end
                end
            endcase
        end
    end

endmodule
