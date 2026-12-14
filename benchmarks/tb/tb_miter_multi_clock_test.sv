`timescale 1ns/1ps

module tb_miter_multi_clock_test;

    logic clk_a;
    logic clk_b;
    logic [3:0] data_in;
    logic match;
    logic [3:0] orig_out_a;
    logic [3:0] redu_out_a;

    miter dut (
        .clk_a(clk_a),
        .clk_b(clk_b),
        .data_in(data_in),
        .match(match),
        .orig_out_a(orig_out_a),
        .redu_out_a(redu_out_a)
    );

    // Two independent, unrelated clock periods: deliberately NOT
    // commensurate, so clk_b's edges fall at essentially arbitrary
    // points relative to clk_a's. out_a's correctness must not depend
    // on clk_b's behavior at all.
    initial clk_a = 0;
    always #5 clk_a = ~clk_a;      // 10ns period

    initial clk_b = 0;
    always #3.5 clk_b = ~clk_b;    // 7ns period

    integer i;
    integer errors;

    initial begin
        errors = 0;
        data_in = 4'd0;

        for (i = 0; i < 20; i = i + 1) begin
            // Stimulus set before the sampling edge (race-free pattern)
            data_in = i[3:0];

            @(posedge clk_a);
            #1; // settle: let the nonblocking register update retire before sampling

            if (match !== 1'b1) begin
                errors = errors + 1;
                $display("MISMATCH at cycle %0d: orig_out_a=%0d redu_out_a=%0d", i, orig_out_a, redu_out_a);
            end
        end

        if (errors == 0)
            $display("PASS: reduced module matched original on every cycle (20 cycles checked).");
        else
            $display("FAIL: %0d mismatches detected.", errors);

        $finish;
    end

endmodule
