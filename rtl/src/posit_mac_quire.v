module posit_mac_quire #(
    parameter N          = 8,
    parameter N_CRT      = 32,
    parameter ES         = 2,
    parameter MANT_WIDTH = 4,
    parameter FRAC_WIDTH = 64,
    parameter Q_DIM      = 16*N_CRT
)(
    input              clk,
    input              rst_n,
    input  [N-1:0]     posit_valA_i,
    input  [N-1:0]     posit_valB_i,

    output reg [N-1:0] posit_val_o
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
    wire [N-1:0] posit_val_w;

    posit_mac_quire_core #(
        .N(N),
        .N_CRT(N_CRT),
        .ES(ES),
        .MANT_WIDTH(MANT_WIDTH),
        .FRAC_WIDTH(FRAC_WIDTH)
    ) u_core (
        .clk(clk),
        .rst_n(rst_n),
        .posit_valA_i(posit_valA_r),
        .posit_valB_i(posit_valB_r),
        .posit_val_o(posit_val_w)
    );

    //---------------- Output Register ----------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            posit_val_o <= 8'd0;
        else
            posit_val_o <= posit_val_w;
    end

endmodule
