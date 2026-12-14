module delay (
    input  logic [13:0] N,
    input  logic      clk,
    input  logic  trigger,
    output logic  timeout
);

    logic [13:0] count;
    
    initial count = 14'd0; 

    always_ff @(posedge clk)
        if (trigger)
            count <= N; 
        else if (count != 14'd0)
            count <= count - 1'b1;

    assign timeout = (count == 14'd1);
endmodule