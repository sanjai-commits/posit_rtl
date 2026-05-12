`timescale 1ns/1ps
`include "POSIT_CONSTANT.vh"

module posit_full_scaler#(
    parameter N  = 8,
    parameter ES = 2,
    parameter MANT_W = 8
)(
    input                     sign_bit_i,
    input  signed [8:0]       scale_val_i,
    input        [MANT_W-1:0] mantissa_i,
    input                     zero_flag_i,
    input                     nar_flag_i,
    output reg signed [31:0]  p_val_o
);

localparam FRAC_W = MANT_W-2;
// Example:
// original mantissa = 1.xxx  -> 4 bits
// product mantissa  = xx.xxxxxx -> 8 bits
// fractional bits approximately double

reg signed [8:0] effective_scale;
reg signed [31:0] temp;

always @(*) begin

    // Binary-point compensation
    effective_scale = scale_val_i - FRAC_W;

    // Scaling
    if(effective_scale >= 0)
        temp = $signed({1'b0,mantissa_i}) <<< effective_scale;
    else
        temp = $signed({1'b0,mantissa_i}) >>> (-effective_scale);

    // Special cases
    if(nar_flag_i)
        p_val_o = 32'h80000000;

    else if(zero_flag_i)
        p_val_o = 32'b0;

    // Sign handling
    else if(sign_bit_i)
        p_val_o = -temp;

    else
        p_val_o = temp;

end

endmodule