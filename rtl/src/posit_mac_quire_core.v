`timescale 1ns/1ps
`include "POSIT_CONSTANT.vh"

module posit_mac_quire_core #(
    parameter           N          = 8,
    parameter           ES         = 2,
    parameter           MANT_WIDTH = 4,
    parameter           FRAC_WIDTH = 8,
    parameter           Q_DIM      = 16*N
)(
    input                                clk,
    input                                rst_n,
    input  [N-1:0]                       posit_valA_i,
    input  [N-1:0]                       posit_valB_i,
    // output [N-1:0]                    posit_val_o
    // output signed [511:0]             quire_acc_o
    output          signed [31:0]        kA_e_o, 
    output          [31:0]               expA_e_o, 
    output          [31:0]               regime_e_o,
    output          [63:0]               frac64A_o
);
//temp
wire [127:0]                quire_acc_o;
wire                        carry_acc_o;

wire                        zero_flag_w;
wire                        nar_flag_w;
wire                        zero_flagA_w;
wire                        nar_flagA_w;
wire                        zero_flagB_w;
wire                        nar_flagB_w;
wire                        sign_bitA;
wire                        sign_bitB;

wire                        sign_bit_w;
wire [3:0]                  expA_w;
wire signed [7:0]           kA_w;
wire [FRAC_WIDTH-1:0]       product_w;

wire [N-5:0]                mantissaA;
wire [N-5:0]                mantissaB;

wire signed [5:0]           regime_a_w;
wire        [1:0]           exponent_a_w;

wire signed [5:0]           regime_b_w;
wire        [1:0]           exponent_b_w;

wire                        quire_nar_w;

// ----- Exception Detector and Decoder------
exception_detector#(
    .N(N),
    .ES(ES)
) expection_detector_iA(
    .posit_val_i(posit_valA_i),
    .sign_bit_o(sign_bitA),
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
    .regime_a_i(regime_a_w),
    .exponent_a_i(exponent_a_w),
    .regime_b_i(regime_b_w),
    .exponent_b_i(exponent_b_w),
    .mantissa_a_i(mantissaA),
    .mantissa_b_i(mantissaB),
    .sign_bit_o(sign_bit_w),
    .expA_o(expA_w),
    .kA_o(kA_w),
    .product_o(product_w),
    .zero_flag_o(zero_flag_w),
    .nar_flag_o(nar_flag_w)
);

//-------------Quire Accumulator-----------
posit_quire_accumulator #(
    .N(N),
    .ES(ES),
    .MANT_W(MANT_WIDTH),
    .FRAC_WIDTH(FRAC_WIDTH),
    .Q_DIM(Q_DIM)
)posit_quire_accumulator_i(
    .clk(clk),
    .rst_n(rst_n),
    .sign_bit_i(sign_bit_w),
    .product_i(product_w),
    .expA_i(expA_w),
    .kA_i(kA_w),
    .nar_flag_i(nar_flag_w || quire_nar_w),
    .zero_flag_i(zero_flag_w),
    .quire_nar_o(quire_nar_w),
    // .quire_zero_o(quire_zero_w),
    .q_i(quire_acc_o),
    // .q_i(0),
    .quire_acc_o(quire_acc_o),
    .carry_acc_o(carry_acc_o)
);

//-----------------Encoder-----------------
quire_encoder #(
    .N(N),
    .ES(ES)//,
    //.Q_DIM(Q_DIM)
) quire_encoder_i (
    .quire_acc_i(quire_acc_o),
    .quire_nar_i(quire_nar_w),
    .kA_e_o(kA_e_o),
    .expA_e_o(expA_e_o),
    .regime_e_o(regime_e_o),
    .frac64A_o(frac64A_o)
);

endmodule
// Updated verification setup for optimised quire acc2