
module fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH = 16
)(
    input logic clk,
    input logic rst,

    input logic wr_en,
    input logic rd_en,

    input logic [DATA_WIDTH-1:0] data_in,
    output logic [DATA_WIDTH-1:0] data_out,

    output logic full,
    output logic empty
);

    localparam PTR_WIDTH = $clog2(DEPTH);

    localparam logic [PTR_WIDTH-1:0] LAST_ADDR =
        PTR_WIDTH'(DEPTH-1);

    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    logic [PTR_WIDTH-1:0] wr_ptr;
    logic [PTR_WIDTH-1:0] rd_ptr;

    logic [PTR_WIDTH:0] count;

    logic write_accept;
    logic read_accept;

    assign full  = (count == DEPTH);
    assign empty = (count == 0);

    // Read is accepted whenever FIFO is not empty.
    assign read_accept = rd_en && !empty;

    // When full, permit a write if a read is also accepted.
    assign write_accept = wr_en && (!full || read_accept);

    always_ff @(posedge clk) begin

        if (rst) begin
            wr_ptr   <= 0;
            rd_ptr   <= 0;
            count    <= 0;
            data_out <= 0;
        end

        else begin

            // Write operation
            if (write_accept) begin
                mem[wr_ptr] <= data_in;

                wr_ptr <= (wr_ptr == LAST_ADDR) ?
                          0 : wr_ptr + 1'b1;
            end

            // Read operation
            if (read_accept) begin
                data_out <= mem[rd_ptr];

                rd_ptr <= (rd_ptr == LAST_ADDR) ?
                          0 : rd_ptr + 1'b1;
            end

            // Update FIFO count
            case ({write_accept, read_accept})

                2'b10: count <= count + 1'b1;

                2'b01: count <= count - 1'b1;

                2'b11: count <= count;

                default: count <= count;

            endcase

        end
    end

endmodule
