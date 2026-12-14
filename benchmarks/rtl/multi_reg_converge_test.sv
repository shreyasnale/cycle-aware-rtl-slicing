module multi_reg_converge_test (
    input  logic       clk,
    input  logic       rst,
    input  logic [3:0] data_a,
    input  logic [3:0] data_b,
    input  logic [3:0] data_c,
    input  logic [3:0] extra_in,
    output logic [3:0] output_value,
    output logic [3:0] unrelated_out
);
    logic [3:0] reg_a, reg_b, reg_c, unrelated_reg;

    always_ff @(posedge clk) begin
        if (rst) begin
            reg_a         <= 4'd0;
            reg_b         <= 4'd0;
            reg_c         <= 4'd0;
            unrelated_reg <= 4'd0;
        end else begin
            reg_a         <= data_a;
            reg_b         <= data_b;
            reg_c         <= data_c;
            unrelated_reg <= extra_in + 4'd1;
        end
    end

    assign output_value  = reg_a + reg_b + reg_c;
    assign unrelated_out = unrelated_reg;
endmodule
