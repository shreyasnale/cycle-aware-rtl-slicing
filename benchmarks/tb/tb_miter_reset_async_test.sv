`timescale 1ns/1ps

module tb_miter_reset_async_test;

    logic clk;
    logic rst;
    logic [3:0] data_in;
    logic match;
    logic [3:0] orig_output_value;
    logic [3:0] redu_output_value;

    miter dut (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .match(match),
        .orig_output_value(orig_output_value),
        .redu_output_value(redu_output_value)
    );

    // Clock generation: 10ns period
    initial clk = 0;
    always #5 clk = ~clk;

    integer i;
    integer errors;

    initial begin
        errors = 0;
        rst = 1;
        data_in = 4'd0;

        // Hold initial reset through the first couple of clock edges
        @(posedge clk);
        @(posedge clk);

        // Release reset ASYNCHRONOUSLY, mid-cycle (not aligned to a clock edge)
        #2 rst = 0;

        for (i = 0; i < 20; i = i + 1) begin
            // Stimulus set before the sampling edge (race-free pattern)
            data_in = i[3:0];

            if (i == 10) begin
                // Re-assert and release reset ASYNCHRONOUSLY, mid-cycle,
                // with no clock edge occurring during the pulse. This
                // specifically exercises the async-reset path rather than
                // reusing the sync-reset stimulus style.
                #2 rst = 1;
                #1 rst = 0;
            end

            @(posedge clk);

            if (match !== 1'b1) begin
                errors = errors + 1;
                $display("MISMATCH at cycle %0d: orig=%0d redu=%0d", i, orig_output_value, redu_output_value);
            end
        end

        if (errors == 0)
            $display("PASS: reduced module matched original on every cycle (20 cycles checked).");
        else
            $display("FAIL: %0d mismatches detected.", errors);

        $finish;
    end

endmodule
