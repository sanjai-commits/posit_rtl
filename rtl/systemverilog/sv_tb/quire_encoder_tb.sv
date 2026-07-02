module quire_encoder_tb;

parameter N_CRT = 32;
parameter N = 8;

logic  [(16*N_CRT)-1:0]     quire_acc;
logic                       quire_nar_i;
logic                       quire_zero_i;
logic  [N-1:0]              posit_val;

//-----------------Instantiation-----------------------
quire_encoder DUT(
    .quire_acc_i(quire_acc),
    .quire_nar_i(0),
    .quire_zero_i(0),
    .posit_val_o(posit_val)
);

//---------------Testcase generation-------------------
initial begin
    quire_acc = 512'd0;
end

endmodule