`include "POSIT_CONSTANT.vh"

module posit_multiplier #(
    parameter int N  = 8,
    parameter int ES = 2,
    parameter int MANT_WIDTH = 4
)(
    input  logic                 sign_bit_a_i,
    input  logic                 sign_bit_b_i,
    input  logic signed [5:0]    scale_val_a_i,
    input  logic signed [5:0]    scale_val_b_i,
    input  logic [MANT_WIDTH-1:0] mantissa_a_i,
    input  logic [MANT_WIDTH-1:0] mantissa_b_i,

    output logic                 sign_bit_o,
    output logic signed [8:0]    scale_val_o,
    output logic [MANT_WIDTH-1:0] mantissa_o
);

    // ---------- Internal signals -----------------
    logic [2*MANT_WIDTH-1:0] mantissa_product;
    logic signed [8:0]       scale_sum;

    // ---------- Sign -----------------------------
    assign sign_bit_o = sign_bit_a_i ^ sign_bit_b_i;

    // ---------- Scale ----------------------------
    assign scale_sum = scale_val_a_i + scale_val_b_i;

    // ---------- Mantissa Multiply ---------------
    assign mantissa_product = mantissa_a_i * mantissa_b_i;

    // ---------- Normalize -----------------------
    always_comb begin
        if (mantissa_product[2*MANT_WIDTH-1]) begin
            mantissa_o  = mantissa_product[2*MANT_WIDTH-1 : MANT_WIDTH];
            scale_val_o = scale_sum + 1;
        end 
        else begin
            mantissa_o  = mantissa_product[2*MANT_WIDTH-2 : MANT_WIDTH-1];
            scale_val_o = scale_sum;
        end
    end

endmodule