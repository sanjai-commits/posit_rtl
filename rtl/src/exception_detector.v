`timescale 1ns/1ps
`include "POSIT_CONSTANT.vh"

module exception_detector#(
    parameter       N  = 8,
    parameter       ES = 2
)(
    input          [N-1:0]posit_val,
    output reg            sign_bit,
    output reg signed [5:0] scale_val,
    output reg     [N-5:0]mantissa,
    output                zero_flag,
    output                nar_flag
);

// ---------- Wire/Reg declarations -----------------
wire signed [5:0] dec_scale;
wire [N-5:0] dec_mantissa;
wire dec_sign_bit;

// ---------- instantiating posit_decoder------------
posit_decoder #(
    .N(N),
    .ES(ES)
) decoder_inst (
    .posit_val_i(posit_val),
    .sign_bit_o(dec_sign_bit),
    .scale_val_o(dec_scale),
    .mantissa_o(dec_mantissa)
);

// ---------- flags assignment --------------------
assign zero_flag = (posit_val == 0);
assign nar_flag = (posit_val == {1'b1, {(N-1){1'b0}}});

// ---------- mux to handle exception ----------------
always @(*) begin
    if(zero_flag )begin
        sign_bit = dec_sign_bit;
        scale_val = 0;
        mantissa =  0;
    end
    else if(nar_flag)begin
         // propagate NaR
        sign_bit  = 1'b1;
        scale_val = 0;
        mantissa  = 0;
    end
    else begin
        sign_bit = dec_sign_bit;
        scale_val = dec_scale;
        mantissa =  dec_mantissa;
    end
end

endmodule