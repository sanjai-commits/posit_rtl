`timescale 1ns/1ps
`include "POSIT_CONSTANT.vh"

module posit_scaler#(
    parameter N  = 8,
    parameter ES = 2
)(
    input                sign_bit_i,
    input  signed [5:0]  scale_val_i,
    input        [N-5:0] mantissa_i,
    input                zero_flag_i,
    input                nar_flag_i,
    output reg signed [31:0] p_val_o
);

localparam FRAC_W = N-5;

reg signed [6:0] effective_scale;
reg signed [31:0] temp;

always @(*) begin

    effective_scale = scale_val_i - FRAC_W;//$signed()

    if(effective_scale >= 0)
        temp = mantissa_i <<< effective_scale;
    else
        temp = mantissa_i >>> (-effective_scale);
    
    if(nar_flag_i)
        p_val_o = -2147483648;

    else if(zero_flag_i)
        p_val_o = 32'b0;

    else
    if(sign_bit_i)
        p_val_o = -temp;
    else
        p_val_o = temp;

end

endmodule
