`timescale 1ns/1ps
`include "POSIT_CONSTANT.vh"
module exception_detector#(
    parameter       N  = 8,
    parameter       ES = 2
)(
    input          [N-1:0]posit_val,
    output                sign_bit,
    output signed   [5:0] scale_val,
    // output          [2:0] frac_val,
    output reg     [N-5:0]mantissa,
    output                zero_flag,
    output                nar_flag
);

// ---------- Wire/Reg declarations -----------------
wire signed [5:0] dec_scale;
wire [2:0] dec_frac;
wire [N-5:0] dec_mantissa;
wire dec_sign_bit,

// ---------- instantiating posit_decode ------------
posit_decoder #(
    .N(N),
    .ES(ES)
) decoder_inst (
    .posit_val(posit_val),
    .sign_bit(dec_sign_bit),
    .scale_val(dec_scale),
    // .frac_val(dec_frac),
    .mantissa(dec_mantissa)
);

// ---------- flags assignment --------------------
assign zero_flag = (posit_val == 0);
assign nar_flag  = (posit_val == {1'b1,{(N-1){1'b0}}});

// ---------- mux to handle exception ----------------
always @(*) begin
    if(zero_flag || nar_flag)begin
        sign_bit = dec_sign_bit;
        scale_val = 0;
        frac_val =  0;
        mantissa =  {1'b1,0};
    end
    else begin
        sign_bit = dec_sign_bit;
        scale_val = dec_scale;
        frac_val =  dec_frac;
        mantissa =  dec_mantissa;
    end
end

endmodule