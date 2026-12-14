module fsm_test (
    input  logic       clk,
    input  logic       rst,
    input  logic       start,
    output logic [1:0] state
);
    localparam IDLE = 2'd0;
    localparam RUN  = 2'd1;
    localparam DONE = 2'd2;

    always_ff @(posedge clk) begin
        if (rst)
            state <= IDLE;
        else begin
            case (state)
                IDLE: state <= start ? RUN : IDLE;
                RUN:  state <= DONE;
                DONE: state <= IDLE;
                default: state <= IDLE;
            endcase
        end
    end
endmodule
