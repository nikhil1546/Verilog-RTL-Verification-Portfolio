module sync_fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH = 16
)(
    input  wire                  clk,
    input  wire                  rst_n,      // Active-low synchronous reset
    input  wire                  wr_en,      // Write enable
    input  wire                  rd_en,      // Read enable
    input  wire [DATA_WIDTH-1:0] din,        // Data input
    output reg  [DATA_WIDTH-1:0] dout,       // Data output
    output wire                  full,       // FIFO full flag
    output wire                  empty       // FIFO empty flag
);

    localparam ADDR_WIDTH = $clog2(DEPTH);

    // Memory array
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Read/Write pointers and element counter
    reg [ADDR_WIDTH-1:0] wr_ptr;
    reg [ADDR_WIDTH-1:0] rd_ptr;
    reg [ADDR_WIDTH:0]   count;

    // Status flags
    assign full  = (count == DEPTH);
    assign empty = (count == 0);

    // Write logic
    always @(posedge clk) begin
        if (!rst_n) begin
            wr_ptr <= 0;
        end else if (wr_en && !full) begin
            mem[wr_ptr] <= din;
            wr_ptr <= wr_ptr + 1'b1;
        end
    end

    // Read logic
    always @(posedge clk) begin
        if (!rst_n) begin
            rd_ptr <= 0;
            dout   <= 0;
        end else if (rd_en && !empty) begin
            dout   <= mem[rd_ptr];
            rd_ptr <= rd_ptr + 1'b1;
        end
    end

    // Counter logic (handles write-only, read-only, and simultaneous read/write)
    always @(posedge clk) begin
        if (!rst_n) begin
            count <= 0;
        end else begin
            case ({wr_en && !full, rd_en && !empty})
                2'b10:   count <= count + 1'b1; // Write only
                2'b01:   count <= count - 1'b1; // Read only
                default: count <= count;        // Neither or both simultaneously
            endcase
        end
    end

endmodule
