module multi_reg_converge_test_orig(	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:1
  input        clk,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:44
               rst,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:58
  input  [3:0] data_a,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:72
               data_b,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:89
               data_c,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:106
               extra_in,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:123
  output [3:0] output_value,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:143
               unrelated_out	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:166
);

  wire       _GEN = ~rst;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:7:10
  reg  [3:0] reg_a;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:13:14
  reg  [3:0] reg_b;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:14:14
  reg  [3:0] reg_c;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:15:14
  reg  [3:0] unrelated_reg;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:16:22
  always @(posedge clk) begin	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:12:10
    reg_a <= _GEN ? data_a : 4'h0;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:5:14, :7:10, :8:10, :13:14
    reg_b <= _GEN ? data_b : 4'h0;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:5:14, :7:10, :9:10, :14:14
    reg_c <= _GEN ? data_c : 4'h0;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:5:14, :7:10, :10:10, :15:14
    unrelated_reg <= _GEN ? extra_in + 4'h1 : 4'h0;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:4:14, :5:14, :6:10, :7:10, :11:10, :16:22
  end // always @(posedge)
  `ifdef ENABLE_INITIAL_REG_	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:1
    `ifdef FIRRTL_BEFORE_INITIAL	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:1
      `FIRRTL_BEFORE_INITIAL	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:1
    `endif // FIRRTL_BEFORE_INITIAL
    initial begin	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:1
      automatic logic [31:0] _RANDOM[0:0];	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:1
      `ifdef INIT_RANDOM_PROLOG_	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:1
        `INIT_RANDOM_PROLOG_	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:1
      `endif // INIT_RANDOM_PROLOG_
      `ifdef RANDOMIZE_REG_INIT	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:1
        for (logic  i = 1'h0; i < 1'h1; i += 1'h1) begin
          _RANDOM[/*Zero width*/ 1'b0] = `RANDOM;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:1
        end	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:1
        reg_a = _RANDOM[/*Zero width*/ 1'b0][3:0];	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:1, :13:14
        reg_b = _RANDOM[/*Zero width*/ 1'b0][7:4];	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:1, :14:14
        reg_c = _RANDOM[/*Zero width*/ 1'b0][11:8];	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:1, :15:14
        unrelated_reg = _RANDOM[/*Zero width*/ 1'b0][15:12];	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:1, :16:22
      `endif // RANDOMIZE_REG_INIT
    end // initial
    `ifdef FIRRTL_AFTER_INITIAL	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:1
      `FIRRTL_AFTER_INITIAL	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:1:1
    `endif // FIRRTL_AFTER_INITIAL
  `endif // ENABLE_INITIAL_REG_
  assign output_value = reg_a + reg_b + reg_c;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:13:14, :14:14, :15:14, :17:10, :18:5
  assign unrelated_out = unrelated_reg;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:16:22, :18:5
endmodule

module multi_reg_converge_test_reduced(	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:1
  input        clk,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:47
               rst,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:61
  input  [3:0] data_a,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:75
               data_b,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:92
               data_c,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:109
               extra_in,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:126
  output [3:0] output_value	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:146
);

  wire       _GEN = ~rst;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:24:10
  reg  [3:0] reg_a;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:29:14
  reg  [3:0] reg_b;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:30:14
  reg  [3:0] reg_c;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:31:14
  always @(posedge clk) begin	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:28:10
    reg_a <= _GEN ? data_a : 4'h0;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:23:14, :24:10, :25:10, :29:14
    reg_b <= _GEN ? data_b : 4'h0;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:23:14, :24:10, :26:10, :30:14
    reg_c <= _GEN ? data_c : 4'h0;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:23:14, :24:10, :27:10, :31:14
  end // always @(posedge)
  `ifdef ENABLE_INITIAL_REG_	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:1
    `ifdef FIRRTL_BEFORE_INITIAL	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:1
      `FIRRTL_BEFORE_INITIAL	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:1
    `endif // FIRRTL_BEFORE_INITIAL
    initial begin	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:1
      automatic logic [31:0] _RANDOM[0:0];	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:1
      `ifdef INIT_RANDOM_PROLOG_	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:1
        `INIT_RANDOM_PROLOG_	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:1
      `endif // INIT_RANDOM_PROLOG_
      `ifdef RANDOMIZE_REG_INIT	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:1
        for (logic  i = 1'h0; i < 1'h1; i += 1'h1) begin
          _RANDOM[/*Zero width*/ 1'b0] = `RANDOM;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:1
        end	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:1
        reg_a = _RANDOM[/*Zero width*/ 1'b0][3:0];	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:1, :29:14
        reg_b = _RANDOM[/*Zero width*/ 1'b0][7:4];	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:1, :30:14
        reg_c = _RANDOM[/*Zero width*/ 1'b0][11:8];	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:1, :31:14
      `endif // RANDOMIZE_REG_INIT
    end // initial
    `ifdef FIRRTL_AFTER_INITIAL	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:1
      `FIRRTL_AFTER_INITIAL	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:21:1
    `endif // FIRRTL_AFTER_INITIAL
  `endif // ENABLE_INITIAL_REG_
  assign output_value = reg_a + reg_b + reg_c;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:29:14, :30:14, :31:14, :32:10, :33:5
endmodule

module miter(	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:36:1
  input        clk,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:36:21
               rst,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:36:35
  input  [3:0] data_a,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:36:49
               data_b,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:36:66
               data_c,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:36:83
               extra_in,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:36:100
  output       match,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:36:120
  output [3:0] orig_output_value,	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:36:136
               redu_output_value	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:36:164
);

  wire [3:0] _redu_output_value;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:38:26
  wire [3:0] _orig_output_value;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:37:47
  multi_reg_converge_test_orig orig (	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:37:47
    .clk           (clk),
    .rst           (rst),
    .data_a        (data_a),
    .data_b        (data_b),
    .data_c        (data_c),
    .extra_in      (extra_in),
    .output_value  (_orig_output_value),
    .unrelated_out (/* unused */)
  );	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:37:47
  multi_reg_converge_test_reduced redu (	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:38:26
    .clk          (clk),
    .rst          (rst),
    .data_a       (data_a),
    .data_b       (data_b),
    .data_c       (data_c),
    .extra_in     (extra_in),
    .output_value (_redu_output_value)
  );	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:38:26
  assign match = _orig_output_value == _redu_output_value;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:37:47, :38:26, :39:14, :40:5
  assign orig_output_value = _orig_output_value;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:37:47, :40:5
  assign redu_output_value = _redu_output_value;	// benchmarks\mlir\miter_multi_reg_converge_test.mlir:38:26, :40:5
endmodule

