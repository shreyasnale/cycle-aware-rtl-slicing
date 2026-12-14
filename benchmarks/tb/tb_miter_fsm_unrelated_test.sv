`timescale 1ns/1ps

module tb_miter_fsm_unrelated_test;

    logic clk;
    logic rst;
    logic start;
    logic [3:0] extra_in;
    logic match;
    logic [1:0] orig_state;
    logic [1:0] redu_state;

    miter dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .extra_in(extra_in),
        .match(match),
        .orig_state(orig_state),
        .redu_state(redu_state)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer i;
    integer errors;

    initial begin
        errors = 0;
        rst = 1;
        start = 0;
        extra_in = 4'd0;

        @(posedge clk);
        @(posedge clk);
        #1;

        rst = 0;
        start = 1;

        for (i = 0; i < 20; i = i + 1) begin
            // Stimulus set before the sampling edge (race-free pattern);
            // extra_in varies independently of the FSM stimulus, to
            // confirm the unrelated logic running in the original
            // module doesn't affect the criterion signal.
            extra_in = i[3:0];

            if (i == 10) rst = 1;
            if (i == 11) rst = 0;

            @(posedge clk);
            #1; // settle: let nonblocking register updates retire before sampling

            if (match !== 1'b1) begin
                errors = errors + 1;
                $display("MISMATCH at cycle %0d: orig_state=%0d redu_state=%0d", i, orig_state, redu_state);
            end
        end

        if (errors == 0)
            $display("PASS: reduced module matched original on every cycle (20 cycles checked).");
        else
            $display("FAIL: %0d mismatches detected.", errors);

        $finish;
    end

endmodule
