`timescale 1ns/1ps

module tb_miter_reset_dynamic_test;

  reg        clk;
  reg        rst;
  reg [3:0]  data_in;
  reg [3:0]  fallback;

  wire       match;
  wire [3:0] orig_output_value;
  wire [3:0] redu_output_value;

  integer cycle_count;
  integer fail_count;
  integer i;

  miter dut (
    .clk               (clk),
    .rst               (rst),
    .data_in           (data_in),
    .fallback          (fallback),
    .match              (match),
    .orig_output_value (orig_output_value),
    .redu_output_value (redu_output_value)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    cycle_count = 0;
    fail_count  = 0;

    // Initial synchronous reset
    rst      = 1;
    data_in  = 4'd0;
    fallback = 4'd5;

    repeat (2) @(posedge clk);

    // Release reset before normal operation
    rst = 0;

    for (i = 0; i < 20; i = i + 1) begin

      // Change inputs BEFORE the sampling edge
      if (i == 6) begin
        rst      = 1;
        fallback = 4'd9;
      end
      else if (i == 7) begin
        rst      = 0;
        fallback = 4'd2;
      end
      else begin
        fallback = fallback + 4'd1;
      end

      data_in = data_in + 4'd3;

      @(posedge clk);
      #1;

      cycle_count = cycle_count + 1;

      if (match !== 1'b1) begin
        fail_count = fail_count + 1;

        $display(
          "MISMATCH at cycle %0d: orig=%0d redu=%0d rst=%0d fallback=%0d data_in=%0d",
          cycle_count,
          orig_output_value,
          redu_output_value,
          rst,
          fallback,
          data_in
        );
      end
    end

    if (fail_count == 0)
      $display(
        "PASS: reduced module matched original on every cycle (%0d cycles checked).",
        cycle_count
      );
    else
      $display(
        "FAIL: %0d mismatches found out of %0d cycles checked.",
        fail_count, cycle_count
      );

    $finish;
  end

endmodule
