`timescale 1ns/1ps
`include "POSIT_CONSTANT.vh"

module posit_scaler #(
    parameter int N  = 8,
    parameter int ES = 2
)(
    input  logic                sign_bit_i,
    input  logic signed [8:0]   scale_val_i,
    input  logic [N-5:0]        mantissa_i,
    input  logic                zero_flag_i,
    input  logic                nar_flag_i,

    output logic signed [31:0]  p_val_o
);

    localparam int FRAC_W = N - 5;

    logic signed [8:0]   effective_scale;
    logic signed [31:0]  temp;

    always_comb begin
        // Adjust scale for fixed-point alignment
        effective_scale = scale_val_i - FRAC_W;

        // Shift mantissa (cast to signed for correct shifting)
        if (effective_scale >= 0)
            temp = $signed(mantissa_i) <<< effective_scale;
        else
            temp = $signed(mantissa_i) >>> (-effective_scale);

        // Handle special cases
        if (nar_flag_i)
            p_val_o = 32'sh8000_0000; // NaR representation
        else if (zero_flag_i)
            p_val_o = '0;
        else if (sign_bit_i)
            p_val_o = -temp;
        else
            p_val_o = temp;
    end

endmodule