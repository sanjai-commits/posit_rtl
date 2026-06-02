`include "POSIT_CONSTANT.vh"

module posit_multiplier #(
    parameter       N  = 8,
    parameter       ES = 2,
    parameter       MANT_WIDTH = 4,
    parameter       FRAC_WIDTH = 8
)(
    input               sign_bit_a_i,
    input               sign_bit_b_i,
    input signed  [5:0] scale_val_a_i,
    input signed  [5:0] regime_a_i,
    input         [1:0] exponent_a_i,
    input signed  [5:0] scale_val_b_i,
    input signed  [5:0] regime_b_i,
    input         [1:0] exponent_b_i,
    input         [MANT_WIDTH-1:0] mantissa_a_i,
    input         [MANT_WIDTH-1:0] mantissa_b_i,

    output                  sign_bit_o,
    output        [3:0] expA_o,
    output signed [7:0] kA_o,
    output        [FRAC_WIDTH-1:0] product_o
    // output        [2*MANT_WIDTH-1:0] frac64Z
    // output signed[8:0] scale_val_o,
    // output  [MANT_WIDTH-1:0] mantissa_o
);

// ---------- Wire/Reg declarations -----------------
reg              [2*MANT_WIDTH-1:0] frac64Z;
reg              [3:0] expA;
reg     signed   [7:0] kA;
reg              [2*MANT_WIDTH-1:0] frac_product;

wire signed [8:0] scale_sum;

// ---------- Encoder wire/reg declaration ----------
reg signed   [8:0] regA;
reg                regSA;
reg signed   [5:0] regime;

// ---------- Sign ----------------------------------
assign sign_bit_o = sign_bit_a_i ^ sign_bit_b_i;

// ---------- Scale ---------------------------------
always @(*) begin
    // initial value
    expA    = exponent_a_i + exponent_b_i;
    kA      = regime_a_i + regime_b_i;
    frac_product = mantissa_a_i * mantissa_b_i;

    //should check the things after here
    if (expA > 3) begin 
        kA   = kA + 1;
        expA = expA & 2'b11;
    end
    else begin
        kA = kA;
        expA = expA;
    end

    if(frac_product[2*MANT_WIDTH-1]) begin //rcarry
        expA = expA + 1;

        if(expA > 3)  begin
            kA   = kA + 1;
            expA = expA & 2'b11;
        end
        else begin
            kA = kA;
            expA = expA;
        end
        frac64Z = frac_product;
    end
    else begin
        //SoftPosit is left aligned
        frac64Z = frac_product << 1;
    end
end

assign product_o = {frac64Z , {(FRAC_WIDTH-(2*MANT_WIDTH)){1'b0}}};
assign expA_o = expA;
assign kA_o = kA;

// assign mantissa_o = frac64Z[2*MANT_WIDTH-2:MANT_WIDTH-1];
// assign scale_val_o = (kA <<< ES) + expA;
//output these terms and code for quire 

endmodule