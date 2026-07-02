module quire_encoder#(
    parameter N          = 8,
    parameter N_CRT      = 32,
    parameter ES         = 2,
    parameter FRAC_WIDTH = 64,
    parameter Q_DIM      = 16*N_CRT
)(
    input  signed [(16*N_CRT)-1:0]     quire_acc_i,
    output [N-1:0]                     posit_val_o
);

localparam QUIRE_BIAS  = (8*N_CRT) - 16 - (FRAC_WIDTH-1); 

//--------------wire/Reg declartion-------------------------
logic                           sign_bit_w;
logic [8:0]                     zero_count_w;
logic [3:0]                     regime_bits_w;
logic [ES-1:0]                  exponent_bits_w;
logic [FRAC_WIDTH-1:0]          frac64A_w;//[N-6:0]   

logic signed [Q_DIM-1:0]        quire_acc_w;
logic [Q_DIM-1:0]               mask;

logic                           non_zero_flag;
logic                           sticky_bit_flag;

//----------------Posit variables---------------------------
logic signed [9:0]              kA;//size should be adjusted latter
logic [9:0]                     expA;
logic [9:0]                     regA;
logic                           regSA;
logic [9:0]                     regime;


//---------------------sign bit-----------------------------
assign sign_bit_w = quire_acc_i[Q_DIM-1];

assign quire_acc_w = sign_bit_w ? (-quire_acc_i) : quire_acc_i;

//--------------------frac bits----------------------------
always_comb begin
    zero_count_w = 0;
    non_zero_flag = 0;
    for (int i = 511; i >= 0; i--)begin
        if((!quire_acc_w[i]) && (!non_zero_flag))begin
            zero_count_w = zero_count_w + 1;
        end
        else begin
            non_zero_flag = 1;
        end
    end
end

assign frac64A_w = quire_acc_w >>> (Q_DIM - FRAC_WIDTH - zero_count_w);

//--------------------sticky bits detection----------------------------
assign mask = (512'b1 << zero_count_w) - 1;
assign sticky_bit_flag = |(quire_acc_w & mask);;

//--------------------Regime bit(kA)-----------------------------------
assign kA = (QUIRE_BIAS - zero_count_w) >> 2; //debug and check whether 64bits are needed or not.

always_comb begin
    if(kA<0)begin
        regA = -kA;
        regSA = 0;
        regime = ;
    end
    else begin
        regA = kA+1;
        regSA = 1;
        regime = ;
    end
end

//--------------------Exponent bit-------------------------------------
assign expA =  QUIRE_BIAS - zero_count_w - (kA << 2);

//--------------------Guard bit----------------------------------------

//--------------------Posit representation-----------------------------
assign posit_val_o = 8'd0;

endmodule 