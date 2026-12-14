module f1_fsm (
    input  logic       clk,
    input  logic       tick,
    input  logic       trigger,
    input  logic       timeout,
    input  logic       stop,
    output logic       en_lfsr,
    output logic       start_delay,
    output logic [9:0] ledr,
    output logic       count_en,
    output logic show_time
);


    // define states
    typedef enum {IDLE, LIGHTS, START, WAIT, REACT} my_state;
    my_state current_state, next_state;

    // initial state
    initial current_state = IDLE;

    // state registers
    always_ff @(posedge clk)
        current_state <= next_state;
    
    // next state logic
    always_comb begin
        next_state = current_state;
        case (current_state)
            IDLE:   if (trigger)         next_state = LIGHTS;
            LIGHTS: if (ledr == 10'h3FF) next_state = START;
            START:                       next_state = WAIT;
            WAIT:   if (timeout)         next_state = REACT;
            REACT:  if (stop)            next_state = IDLE;
            default:                     next_state = IDLE;
        endcase
    end

    // lights logic
    always_ff @(posedge clk) begin
        if (current_state == IDLE || timeout) ledr <= 10'd0;
        else if (current_state == LIGHTS && tick) ledr <= {1'b1, ledr[9:1]};
    end

    // output logic
    always_comb begin
        en_lfsr = (current_state == IDLE || current_state == LIGHTS);
        start_delay = (current_state == START);
        count_en = (current_state == REACT);
        show_time = (current_state == IDLE);
    end

endmodule