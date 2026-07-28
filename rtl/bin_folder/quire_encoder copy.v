module quire_encoder_old#(
    parameter N          = 8,
    parameter N_CRT      = 32,
    parameter ES         = 2,
    parameter FRAC_WIDTH = 64,
    parameter Q_DIM      = 16*N_CRT
)(
    input  signed [(16*N_CRT)-1:0]     quire_acc_i,
    output reg [N-1:0]                 posit_val_o
);

localparam QUIRE_BIAS  = (8*N_CRT) - 16; //why 16?

//--------------wire/Reg declartion-------------------------
wire                           sign_bit_w;
reg [8:0]                      zero_count_w;
wire [3:0]                     regime_bits_w;
wire [ES-1:0]                  exponent_bits_w;
wire [FRAC_WIDTH-1:0]          frac64A_w;//[N-6:0]   
reg [FRAC_WIDTH-1:0]           frac64_w;//[N-6:0]   

wire signed [Q_DIM-1:0]        quire_acc_w;
wire [Q_DIM-1:0]               mask;

reg                            non_zero_flag;
wire                           sticky_bit_flag;

//----------------Posit variables---------------------------
wire signed [8:0]             shifted_amt;
wire signed [9:0]             kA;        //size should be adjusted latter
wire [9:0]                    expA;
reg [9:0]                     regA;
reg                           regSA;

reg [7:0]                     regime;     //both sign and regime binded 6 or 7 bits
reg [N-1-5:0]                 fracA;
reg [5:0]                     frac_shift;

//---------------------sign bit-----------------------------
assign sign_bit_w = quire_acc_i[Q_DIM-1];

assign quire_acc_w = sign_bit_w ? (-quire_acc_i) : quire_acc_i;

//--------------------frac bits----------------------------
integer i;
always @(*) begin
    zero_count_w = 0;
    non_zero_flag = 0;
    for (i = 511; i >= 0; i=i-1)begin
        if((!quire_acc_w[i]) && (!non_zero_flag))begin
            zero_count_w = zero_count_w + 1;
        end
        else begin
            non_zero_flag = 1;
        end
    end
end

assign frac64A_w = quire_acc_w >>> (Q_DIM - FRAC_WIDTH - zero_count_w);// >>> or >>

//--------------------sticky bits detection----------------------------
//the mask shoulde be 1,FFFFFFFF which 11 bits shifted and remaining bits
assign mask = ({Q_DIM{1'b1}} >> (FRAC_WIDTH + zero_count_w));

assign sticky_bit_flag = |(quire_acc_w & mask);//verified

//--------------------Regime bit(kA)-----------------------------------
assign shifted_amt = ((16*N_CRT)-1) - zero_count_w;

//for shift_amt positive value //check for negative shift //wrong
assign kA          =  (shifted_amt - QUIRE_BIAS) >> 2; 

//--------------------Exponent bit-------------------------------------
assign expA = (shifted_amt - QUIRE_BIAS) - (kA << 2);

//--------------------Regime construction-----------------------------------
always@(*)begin
    if(kA<0)begin
        regA   = -kA;
        regSA  = 0;
        regime = 7'b100_0000 >> regA;
    end
    else begin
        regA = kA+1;
        regSA = 1;
        regime = 8'b0111_1111 - (8'b0111_1111 >> regA);
    end
end

//--------------------Posit representation-----------------------------
always @(*) begin
    if(regA > (N-2))begin
        posit_val_o = regSA ? 8'h7F : 8'h01; //handle with verification
    end
    else begin
        //extraction of fraction bits
        frac64_w = {1'b0,frac64A_w[62:0]};//to be verified

        frac_shift = regA + 10'd59;//2 es bit, 1 sign bit and 1 r terminating bit , 64-4-1
                        //should be changed to same dimension of the regA

        fracA = frac64_w >> frac_shift;

        
    end
end


always @(*) begin
    posit_val_o = 8'd0;
end

endmodule 