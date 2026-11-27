`timescale 1ns/1ps

// Drives the miter produced by generate_miter.py for the
// temporal_chain benchmark and checks that `match` stays 1 on
// every cycle. Adapt the port list (and stimulus) for other
// designs with a different primary-input set, e.g. mixed_test
// (clk, rst, enable, mode, data_in).
//
// Build the DUT first:
//   python src/cycle_slicing/cycle_slice_tool_v4_portfix.py \
//       --mlir benchmarks/mlir/temporal_chain_hw.mlir \
//       --output output_value --cycle <k> --reduced /tmp/reduced.mlir
//   python src/cycle_slicing/generate_miter.py \
//       --original benchmarks/mlir/temporal_chain_hw.mlir \
//       --reduced /tmp/reduced.mlir --criterion output_value \
//       --output /tmp/miter.mlir
//   circt-opt /tmp/miter.mlir   # syntax check first
//   circt-opt --lower-seq-to-sv /tmp/miter.mlir | circt-opt --export-verilog -o miter.sv
//   iverilog -o sim miter.sv benchmarks/tb/tb_miter_temporal_chain.sv
//   vvp sim

module tb_miter_temporal_chain;

  reg clk = 0;
  reg rst = 1;
  reg [3:0] data_in = 0;

  wire match;
  wire [3:0] orig_output_value;
  wire [3:0] redu_output_value;

  miter dut (
    .clk(clk),
    .rst(rst),
    .data_in(data_in),
    .match(match),
    .orig_output_value(orig_output_value),
    .redu_output_value(redu_output_value)
  );

  always #5 clk = ~clk;

  integer cycle;
  integer mismatches = 0;

  initial begin
    // hold reset for 2 cycles so both the original and reduced
    // register chains start from the same known state
    rst = 1;
    data_in = 0;
    repeat (2) @(posedge clk);
    rst = 0;

    for (cycle = 0; cycle < 20; cycle = cycle + 1) begin
      data_in = $random;
      @(posedge clk);
      #1; // let combinational logic settle before sampling
      if (match !== 1'b1) begin
        $display("MISMATCH at cycle %0d: orig=%0d redu=%0d (data_in=%0d rst=%0d)",
                  cycle, orig_output_value, redu_output_value, data_in, rst);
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
