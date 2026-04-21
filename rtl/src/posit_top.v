`timescale 1ns/1ps
`include "POSIT_CONSTANT.vh"

module posit_top #(
    parameter N  = 8,
    parameter ES = 2
)(
    input  [N-1:0] posit_val_i,
    output signed [31:0] p_val_o
);

wire zero_flag_w;
wire nar_flag_w;

wire sign_bit;
wire signed [5:0] scale_val;
wire [N-5:0] mantissa;

// ----- Exception Detector and Decoder------
exception_detector#(
    .N(N),
    .ES(ES)
) expection_detector_inst(
    .posit_val(posit_val_i),
    .sign_bit(sign_bit),
    .scale_val(scale_val),
    .mantissa(mantissa),
    .zero_flag(zero_flag_w),
    .nar_flag(nar_flag_w)
);

// ---------------- Scaler ----------------
posit_scaler #(
    .N(N),
    .ES(ES)
) u_scaler (
    .sign_bit_i  (sign_bit),
    .scale_val_i (scale_val),
    .mantissa_i  (mantissa),
    .zero_flag_i(zero_flag_w),
    .nar_flag_i(nar_flag_w),
    .p_val_o     (p_val_o)
);

endmodule