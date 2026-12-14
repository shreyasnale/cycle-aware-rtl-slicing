module pipeline_unrelated_test_orig(	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:1
  input        clk,	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:44
               rst,	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:58
  input  [3:0] data_in,	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:72
               extra_in,	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:90
  output [3:0] output_value,	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:110
               unrelated_out	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:133
);

  reg  [3:0] stage2;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:17:15
  reg  [3:0] stage1;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:16:15
  wire       _GEN = ~rst;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:10:10
  reg  [3:0] stage3;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:18:15
  reg  [3:0] unrelated_reg;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:19:22
  always @(posedge clk) begin	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:15:10
    stage1 <= _GEN ? data_in + 4'h1 : 4'h0;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:4:14, :5:14, :6:10, :10:10, :11:10, :16:15
    stage2 <= _GEN ? stage1 + 4'h1 : 4'h0;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:4:14, :5:14, :7:10, :10:10, :12:10, :16:15, :17:15
    stage3 <= _GEN ? stage2 + 4'h1 : 4'h0;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:4:14, :5:14, :8:10, :10:10, :13:10, :17:15, :18:15
    unrelated_reg <= _GEN ? extra_in + 4'h1 : 4'h0;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:4:14, :5:14, :9:10, :10:10, :14:10, :19:22
  end // always @(posedge)
  `ifdef ENABLE_INITIAL_REG_	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:1
    `ifdef FIRRTL_BEFORE_INITIAL	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:1
      `FIRRTL_BEFORE_INITIAL	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:1
    `endif // FIRRTL_BEFORE_INITIAL
    initial begin	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:1
      automatic logic [31:0] _RANDOM[0:0];	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:1
      `ifdef INIT_RANDOM_PROLOG_	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:1
        `INIT_RANDOM_PROLOG_	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:1
      `endif // INIT_RANDOM_PROLOG_
      `ifdef RANDOMIZE_REG_INIT	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:1
        for (logic  i = 1'h0; i < 1'h1; i += 1'h1) begin
          _RANDOM[/*Zero width*/ 1'b0] = `RANDOM;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:1
        end	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:1
        stage1 = _RANDOM[/*Zero width*/ 1'b0][3:0];	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:1, :16:15
        stage2 = _RANDOM[/*Zero width*/ 1'b0][7:4];	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:1, :17:15
        stage3 = _RANDOM[/*Zero width*/ 1'b0][11:8];	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:1, :18:15
        unrelated_reg = _RANDOM[/*Zero width*/ 1'b0][15:12];	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:1, :19:22
      `endif // RANDOMIZE_REG_INIT
    end // initial
    `ifdef FIRRTL_AFTER_INITIAL	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:1
      `FIRRTL_AFTER_INITIAL	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:1:1
    `endif // FIRRTL_AFTER_INITIAL
  `endif // ENABLE_INITIAL_REG_
  assign output_value = stage3;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:18:15, :20:5
  assign unrelated_out = unrelated_reg;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:19:22, :20:5
endmodule

module pipeline_unrelated_test_reduced(	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:1
  input        clk,	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:47
               rst,	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:61
  input  [3:0] data_in,	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:75
               extra_in,	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:93
  output [3:0] output_value	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:113
);

  reg  [3:0] stage2;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:36:15
  reg  [3:0] stage1;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:35:15
  wire       _GEN = ~rst;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:30:10
  reg  [3:0] stage3;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:37:15
  always @(posedge clk) begin	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:34:10
    stage1 <= _GEN ? data_in + 4'h1 : 4'h0;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:25:14, :26:14, :27:10, :30:10, :31:10, :35:15
    stage2 <= _GEN ? stage1 + 4'h1 : 4'h0;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:25:14, :26:14, :28:10, :30:10, :32:10, :35:15, :36:15
    stage3 <= _GEN ? stage2 + 4'h1 : 4'h0;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:25:14, :26:14, :29:10, :30:10, :33:10, :36:15, :37:15
  end // always @(posedge)
  `ifdef ENABLE_INITIAL_REG_	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:1
    `ifdef FIRRTL_BEFORE_INITIAL	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:1
      `FIRRTL_BEFORE_INITIAL	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:1
    `endif // FIRRTL_BEFORE_INITIAL
    initial begin	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:1
      automatic logic [31:0] _RANDOM[0:0];	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:1
      `ifdef INIT_RANDOM_PROLOG_	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:1
        `INIT_RANDOM_PROLOG_	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:1
      `endif // INIT_RANDOM_PROLOG_
      `ifdef RANDOMIZE_REG_INIT	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:1
        for (logic  i = 1'h0; i < 1'h1; i += 1'h1) begin
          _RANDOM[/*Zero width*/ 1'b0] = `RANDOM;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:1
        end	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:1
        stage1 = _RANDOM[/*Zero width*/ 1'b0][3:0];	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:1, :35:15
        stage2 = _RANDOM[/*Zero width*/ 1'b0][7:4];	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:1, :36:15
        stage3 = _RANDOM[/*Zero width*/ 1'b0][11:8];	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:1, :37:15
      `endif // RANDOMIZE_REG_INIT
    end // initial
    `ifdef FIRRTL_AFTER_INITIAL	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:1
      `FIRRTL_AFTER_INITIAL	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:23:1
    `endif // FIRRTL_AFTER_INITIAL
  `endif // ENABLE_INITIAL_REG_
  assign output_value = stage3;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:37:15, :38:5
endmodule

module miter(	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:41:1
  input        clk,	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:41:21
               rst,	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:41:35
  input  [3:0] data_in,	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:41:49
               extra_in,	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:41:67
  output       match,	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:41:87
  output [3:0] orig_output_value,	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:41:103
               redu_output_value	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:41:131
);

  wire [3:0] _redu_output_value;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:43:26
  wire [3:0] _orig_output_value;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:42:47
  pipeline_unrelated_test_orig orig (	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:42:47
    .clk           (clk),
    .rst           (rst),
    .data_in       (data_in),
    .extra_in      (extra_in),
    .output_value  (_orig_output_value),
    .unrelated_out (/* unused */)
  );	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:42:47
  pipeline_unrelated_test_reduced redu (	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:43:26
    .clk          (clk),
    .rst          (rst),
    .data_in      (data_in),
    .extra_in     (extra_in),
    .output_value (_redu_output_value)
  );	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:43:26
  assign match = _orig_output_value == _redu_output_value;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:42:47, :43:26, :44:14, :45:5
  assign orig_output_value = _orig_output_value;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:42:47, :45:5
  assign redu_output_value = _redu_output_value;	// .\benchmarks\mlir\miter_pipeline_unrelated_test.mlir:43:26, :45:5
endmodule

