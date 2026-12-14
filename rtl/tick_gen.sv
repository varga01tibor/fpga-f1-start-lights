//------------------------------------------------------------------------------
// tick_gen.sv - periodic one-cycle enable pulse
//
// 'tick' is high for exactly one clk cycle every PERIOD cycles. In this design
// tick_ms (1 kHz) is also the clock for the rest of the logic (see form1_top.sv).
//   e.g. PERIOD = 2500 at 50 MHz -> one tick every 50 us
//------------------------------------------------------------------------------
module tick_gen #(
    parameter int PERIOD = 2500                // clock cycles per tick (>= 2)
)(
    input  logic clk,
    input  logic rst,                          // synchronous: restarts the period
    output logic tick
);
    localparam int           W    = $clog2(PERIOD);
    localparam logic [W-1:0] LAST = PERIOD - 1;

    logic [W-1:0] count;

    always_ff @(posedge clk)
        if (rst) begin
            count <= '0;
            tick  <= 1'b0;
        end else if (count == LAST) begin
            count <= '0;
            tick  <= 1'b1;
        end else begin
            count <= count + 1'b1;
            tick  <= 1'b0;
        end

endmodule
