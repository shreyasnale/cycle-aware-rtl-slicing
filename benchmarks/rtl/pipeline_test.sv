module pipeline_test (
    input  logic       clk,
    input  logic       rst,
    input  logic [3:0] data_in,
    output logic [3:0] output_value
);

    logic [3:0] stage1;
    logic [3:0] stage2;
    logic [3:0] stage3;

    always_ff @(posedge clk) begin
        if (rst) begin
            stage1 <= 4'd0;
            stage2 <= 4'd0;
            stage3 <= 4'd0;
        end
        else begin
            stage1 <= data_in + 4'd1;
            stage2 <= stage1 + 4'd1;
            stage3 <= stage2 + 4'd1;
        end
    end

    assign output_value = stage3;

endmodule
