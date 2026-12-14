module multi_clock_test (
    input  logic       clk_a,
    input  logic       clk_b,
    input  logic [3:0] data_in,
    output logic [3:0] out_a,
    output logic [3:0] out_b
);
    always_ff @(posedge clk_a) begin
        out_a <= data_in + 4'd1;
    end

    always_ff @(posedge clk_b) begin
        out_b <= data_in + 4'd2;
    end
endmodule
