`timescale 1ns/1ps
`include "POSIT_CONSTANT.vh"

module posit_top #(
    parameter int N  = 8,
    parameter int ES = 2,
    parameter int MANT_WIDTH = 4
)(
    input  logic [N-1:0] posit_valA_i,
    input  logic [N-1:0] posit_valB_i,

    output logic signed [31:0] p_val_o,

    output logic signed [5:0] scale_valA,
    output logic [N-5:0]      mantissaA,
    output logic signed [5:0] scale_valB,
    output logic [N-5:0]      mantissaB
);

    // ---------- Internal signals -----------------
    logic zero_flagA_w, nar_flagA_w;
    logic zero_flagB_w, nar_flagB_w;

    logic sign_bitA, sign_bitB;

    logic sign_bit_mul;
    logic signed [8:0] scale_val_mul;
    logic [N-5:0]      mantissa_mul;

    // ---------- Exception Detector + Decoder -----
    exception_detector #(
        .N(N),
        .ES(ES)
    ) exception_detector_iA (
        .posit_val_i (posit_valA_i),
        .sign_bit_o  (sign_bitA),
        .scale_val_o (scale_valA),
        .mantissa_o  (mantissaA),
        .zero_flag_o (zero_flagA_w),
        .nar_flag_o  (nar_flagA_w)
    );

    exception_detector #(
        .N(N),
        .ES(ES)
    ) exception_detector_iB (
        .posit_val_i (posit_valB_i),
        .sign_bit_o  (sign_bitB),
        .scale_val_o (scale_valB),
        .mantissa_o  (mantissaB),
        .zero_flag_o (zero_flagB_w),
        .nar_flag_o  (nar_flagB_w)
    );

    // ---------------- Multiplier -----------------
    posit_multiplier #(
        .N(N),
        .ES(ES),
        .MANT_WIDTH(MANT_WIDTH)
    ) posit_multiplier_i (
        .sign_bit_a_i (sign_bitA),
        .sign_bit_b_i (sign_bitB),
        .scale_val_a_i(scale_valA),
        .scale_val_b_i(scale_valB),
        .mantissa_a_i (mantissaA),
        .mantissa_b_i (mantissaB),
        .sign_bit_o   (sign_bit_mul),
        .scale_val_o  (scale_val_mul),
        .mantissa_o   (mantissa_mul)
    );

    // ---------------- Scaler ---------------------
    posit_scaler #(
        .N(N),
        .ES(ES)
    ) posit_scaler_i (
        .sign_bit_i  (sign_bit_mul),
        .scale_val_i (scale_val_mul),
        .mantissa_i  (mantissa_mul),
        .zero_flag_i (zero_flagA_w || zero_flagB_w),
        .nar_flag_i  (nar_flagA_w  || nar_flagB_w),
        .p_val_o     (p_val_o)
    );

endmodule