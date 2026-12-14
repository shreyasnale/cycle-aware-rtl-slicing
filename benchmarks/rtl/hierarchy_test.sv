module child (
    input  logic [3:0] data_in,
    output logic [3:0] result
);
    assign result = data_in + 4'd1;
endmodule

module top (
    input  logic [3:0] data_in,
    output logic [3:0] output_value
);

    child child_inst (
        .data_in(data_in),
        .result(output_value)
    );

endmodule
