module fsm_unrelated_test (
    input  logic       clk,
    input  logic       rst,
    input  logic       start,
    input  logic [3:0] extra_in,
    output logic [1:0] state,
    output logic [3:0] unrelated_out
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

    // Independent sequential cone: same clock, no dependency on FSM state.
    always_ff @(posedge clk) begin
        unrelated_out <= extra_in + 4'd1;
    end
endmodule
