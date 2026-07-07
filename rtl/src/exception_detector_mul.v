`include "POSIT_CONSTANT.vh"
module exception_detector_mul#(
    parameter       N  = 8,
    parameter       ES = 2,
    parameter       MANT_WIDTH = 4,
    parameter       FRAC_WIDTH = 8
)(
    input       [N-1:0]             posit_val_a_i,
    input       [N-1:0]             posit_val_b_i,
    input                           sign_bit_a_i,
    input                           sign_bit_b_i,
    input signed  [5:0]             regime_a_i,
    input         [1:0]             exponent_a_i,
    input signed  [5:0]             regime_b_i,
    input         [1:0]             exponent_b_i,
    input         [MANT_WIDTH-1:0]  mantissa_a_i,
    input         [MANT_WIDTH-1:0]  mantissa_b_i,

    output reg                      sign_bit_o,
    output reg        [3:0]         expA_o,
    output reg signed [7:0]         kA_o,
    output reg [FRAC_WIDTH-1:0]     product_o,
    output                          zero_flag_o,
    output                          nar_flag_o

);

//--------------------Wire/Reg declaration------------------------
wire                  sign_bit_w;
wire [3:0]            expA_w;
wire [7:0]            kA_w;
wire [FRAC_WIDTH-1:0] product_w;

//-------------------Posit Multiplier instantiation----------------
posit_multiplier #(
    .N(N),
    .ES(ES),
    .MANT_WIDTH(MANT_WIDTH),
    .FRAC_WIDTH(FRAC_WIDTH)
) posit_multiplier_i (
    .sign_bit_a_i(sign_bit_a_i),
    .sign_bit_b_i(sign_bit_b_i),
    .regime_a_i(regime_a_i),
    .exponent_a_i(exponent_a_i),
    .regime_b_i(regime_b_i),
    .exponent_b_i(exponent_b_i),
    .mantissa_a_i(mantissa_a_i),
    .mantissa_b_i(mantissa_b_i),
    .sign_bit_o(sign_bit_w),
    .expA_o(expA_w),
    .kA_o(kA_w),
    .product_o(product_w)
);

//--------------------flags assignment---------------------------------
assign zero_flag_o = (posit_val_a_i == 0) || (posit_val_b_i == 0);
assign nar_flag_o = (posit_val_a_i == {1'b1, {(N-1){1'b0}}}) 
                 || (posit_val_b_i == {1'b1, {(N-1){1'b0}}});

// ---------- mux to handle exception ----------------------------------
always @(*) begin
    if(zero_flag_o)begin
        sign_bit_o = 1'b0;
        expA_o = 0;
        kA_o = 0;
        product_o = 0;
    end
    else if(nar_flag_o)begin
         // propagate NaR
        sign_bit_o  = 1'b1;
        expA_o = 0;
        kA_o = 0;
        product_o = 0;
    end
    else begin
        sign_bit_o = sign_bit_w;
        expA_o = expA_w;
        kA_o = kA_w;
        product_o = product_w;
    end
end

endmodule
