
module fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter DEPTH = 16;

    localparam PTR_WIDTH = $clog2(DEPTH);
    localparam logic [PTR_WIDTH-1:0] LAST_ADDR =
        PTR_WIDTH'(DEPTH-1);

    logic clk, rst, wr_en, rd_en;
    logic [DATA_WIDTH-1:0] data_in, data_out;
    logic full, empty;

    logic [DATA_WIDTH-1:0] reference_mem [0:DEPTH-1];

    integer head, tail, model_count;
    integer errors, i, operation;

    logic write_accept, read_accept;
    logic pre_full, pre_empty;

    logic [PTR_WIDTH-1:0] previous_wr_ptr;
    logic [PTR_WIDTH-1:0] previous_rd_ptr;

    logic [DATA_WIDTH-1:0] expected_data;

    // Functional coverage counters
    integer empty_count, full_count, partial_count;
    integer write_only_count, read_only_count;
    integer simultaneous_count;
    integer blocked_write_count, blocked_read_count;

    // Pointer wraparound counters
    integer wr_wrap_count, rd_wrap_count;

    // Boundary coverage
    integer full_simultaneous_count;
    integer empty_simultaneous_count;

    // FIFO instantiation
    fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk <= ~clk;

    // FIFO operation task
    task automatic run_operation(
        input logic write_req,
        input logic read_req,
        input logic [DATA_WIDTH-1:0] write_value
    );

        begin
            @(negedge clk);

            wr_en = write_req;
            rd_en = read_req;
            data_in = write_value;

            // Capture status before operation
            pre_full = full;
            pre_empty = empty;

            previous_wr_ptr = dut.wr_ptr;
            previous_rd_ptr = dut.rd_ptr;

            // FIFO state coverage
            if (model_count == 0)
                empty_count++;
            else if (model_count == DEPTH)
                full_count++;
            else
                partial_count++;

            // Operation coverage
            if (write_req && !read_req)
                write_only_count++;

            if (read_req && !write_req)
                read_only_count++;

            if (write_req && read_req)
                simultaneous_count++;

            // Determine accepted operations
            read_accept = read_req && !pre_empty;

            // Enhanced full-boundary write acceptance
            write_accept = write_req &&
                           (!pre_full || read_accept);

            // Blocked operation coverage
            if (pre_full && write_req && !write_accept)
                blocked_write_count++;

            if (pre_empty && read_req && !read_accept)
                blocked_read_count++;

            // Reference model read
            if (read_accept) begin
                expected_data = reference_mem[head];
                head = (head + 1) % DEPTH;
            end

            // Reference model write
            if (write_accept) begin
                reference_mem[tail] = write_value;
                tail = (tail + 1) % DEPTH;
            end

            // Update model count
            case ({write_accept, read_accept})
                2'b10: model_count++;
                2'b01: model_count--;
                default: model_count = model_count;
            endcase

            // Wait for FIFO operation
            @(posedge clk);
            #1;

            // Compare read data
            if (read_accept) begin
                if (data_out !== expected_data) begin
                    $display("FAIL: Expected=%0d Actual=%0d",
                             expected_data, data_out);
                    errors++;
                end
            end

            // ASSERTION 1: Full flag correctness
            assert (full === (model_count == DEPTH))
            else begin
                $error("ASSERTION 1 FAILED: Full flag");
                errors++;
            end

            // ASSERTION 2: Empty flag correctness
            assert (empty === (model_count == 0))
            else begin
                $error("ASSERTION 2 FAILED: Empty flag");
                errors++;
            end

            // ASSERTION 3: Count must not exceed DEPTH
            assert (dut.count <= DEPTH)
            else begin
                $error("ASSERTION 3 FAILED: Count out of range");
                errors++;
            end

            // ASSERTION 4: Write pointer must not advance
            // if a write is rejected while full
            if (pre_full && write_req && !write_accept) begin
                assert (dut.wr_ptr == previous_wr_ptr)
                else begin
                    $error("ASSERTION 4 FAILED: Write pointer moved");
                    errors++;
                end
            end

            // ASSERTION 5: Read pointer must not advance
            // if a read is rejected while empty
            if (pre_empty && read_req) begin
                assert (dut.rd_ptr == previous_rd_ptr)
                else begin
                    $error("ASSERTION 5 FAILED: Read pointer moved");
                    errors++;
                end
            end

            // Write pointer wraparound
            if (write_accept && previous_wr_ptr == LAST_ADDR) begin
                if (dut.wr_ptr == 0)
                    wr_wrap_count++;
                else begin
                    $error("Write pointer failed to wrap");
                    errors++;
                end
            end

            // Read pointer wraparound
            if (read_accept && previous_rd_ptr == LAST_ADDR) begin
                if (dut.rd_ptr == 0)
                    rd_wrap_count++;
                else begin
                    $error("Read pointer failed to wrap");
                    errors++;
                end
            end

        end
    endtask

    initial begin

        $dumpfile("fifo.vcd");
        $dumpvars(0, fifo_tb);

        // Initialize signals
        rst = 1;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        head = 0;
        tail = 0;
        model_count = 0;
        errors = 0;

        empty_count = 0;
        full_count = 0;
        partial_count = 0;

        write_only_count = 0;
        read_only_count = 0;
        simultaneous_count = 0;

        blocked_write_count = 0;
        blocked_read_count = 0;

        wr_wrap_count = 0;
        rd_wrap_count = 0;

        full_simultaneous_count = 0;
        empty_simultaneous_count = 0;

        // Reset
        repeat(2) @(posedge clk);
        @(negedge clk);
        rst = 0;

        // TEST 1: Pointer wraparound
        $display("\nTEST 1: Pointer wraparound");

        for (i = 1; i <= DEPTH; i++)
            run_operation(1, 0, DATA_WIDTH'(i));

        for (i = 1; i <= DEPTH/2; i++)
            run_operation(0, 1, 0);

        for (i = 17; i <= 24; i++)
            run_operation(1, 0, DATA_WIDTH'(i));

        for (i = 9; i <= 24; i++)
            run_operation(0, 1, 0);

        // TEST 2: Simultaneous read/write while full
        $display("\nTEST 2: Simultaneous read/write while full");

        // Fill FIFO with values 1 to 16
        for (i = 1; i <= DEPTH; i++)
            run_operation(1, 0, DATA_WIDTH'(i));

        // Both operations should be accepted
        run_operation(1, 1, 8'hEE);
        full_simultaneous_count++;

        if (model_count == DEPTH && full)
            $display("PASS: FIFO remains full after simultaneous operation");
        else begin
            $display("FAIL: FIFO count changed at full boundary");
            errors++;
        end

        // Drain FIFO: expected values 2 to 16, followed by 238
        for (i = 2; i <= DEPTH; i++)
            run_operation(0, 1, 0);

        run_operation(0, 1, 0);

        if (empty && model_count == 0)
            $display("PASS: Data order preserved after full-boundary operation");
        else begin
            $display("FAIL: FIFO did not empty correctly");
            errors++;
        end

        // TEST 3: Simultaneous read/write while empty
        $display("\nTEST 3: Simultaneous read/write while empty");

        // Write accepted, read rejected
        run_operation(1, 1, 8'hA5);
        empty_simultaneous_count++;

        if (model_count == 1 && !empty)
            $display("PASS: Write accepted and read rejected while empty");
        else begin
            $display("FAIL: Incorrect empty-boundary behavior");
            errors++;
        end

        // Read back the written value
        run_operation(0, 1, 0);

        if (empty)
            $display("PASS: Newly written data read correctly");
        else begin
            $display("FAIL: FIFO did not become empty");
            errors++;
        end

        // TEST 4: Randomized operations
        $display("\nTEST 4: Randomized testing");

        for (i = 0; i < 200; i++) begin

            operation = $urandom_range(0, 3);

            case (operation)
                0: run_operation(0, 0, 0);
                1: run_operation(1, 0,
                    DATA_WIDTH'($urandom_range(0, 255)));
                2: run_operation(0, 1, 0);
                3: run_operation(1, 1,
                    DATA_WIDTH'($urandom_range(0, 255)));
            endcase

        end

        @(negedge clk);
        wr_en = 0;
        rd_en = 0;

        // Verification report
        $display("\n======================================");
        $display("       FIFO VERIFICATION REPORT");
        $display("======================================");

        $display("\nFIFO STATES:");
        $display("Empty:   %0d", empty_count);
        $display("Full:    %0d", full_count);
        $display("Partial: %0d", partial_count);

        $display("\nOPERATIONS:");
        $display("Write only:    %0d", write_only_count);
        $display("Read only:     %0d", read_only_count);
        $display("Simultaneous:  %0d", simultaneous_count);

        $display("\nBLOCKED OPERATIONS:");
        $display("Blocked writes: %0d", blocked_write_count);
        $display("Blocked reads:  %0d", blocked_read_count);

        $display("\nPOINTER WRAPAROUND:");
        $display("Write pointer wraps: %0d", wr_wrap_count);
        $display("Read pointer wraps:  %0d", rd_wrap_count);

        $display("\nBOUNDARY TESTS:");
        $display("Full simultaneous tests:  %0d",
                 full_simultaneous_count);
        $display("Empty simultaneous tests: %0d",
                 empty_simultaneous_count);

        $display("\n======================================");

        if (errors == 0 &&
            wr_wrap_count > 0 &&
            rd_wrap_count > 0 &&
            full_simultaneous_count > 0 &&
            empty_simultaneous_count > 0)
            $display("ALL FIFO TESTS PASSED");
        else
            $display("FIFO TESTS FAILED: %0d errors", errors);

        $display("======================================");

        #10;
        $finish;

    end

endmodule
