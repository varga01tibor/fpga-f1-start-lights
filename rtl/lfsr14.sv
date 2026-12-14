module lfsr14 (
    input  logic        clk,
    input  logic        en,
    output logic [14:1] data_out
);
    logic [14:1] sreg;

    initial sreg = 14'd1;

    always_ff @(posedge clk)
        if (en)
            sreg <= {sreg[13:1], sreg[1] ^ sreg[6] ^ sreg[10] ^ sreg[14]};

    always_comb begin
        if      (sreg < 14'd250)   data_out = 14'd250;
        else if (sreg > 14'd16000) data_out = 14'd16000;
        else                       data_out = sreg;
    end

endmodule