module form1_top (
    input  logic       MAX10_CLK1_50,
    input  logic [1:0] KEY,
    output logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4,
    output logic [9:0] LEDR
);

    logic [19:0] bcd;
    logic        tick_ms, tick_half; // clocks
    logic        timeout, en_lfsr, start_delay, count_en, show_time; // internal
    logic [13:0] prbs;
    logic [15:0] count;

    tick_gen #(.PERIOD(50000)) CLKTICK_MS (   // one tick every 50 000 clocks = 1 ms
        .clk  (MAX10_CLK1_50),
        .rst  (1'b0),
        .tick (tick_ms)
    );

    // Counts 1 ms ticks: tick_half is high for one tick_ms period every 0.5 s,
    // so the FSM (also clocked by tick_ms) sees it on exactly one edge.
    tick_gen #(.PERIOD(500)) CLKTICK_HALF (
        .clk  (tick_ms),
        .rst  (1'b0),
        .tick (tick_half)
    );

    f1_fsm F1_FSM (
        .clk (tick_ms),
        .tick (tick_half),
        .trigger (~KEY[1]),
        .timeout (timeout),
        .stop (~KEY[0]),
        .en_lfsr (en_lfsr),
        .start_delay (start_delay),
        .ledr (LEDR),
        .count_en (count_en),
        .show_time (show_time)
    );
    
    lfsr14 LFSR14 (
        .clk (tick_ms),
        .en (en_lfsr),
        .data_out (prbs)
    );

    delay DELAY (
        .N (prbs),
        .clk (tick_ms),
        .trigger (start_delay),
        .timeout (timeout)
    );

    counter #(.WIDTH(16)) COUNTER (
        .clk (tick_ms),
        .rst (start_delay),
        .en (count_en),
        .count (count)
    );

    bin2bcd #(.BITS(16), .DIGITS(5)) BIN2BCD (
        .bin (show_time ? count : 16'd0),
        .bcd (bcd)
    );

    hexto7seg SEG0 (.in(bcd[3:0]),   .out(HEX0));
    hexto7seg SEG1 (.in(bcd[7:4]),   .out(HEX1));
    hexto7seg SEG2 (.in(bcd[11:8]),  .out(HEX2));
    hexto7seg SEG3 (.in(bcd[15:12]), .out(HEX3));
    hexto7seg SEG4 (.in(bcd[19:16]), .out(HEX4));
endmodule