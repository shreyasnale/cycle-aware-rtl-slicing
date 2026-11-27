`timescale 1ns/1ps

// Drives the miter produced by generate_miter.py for the mixed_test
// benchmark (feedback counter `count`, plus data_copy/debug_value/
// status/other_value) and checks that `match` stays 1 every cycle.
//
// Build the DUT first, e.g. for criterion=count, cycle=1:
//   python src/cycle_slicing/cycle_slice_tool_v4_portfix.py \
//       --mlir benchmarks/mlir/mixed_test_hw.mlir \
//       --output count --cycle 1 --reduced /tmp/reduced.mlir
//   python src/cycle_slicing/generate_miter.py \
//       --original benchmarks/mlir/mixed_test_hw.mlir \
//       --reduced /tmp/reduced.mlir --criterion count \
//       --output /tmp/miter.mlir
//   circt-opt /tmp/miter.mlir
//   circt-opt --lower-seq-to-sv /tmp/miter.mlir | circt-opt --export-verilog -o miter.sv
//   iverilog -o sim miter.sv benchmarks/tb/tb_miter_mixed_test.sv
//   vvp sim
//
// The criterion output is always 4 bits wide here (count, debug_value,
// data_copy); if you run this against `status` or `other_value`
// (both i1), change `orig_crit`/`redu_crit` below to `wire` (1 bit)
// and drop the [3:0] range.

module tb_miter_mixed_test;

  reg clk = 0;
  reg rst = 1;
  reg enable = 0;
  reg mode = 0;
  reg [3:0] data_in = 0;

  wire match;
  wire [3:0] orig_crit;
  wire [3:0] redu_crit;

  // NOTE: the output port names on `miter` are orig_<criterion> and
  // redu_<criterion> -- e.g. orig_count/redu_count for --criterion count.
  // Rename the two port connections below to match whichever criterion
  // you actually built the miter for.
  miter dut (
    .clk(clk),
    .rst(rst),
    .enable(enable),
    .mode(mode),
    .data_in(data_in),
    .match(match),
    .orig_count(orig_crit),
    .redu_count(redu_crit)
  );

  always #5 clk = ~clk;

  integer cycle;
  integer mismatches = 0;

  initial begin
    rst = 1;
    enable = 0;
    mode = 0;
    data_in = 0;
    repeat (2) @(posedge clk);
    rst = 0;

    for (cycle = 0; cycle < 30; cycle = cycle + 1) begin
      enable = $random;
      mode = $random;
      data_in = $random;
      if (cycle == 15) rst = 1;
      if (cycle == 16) rst = 0;

      @(posedge clk);
      #1;
      if (match !== 1'b1) begin
        $display("MISMATCH at cycle %0d: orig=%0d redu=%0d (enable=%0d mode=%0d data_in=%0d rst=%0d)",
                  cycle, orig_crit, redu_crit, enable, mode, data_in, rst);
        mismatches = mismatches + 1;
      end
    end

    if (mismatches == 0)
      $display("PASS: reduced module matched original on every cycle (%0d cycles checked).", cycle);
    else
      $display("FAIL: %0d mismatching cycle(s) out of %0d.", mismatches, cycle);

    $finish;
  end

endmodule
