`timescale 1ns/1ps

module tb_miter_multi_reg_converge_test;

    logic       clk;
    logic       rst;
    logic [3:0] data_a;
    logic [3:0] data_b;
    logic [3:0] data_c;
    logic [3:0] extra_in;

    wire        match;
    wire [3:0]  orig_output_value;
    wire [3:0]  redu_output_value;

    miter dut (
        .clk(clk),
        .rst(rst),
        .data_a(data_a),
        .data_b(data_b),
        .data_c(data_c),
        .extra_in(extra_in),
        .match(match),
        .orig_output_value(orig_output_value),
        .redu_output_value(redu_output_value)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    integer cycle;

    initial begin
        rst     = 1'b1;
        data_a  = 4'd0;
        data_b  = 4'd0;
        data_c  = 4'd0;
        extra_in = 4'd0;

        cycle = 0;

        repeat (2) @(posedge clk);
        #1;

        rst = 1'b0;

        repeat (18) begin
            @(negedge clk);

            data_a   = cycle + 4'd1;
            data_b   = cycle + 4'd2;
            data_c   = cycle + 4'd3;
            extra_in = cycle + 4'd7;

            @(posedge clk);
            #1;

            if (match !== 1'b1) begin
                $display("FAIL cycle=%0d orig=%0d reduced=%0d",
                         cycle, orig_output_value, redu_output_value);
                $finish;
            end

            $display("PASS cycle=%0d orig=%0d reduced=%0d",
                     cycle, orig_output_value, redu_output_value);

            cycle = cycle + 1;
        end

        $display("MULTI-REGISTER CONVERGENCE MITER: PASS");
        $finish;
    end

endmodule
