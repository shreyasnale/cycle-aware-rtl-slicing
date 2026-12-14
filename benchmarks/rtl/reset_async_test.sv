module reset_async_test (
    input  logic       clk,
    input  logic       rst,
    input  logic [3:0] data_in,
    output logic [3:0] output_value
);
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            output_value <= 4'd0;
        else
            output_value <= data_in + 4'd1;
    end
endmodule
