`timescale 1ns/1ps

module tb_miter;

    reg        clk;
    reg        rst;
    reg  [3:0] data_in;
    reg  [3:0] extra_in;

    wire       match;
    wire [3:0] orig_output_value;
    wire [3:0] redu_output_value;

    miter dut (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .extra_in(extra_in),
        .match(match),
        .orig_output_value(orig_output_value),
        .redu_output_value(redu_output_value)
    );

    initial begin
        clk      = 1'b0;
        rst      = 1'b1;
        data_in  = 4'd0;
        extra_in = 4'd0;
    end

    always #5 clk = ~clk;

    integer cycle;

    initial begin
        $display("Starting pipeline miter simulation...");

        // Hold reset for two clock cycles.
        repeat (2) @(posedge clk);
        rst = 1'b0;

        for (cycle = 0; cycle < 20; cycle = cycle + 1) begin
            @(negedge clk);

            case (cycle)
                0: data_in = 4'd1;
                1: data_in = 4'd2;
                2: data_in = 4'd3;
                3: data_in = 4'd4;
                4: data_in = 4'd5;
                5: data_in = 4'd7;
                6: data_in = 4'd9;
                7: data_in = 4'd2;
                8: data_in = 4'd12;
                9: data_in = 4'd4;
                default: data_in = cycle[3:0];
            endcase

            extra_in = cycle[3:0];

            #1;

            if (match !== 1'b1) begin
                $display("FAIL: cycle=%0d data_in=%0d orig=%0d reduced=%0d match=%b",
                         cycle, data_in,
                         orig_output_value,
                         redu_output_value,
                         match);
                $finish;
            end

            $display("PASS: cycle=%0d data_in=%0d output=%0d",
                     cycle, data_in, orig_output_value);
        end

        $display("=================================");
        $display("PIPELINE MITER SIMULATION: PASS");
        $display("20 cycles matched.");
        $display("=================================");

        $finish;
    end

endmodule
