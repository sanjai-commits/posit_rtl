`timescale 1ns/1ps
`include "POSIT_CONSTANT.vh"

module exception_detector #(
    parameter int N  = 8,
    parameter int ES = 2
)(
    input  logic [N-1:0] posit_val_i,

    output logic         sign_bit_o,
    output logic signed [5:0] scale_val_o,
    output logic [N-5:0] mantissa_o,

    output logic zero_flag_o,
    output logic nar_flag_o
);

    // ---------- Internal signals -----------------
    logic signed [5:0] dec_scale;
    logic [N-5:0]      dec_mantissa;
    logic              dec_sign_bit;

    // ---------- Decoder instance -----------------
    posit_decoder #(
        .N(N),
        .ES(ES)
    ) decoder_inst (
        .posit_val_i (posit_val_i),
        .sign_bit_o  (dec_sign_bit),
        .scale_val_o (dec_scale),
        .mantissa_o  (dec_mantissa)
    );

    // ---------- Flags ----------------------------
    assign zero_flag_o = (posit_val_i == '0);

    assign nar_flag_o  = (posit_val_i == 
                          {1'b1, {(N-1){1'b0}}});

    // ---------- Exception handling mux -----------
    always_comb begin
        if (zero_flag_o) begin
            sign_bit_o  = dec_sign_bit;//change to '0
            scale_val_o = '0;
            mantissa_o  = '0;
        end
        else if (nar_flag_o) begin
            // propagate NaR
            sign_bit_o  = 1'b1;
            scale_val_o = '0;
            mantissa_o  = '0;
        end
        else begin
            sign_bit_o  = dec_sign_bit;
            scale_val_o = dec_scale;
            mantissa_o  = dec_mantissa;
        end
    end

endmodule