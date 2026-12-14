//------------------------------------------------------------------------------
// counter.sv - up-counter with enable and asynchronous reset
//
// Adds one on every clk edge where 'en' is high and wraps to zero after the
// top value. 'rst' clears the count at once, without waiting for a clock edge,
// and holds it at zero while it stays high.
//------------------------------------------------------------------------------
module counter #(
    parameter int WIDTH = 4
)(
    input  logic             clk,
    input  logic             rst,              // asynchronous, active high
    input  logic             en,
    output logic [WIDTH-1:0] count
);
    always_ff @(posedge clk or posedge rst)
        if (rst)
            count <= '0;
        else if (en)
            count <= count + 1'b1;

endmodule
