module pipeline_test_orig(	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:1
  input        clk,	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:34
               rst,	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:48
  input  [3:0] data_in,	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:62
  output [3:0] output_value	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:81
);

  reg  [3:0] stage2;	// .\benchmarks\mlir\miter_pipeline_test.mlir:15:15
  reg  [3:0] stage1;	// .\benchmarks\mlir\miter_pipeline_test.mlir:14:15
  wire       _GEN = ~rst;	// .\benchmarks\mlir\miter_pipeline_test.mlir:9:10
  reg  [3:0] stage3;	// .\benchmarks\mlir\miter_pipeline_test.mlir:16:15
  always @(posedge clk) begin	// .\benchmarks\mlir\miter_pipeline_test.mlir:13:10
    stage1 <= _GEN ? data_in + 4'h1 : 4'h0;	// .\benchmarks\mlir\miter_pipeline_test.mlir:4:14, :5:14, :6:10, :9:10, :10:10, :14:15
    stage2 <= _GEN ? stage1 + 4'h1 : 4'h0;	// .\benchmarks\mlir\miter_pipeline_test.mlir:4:14, :5:14, :7:10, :9:10, :11:10, :14:15, :15:15
    stage3 <= _GEN ? stage2 + 4'h1 : 4'h0;	// .\benchmarks\mlir\miter_pipeline_test.mlir:4:14, :5:14, :8:10, :9:10, :12:10, :15:15, :16:15
  end // always @(posedge)
  `ifdef ENABLE_INITIAL_REG_	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:1
    `ifdef FIRRTL_BEFORE_INITIAL	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:1
      `FIRRTL_BEFORE_INITIAL	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:1
    `endif // FIRRTL_BEFORE_INITIAL
    initial begin	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:1
      automatic logic [31:0] _RANDOM[0:0];	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:1
      `ifdef INIT_RANDOM_PROLOG_	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:1
        `INIT_RANDOM_PROLOG_	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:1
      `endif // INIT_RANDOM_PROLOG_
      `ifdef RANDOMIZE_REG_INIT	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:1
        for (logic  i = 1'h0; i < 1'h1; i += 1'h1) begin
          _RANDOM[/*Zero width*/ 1'b0] = `RANDOM;	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:1
        end	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:1
        stage1 = _RANDOM[/*Zero width*/ 1'b0][3:0];	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:1, :14:15
        stage2 = _RANDOM[/*Zero width*/ 1'b0][7:4];	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:1, :15:15
        stage3 = _RANDOM[/*Zero width*/ 1'b0][11:8];	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:1, :16:15
      `endif // RANDOMIZE_REG_INIT
    end // initial
    `ifdef FIRRTL_AFTER_INITIAL	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:1
      `FIRRTL_AFTER_INITIAL	// .\benchmarks\mlir\miter_pipeline_test.mlir:1:1
    `endif // FIRRTL_AFTER_INITIAL
  `endif // ENABLE_INITIAL_REG_
  assign output_value = stage3;	// .\benchmarks\mlir\miter_pipeline_test.mlir:16:15, :17:5
endmodule

module pipeline_test_reduced(	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:1
  input        clk,	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:37
               rst,	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:51
  input  [3:0] data_in,	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:65
  output [3:0] output_value	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:84
);

  reg  [3:0] stage2;	// .\benchmarks\mlir\miter_pipeline_test.mlir:33:15
  reg  [3:0] stage1;	// .\benchmarks\mlir\miter_pipeline_test.mlir:32:15
  wire       _GEN = ~rst;	// .\benchmarks\mlir\miter_pipeline_test.mlir:27:10
  reg  [3:0] stage3;	// .\benchmarks\mlir\miter_pipeline_test.mlir:34:15
  always @(posedge clk) begin	// .\benchmarks\mlir\miter_pipeline_test.mlir:31:10
    stage1 <= _GEN ? data_in + 4'h1 : 4'h0;	// .\benchmarks\mlir\miter_pipeline_test.mlir:22:14, :23:14, :24:10, :27:10, :28:10, :32:15
    stage2 <= _GEN ? stage1 + 4'h1 : 4'h0;	// .\benchmarks\mlir\miter_pipeline_test.mlir:22:14, :23:14, :25:10, :27:10, :29:10, :32:15, :33:15
    stage3 <= _GEN ? stage2 + 4'h1 : 4'h0;	// .\benchmarks\mlir\miter_pipeline_test.mlir:22:14, :23:14, :26:10, :27:10, :30:10, :33:15, :34:15
  end // always @(posedge)
  `ifdef ENABLE_INITIAL_REG_	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:1
    `ifdef FIRRTL_BEFORE_INITIAL	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:1
      `FIRRTL_BEFORE_INITIAL	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:1
    `endif // FIRRTL_BEFORE_INITIAL
    initial begin	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:1
      automatic logic [31:0] _RANDOM[0:0];	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:1
      `ifdef INIT_RANDOM_PROLOG_	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:1
        `INIT_RANDOM_PROLOG_	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:1
      `endif // INIT_RANDOM_PROLOG_
      `ifdef RANDOMIZE_REG_INIT	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:1
        for (logic  i = 1'h0; i < 1'h1; i += 1'h1) begin
          _RANDOM[/*Zero width*/ 1'b0] = `RANDOM;	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:1
        end	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:1
        stage1 = _RANDOM[/*Zero width*/ 1'b0][3:0];	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:1, :32:15
        stage2 = _RANDOM[/*Zero width*/ 1'b0][7:4];	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:1, :33:15
        stage3 = _RANDOM[/*Zero width*/ 1'b0][11:8];	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:1, :34:15
      `endif // RANDOMIZE_REG_INIT
    end // initial
    `ifdef FIRRTL_AFTER_INITIAL	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:1
      `FIRRTL_AFTER_INITIAL	// .\benchmarks\mlir\miter_pipeline_test.mlir:20:1
    `endif // FIRRTL_AFTER_INITIAL
  `endif // ENABLE_INITIAL_REG_
  assign output_value = stage3;	// .\benchmarks\mlir\miter_pipeline_test.mlir:34:15, :35:5
endmodule

module miter(	// .\benchmarks\mlir\miter_pipeline_test.mlir:38:1
  input        clk,	// .\benchmarks\mlir\miter_pipeline_test.mlir:38:21
               rst,	// .\benchmarks\mlir\miter_pipeline_test.mlir:38:35
  input  [3:0] data_in,	// .\benchmarks\mlir\miter_pipeline_test.mlir:38:49
  output       match,	// .\benchmarks\mlir\miter_pipeline_test.mlir:38:68
  output [3:0] orig_output_value,	// .\benchmarks\mlir\miter_pipeline_test.mlir:38:84
               redu_output_value	// .\benchmarks\mlir\miter_pipeline_test.mlir:38:112
);

  wire [3:0] _redu_output_value;	// .\benchmarks\mlir\miter_pipeline_test.mlir:40:26
  wire [3:0] _orig_output_value;	// .\benchmarks\mlir\miter_pipeline_test.mlir:39:26
  pipeline_test_orig orig (	// .\benchmarks\mlir\miter_pipeline_test.mlir:39:26
    .clk          (clk),
    .rst          (rst),
    .data_in      (data_in),
    .output_value (_orig_output_value)
  );	// .\benchmarks\mlir\miter_pipeline_test.mlir:39:26
  pipeline_test_reduced redu (	// .\benchmarks\mlir\miter_pipeline_test.mlir:40:26
    .clk          (clk),
    .rst          (rst),
    .data_in      (data_in),
    .output_value (_redu_output_value)
  );	// .\benchmarks\mlir\miter_pipeline_test.mlir:40:26
  assign match = _orig_output_value == _redu_output_value;	// .\benchmarks\mlir\miter_pipeline_test.mlir:39:26, :40:26, :41:14, :42:5
  assign orig_output_value = _orig_output_value;	// .\benchmarks\mlir\miter_pipeline_test.mlir:39:26, :42:5
  assign redu_output_value = _redu_output_value;	// .\benchmarks\mlir\miter_pipeline_test.mlir:40:26, :42:5
endmodule

