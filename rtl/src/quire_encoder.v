module quire_encoder#(
    parameter N          = 8,
    parameter N_CRT      = 32,
    parameter ES         = 2,
    parameter FRAC_WIDTH = 64,
    parameter Q_DIM      = 16*N_CRT
)(
    input  signed [(16*N_CRT)-1:0]     quire_acc_i,
    input                              quire_nar_i,
    input                              quire_zero_i,
    output reg [N-1:0]                 posit_val_o,
    //output      [N-1-5:0]                 fracA,
    output signed [9:0]                 kA_e_o,
    output        [9:0]                 expA_e_o,
    output        [31:0]                regime_e_o//,
    // output        [31:0]                fracA32_o
);

localparam QUIRE_BIAS  = (8*N_CRT) - 16; //why 16?

//--------------wire/Reg declartion-------------------------
wire                           sign_bit_w;
reg [9:0]                      zero_count_w;
wire [3:0]                     regime_bits_w;
wire [ES-1:0]                  exponent_bits_w;
wire [FRAC_WIDTH-1:0]          frac64A_w;//[N-6:0]   
reg [FRAC_WIDTH-1:0]           frac64_w;//[N-6:0]   

wire signed [Q_DIM-1:0]        quire_acc_w;
wire [Q_DIM-1:0]               mask;

reg                            non_zero_flag;
wire                           sticky_bit_flag;

reg                            bitNPlusOne;
reg                            bitsMore;

//----------------Posit variables---------------------------
wire signed [9:0]             shifted_amt;
wire signed [9:0]             kA;        //size should be adjusted latter
// wire [9:0]                    expA;
reg [9:0]                     regA;
reg                           regSA;

reg [7:0]                     regime;     //both sign and regime binded 6 or 7 bits
reg [N-1-5:0]                 fracA;//3 bits
// reg [31:0]                    fracA32;//temp 32 bits for verification
reg [5:0]                     frac_shift;

//------handling nar and zero case explicitly---------------

//posit_val_o = nar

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

assign sticky_bit_flag = |(quire_acc_w & mask);

//--------------------Regime bit(kA)-----------------------------------
assign shifted_amt = ((16*N_CRT)-1) - zero_count_w;

//for shift_amt positive value 
assign kA          =  (shifted_amt >=0) ? (shifted_amt - QUIRE_BIAS) >> 2 
                                        : ((-shifted_amt) - QUIRE_BIAS) >> 2;

//--------------------Exponent bit-------------------------------------
assign expA_e_o    = (shifted_amt >=0) ? (shifted_amt - QUIRE_BIAS) - (kA << 2)
                                    : ((-shifted_amt) - QUIRE_BIAS) - (kA << 2);

assign kA_e_o   = kA;
//--------------------Regime construction-----------------------------------
always@(*)begin
    if(kA < 0)begin  //-ve number 
        regA   = -kA;
        regSA  = 0;//say runs of zeros
        regime = 8'b0100_0000 >> regA;
    end
    else begin  //+ve number 
        regA = kA+1;
        regSA = 1;//say runs of ones
        regime = 8'b0111_1111 - (8'b0111_1111 >> regA);
    end
end//verified

// always@(*)begin
//     if(regA > N-2)begin //maxpos and minpos 7,8...
//         posit_val_o = regSA ? 8'b01111111 : 8'b00000001;
//     end
//     else begin //0,1,2,3,4,5,6

//         //removing hidden bit
//         frac64_w = frac64A_w & {1'b0, {(FRAC_WIDTH-1){1'b1}}};

//         frac_shift = regA + 10'd59;//35 
//         //2 es bit, 1 sign bit and 1 r terminating bit , 64-4-1
//         //should be changed to same dimension of the regA

//         fracA = frac64_w >> frac_shift;

//         if(regA < 8)begin //0,1,2,3,4,5,6
//             if(regA <= 4) begin // regA <= (N-4)
//                 // C: bitNPlusOne = (frac64A >> (shift + 31 - x)) & 0x1;
//                 // For N=8: regA + 35 + 31 - 8 = regA + 58
//                 bitNPlusOne = (frac64_w >> (regA + 10'd58)) & 1'b1;
                
//                 // C: if ((frac64A << (33 - shift + x)) != 0) bitsMore = 1;
//                 // For N=8: 33 - (regA + 35) + 8 = 41 - 35 - regA = 6 - regA
//                 // Left shifting by (6 - regA) drops the top bits, allowing us to check if any lower bits are 1.
//                 bitsMore = (frac64_w << (6'd6 - regA)) != 64'd0;
//             end
//             else begin
//                 if(regA == 6) begin // regA == (N-2)
//                     // C: bitNPlusOne = expA & 0x2; (MSB of es=2)
//                     bitNPlusOne = expA[1];
//                     // C: bitsMore = (expA & 0x1); (LSB of es=2)
//                     bitsMore = expA[0];
//                     expA = 0;
//                 end
//                 else if(regA == 5) begin // regA == (N-3)
//                     // C: bitNPlusOne = expA & 0x1; (LSB of es=2)
//                     bitNPlusOne = expA[0];
//                     // C: expA &= 0x2; (Clears the LSB)
//                     expA[0] = 1'b0; 
//                 end
                
//                 // C: if (frac64A > 0)
//                 if(frac64_w > 0) begin
//                     fracA = 0;
//                     bitsMore = 1'b1;
//                 end
//             end
//         end
//         else begin //8,9,10
            
//         end
//     end
// end

// assign regime_e_o = quire_nar_i ? {8'h78, 24'd0} : {regime, 24'd0};
regime = regSA ? ~(8'b0111_1111 >> regA) : (8'h40 >> regA);
//--------------------Posit representation-----------------------------


endmodule 