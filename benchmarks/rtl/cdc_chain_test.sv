module cdc_chain_test (
    input  logic       clk_a,
    input  logic       clk_b,
    input  logic [3:0] data_in,
    output logic [3:0] output_value
);

    logic [3:0] reg_b;
    logic [3:0] next_a;
    logic [3:0] reg_a;

    always_ff @(posedge clk_b)
        reg_b <= data_in + 4'd1;

    assign next_a = reg_b + 4'd1;

    always_ff @(posedge clk_a)
        reg_a <= next_a;

    assign output_value = reg_a;

endmodule
