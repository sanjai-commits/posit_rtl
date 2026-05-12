`include "POSIT_CONSTANT.vh"

module posit_multiplier #(
    parameter       N  = 8,
    parameter       ES = 2,
    parameter       MANT_WIDTH = 4
)(
    input sign_bit_a_i,
    input sign_bit_b_i,
    input signed [5:0] scale_val_a_i,
    input signed [5:0] regime_a_i,
    input        [1:0] exponent_a_i,
    input signed [5:0] scale_val_b_i,
    input signed [5:0] regime_b_i,
    input        [1:0] exponent_b_i,
    input        [3:0] mantissa_a_i,
    input        [3:0] mantissa_b_i,

    output             sign_bit_o,
    output reg signed[8:0] scale_val_o,
    output reg [MANT_WIDTH-1:0] mantissa_o
);

// ---------- Wire/Reg declarations -----------------
reg              [2*MANT_WIDTH-1:0] frac64Z;
reg              [3:0] expA;
reg     signed   [7:0] kA;

wire signed [8:0] scale_sum;

// ---------- Sign ----------------------------------
assign sign_bit_o = sign_bit_a_i ^ sign_bit_b_i;

// ---------- Scale ---------------------------------
always @(*) begin
    // initial value
    expA    = exponent_a_i + exponent_b_i;
    kA      = regime_a_i + regime_b_i;
    frac64Z = mantissa_a_i * mantissa_b_i;
end

assign scale_sum = (kA <<< ES) + expA;

// ---------- Truncation ---------------------------------
always @(*) begin
    if (frac64Z[2*MANT_WIDTH-1]) begin
        mantissa_o = frac64Z[2*MANT_WIDTH-1:MANT_WIDTH];//7:4
        scale_val_o = scale_sum + 1;
    end 
    else begin
        mantissa_o = frac64Z[2*MANT_WIDTH-2:MANT_WIDTH-1];//6:3
        scale_val_o = scale_sum;
    end  
end

endmodule