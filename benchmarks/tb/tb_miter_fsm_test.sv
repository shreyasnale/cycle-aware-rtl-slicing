`timescale 1ns/1ps

module tb_miter_fsm_test;

    logic clk;
    logic rst;
    logic start;
    logic match;
    logic [1:0] orig_state;
    logic [1:0] redu_state;

    miter dut (
        .clk(clk),
        .rst(rst),
        .start(start),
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

        // Hold reset through the first couple of edges
        @(posedge clk);
        @(posedge clk);
        #1;

        rst = 0;
        start = 1;   // keep start asserted; FSM should free-run IDLE->RUN->DONE->IDLE...

        for (i = 0; i < 20; i = i + 1) begin
            if (i == 10) begin
                // Re-engage reset mid-run, release next cycle
                rst = 1;
            end
            if (i == 11) begin
                rst = 0;
            end

            @(posedge clk);
            #1; // settle: let the nonblocking register update retire before sampling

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
