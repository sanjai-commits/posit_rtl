`timescale 1ns/1ps
`include "POSIT_CONSTANT.vh"

module posit_top #(
    parameter           N  = 8,
    parameter           ES = 2,
    parameter           MANT_WIDTH = 4
)(
    input               clk,
    input               rst_n;
    input  [N-1:0]      posit_valA_i,
    input  [N-1:0]      posit_valB_i,
    output [(16*N)-1:0] quire_acc_o
    // output signed [31:0] p_val_o,
);


wire              zero_flagA_w;
wire              nar_flagA_w;
wire              zero_flagB_w;
wire              nar_flagB_w;
wire              sign_bitA;
wire              sign_bitB;

wire              sign_bit_w;
wire [3:0]        expA_w;
wire signed [7:0] kA_w;
wire [63:0]       product_w;

wire signed [5:0] scale_valA;
wire [N-5:0]      mantissaA;
wire signed [5:0] scale_valB;
wire [N-5:0]      mantissaB;

wire signed [5:0] regime_a_w;
wire        [1:0] exponent_a_w;

wire signed [5:0] regime_b_w;
wire        [1:0] exponent_b_w;

// wire sign_bit_mul;
// wire signed [8:0] scale_val_mul;
// wire [N-5:0] mantissa_mul;

// ----- Exception Detector and Decoder------
exception_detector#(
    .N(N),
    .ES(ES)
) expection_detector_iA(
    .posit_val_i(posit_valA_i),
    .sign_bit_o(sign_bitA),
    .scale_val_o(scale_valA),
    .regime_o(regime_a_w),
    .exponent_o(exponent_a_w),
    .mantissa_o(mantissaA),
    .zero_flag_o(zero_flagA_w),
    .nar_flag_o(nar_flagA_w)
);

exception_detector#(
    .N(N),
    .ES(ES)
) expection_detector_iB(
    .posit_val_i(posit_valB_i),
    .sign_bit_o(sign_bitB),
    .scale_val_o(scale_valB),
    .regime_o(regime_b_w),
    .exponent_o(exponent_b_w),
    .mantissa_o(mantissaB),
    .zero_flag_o(zero_flagB_w),
    .nar_flag_o(nar_flagB_w)
);

// ---------------- Multiplier ----------------
exception_detector_mul #(
    .N(N),
    .ES(ES),
    .MANT_WIDTH(MANT_WIDTH)
)exception_detector_mul_i(
    .posit_val_a_i(posit_valA_i),
    .posit_val_b_i(posit_valB_i),
    .sign_bit_a_i(sign_bitA),
    .sign_bit_b_i(sign_bitB),
    .scale_val_a_i(scale_valA),
    .scale_val_b_i(scale_valB),
    .regime_a_i(regime_a_w),
    .exponent_a_i(exponent_a_w),
    .regime_b_i(regime_b_w),
    .exponent_b_i(exponent_b_w),
    .mantissa_a_i(mantissaA),
    .mantissa_b_i(mantissaB),
    .sign_bit_o(sign_bit_w),
    .expA_o(expA_w),
    .kA_o(kA_w),
    .product_o(product_w)
    // .sign_bit_o(sign_bit_mul),
    // .scale_val_o(scale_val_mul),
    // .mantissa_o(mantissa_mul)
);

//-------------Quire Accumulator-----------
posit_quire_accumulator #(
    .N(N),
    .ES(ES),
    .MANT_W(MANT_W)
)posit_quire_accumulator_i(
    .clk(clk),
    .rst_n(rst_n),
    .sign_bit_i(sign_bit_w),
    .product_i(product_w),
    .expA_i(expA_w),
    .kA_i(kA_w),
    .quire_acc_o(quire_acc_o)
);

// ---------------- Scaler ----------------
// posit_scaler #(
//     .N(N),
//     .ES(ES)
// ) posit_scaler_i (
//     .sign_bit_i  (sign_bit_mul),
//     .scale_val_i (scale_val_mul),
//     .mantissa_i  (mantissa_mul),
//     .zero_flag_i (zero_flagA_w || zero_flagB_w),
//     .nar_flag_i  (nar_flagA_w || nar_flagB_w),
//     .p_val_o     (p_val_o)
// );

endmodule
