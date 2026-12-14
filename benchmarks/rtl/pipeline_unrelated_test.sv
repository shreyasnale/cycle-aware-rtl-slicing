module pipeline_unrelated_test (
    input  logic       clk,
    input  logic       rst,
    input  logic [3:0] data_in,
    input  logic [3:0] extra_in,
    output logic [3:0] output_value,
    output logic [3:0] unrelated_out
);

    logic [3:0] stage1;
    logic [3:0] stage2;
    logic [3:0] stage3;
    logic [3:0] unrelated_reg;

    always_ff @(posedge clk) begin
        if (rst) begin
            stage1        <= 4'd0;
            stage2        <= 4'd0;
            stage3        <= 4'd0;
            unrelated_reg <= 4'd0;
        end
        else begin
            stage1        <= data_in + 4'd1;
            stage2        <= stage1 + 4'd1;
            stage3        <= stage2 + 4'd1;
            unrelated_reg <= extra_in + 4'd1;
        end
    end

    assign output_value  = stage3;
    assign unrelated_out = unrelated_reg;

endmodule
