`timescale 1ns/1ps
`include "POSIT_CONSTANT.vh"

module exception_detector#(
    parameter       N  = 8,
    parameter       ES = 2
)(
    input             [N-1:0]posit_val_i,
    output reg               sign_bit_o,
    output reg signed [5:0]  scale_val_o,
    output reg signed [5:0]  regime_o,
    output reg        [1:0]  exponent_o,
    output reg        [N-5:0]mantissa_o,
    output                   zero_flag_o,
    output                   nar_flag_o
);

// ---------- Wire/Reg declarations -----------------
wire signed [5:0] dec_scale;
wire signed [5:0] dec_regime;
wire  [1:0] dec_exponent;
wire [N-5:0] dec_mantissa;
wire dec_sign_bit;

// ---------- instantiating posit_decoder------------
posit_decoder #(
    .N(N),
    .ES(ES)
) decoder_inst (
    .posit_val_i(posit_val_i),
    .sign_bit_o(dec_sign_bit),
    .scale_val_o(dec_scale),
    .regime_o(dec_regime),
    .exponent_o(dec_exponent),
    .mantissa_o(dec_mantissa)
);

// ---------- flags assignment --------------------
assign zero_flag_o = (posit_val_i == 0);
assign nar_flag_o = (posit_val_i == {1'b1, {(N-1){1'b0}}});

// ---------- mux to handle exception ----------------
always @(*) begin
    if(zero_flag_o)begin
        sign_bit_o = dec_sign_bit;//change to '0
        scale_val_o = 0;
        regime_o = 0;
        exponent_o = 0;
        mantissa_o =  0;
    end
    else if(nar_flag_o)begin
         // propagate NaR
        sign_bit_o  = 1'b1;
        scale_val_o = 0;
        regime_o = 0;
        exponent_o = 0;
        mantissa_o  = 0;
    end
    else begin
        sign_bit_o = dec_sign_bit;
        scale_val_o = dec_scale;
        regime_o = dec_regime;
        exponent_o = dec_exponent;
        mantissa_o =  dec_mantissa;
    end
end

endmodule
