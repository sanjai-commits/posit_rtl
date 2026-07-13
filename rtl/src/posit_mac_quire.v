module posit_mac_quire #(
    parameter N          = 8,
    parameter ES         = 2,
    parameter MANT_WIDTH = 4,
    parameter FRAC_WIDTH = 8,
    parameter Q_DIM      = 16*N
)(
    input              clk,
    input              rst_n,
    input  [N-1:0]     posit_valA_i,
    input  [N-1:0]     posit_valB_i,

    // output reg signed [511:0]  quire_acc_o
    // output reg [N-1:0] posit_val_o
    output      reg    signed [31:0]      kA_e_o, 
    output      reg  [31:0]               expA_e_o, 
    output      reg  [31:0]               regime_e_o,
    output      reg  [63:0]               frac64A_o
);

    //---------------- Input Registers ----------------
    reg [N-1:0] posit_valA_r;
    reg [N-1:0] posit_valB_r;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            posit_valA_r <= 8'd0;
            posit_valB_r <= 8'd0;
        end
        else begin
            posit_valA_r <= posit_valA_i;
            posit_valB_r <= posit_valB_i;
        end
    end

    //---------------- Core ----------------
    // wire signed [511:0] quire_acc_w;
    // wire [N-1:0] posit_val_w;
    wire          signed [31:0]        kA_e_w; 
    wire          [31:0]               expA_e_w; 
    wire          [31:0]               regime_e_w;
    wire          [63:0]               frac64A_w;

    posit_mac_quire_core #(
        .N(N),
        .ES(ES),
        .MANT_WIDTH(MANT_WIDTH),
        .Q_DIM(Q_DIM)
    ) u_core (
        .clk(clk),
        .rst_n(rst_n),
        .posit_valA_i(posit_valA_r),
        .posit_valB_i(posit_valB_r),
        // .quire_acc_o(quire_acc_w)
        // .posit_val_o(posit_val_w)
        .kA_e_o(kA_e_w),
        .expA_e_o(expA_e_w),
        .regime_e_o(regime_e_w),
        .frac64A_o(frac64A_w)
    );

    //---------------- Output Register ----------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            // quire_acc_o <= 512'd0;
            // posit_val_o <= 8'd0;
            kA_e_o      <= 0;
            expA_e_o    <= 0;
            regime_e_o  <= 0;
            frac64A_o   <= 0;
        end
        else begin
            // quire_acc_o <= quire_acc_w;
            // posit_val_o <= posit_val_w;
            kA_e_o      <= kA_e_w;
            expA_e_o    <= expA_e_w;
            regime_e_o  <= regime_e_w;
            frac64A_o   <= frac64A_w;
        end
    end

endmodule
