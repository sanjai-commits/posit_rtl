`timescale 1ns/1ps

module posit_decoder_tb;

parameter N  = 8;
parameter ES = 2;

// ---------- DUT inputs ----------
reg  [N-1:0] posit_val;

// ---------- DUT outputs ----------
wire signed [5:0] scale_val;
wire [2:0] frac_val;

// ---------- expected values ----------
reg signed [5:0] exp_scale;
reg [2:0] exp_frac;

// ---------- Instantiate DUT ----------
posit_decoder #(
    .N(N),
    .ES(ES)
) dut (
    .posit_val(posit_val),
    .scale_val(scale_val),
    .frac_val(frac_val)
);

// ---------- task for checking ----------
task check_result;
begin
    #1;
    if(scale_val !== exp_scale)
        $display("ERROR: scale mismatch: expected=%0d got=%0d", exp_scale, scale_val);
    else
        $display("PASS scale = %0d", scale_val);

    if(frac_val !== exp_frac)
        $display("ERROR: fraction mismatch: expected=%b got=%b", exp_frac, frac_val);
    else
        $display("PASS fraction = %b", frac_val);

    $display("-------------------------------");
end
endtask

// ---------- Test Procedure ----------
initial begin

    $display("Time\tPosit\tScale\tFraction");

    // ------------------------------------------------
    // Case 1 : Positive number
    // posit = 0 110 01 01
    // regime = 11 → k = 1
    // exponent = 01 → 1
    // scale = 1*4 + 1 = 5
    // fraction bits = 01 → aligned = 001
    posit_val = 8'b00010101;
    exp_scale = -7;
    exp_frac  = 3'b001;
    check_result();

    #10;
    $display("Simulation Finished");
    $finish;

end


endmodule
// `timescale 1ns/1ps

// module posit_decoder_tb;

// parameter N  = 8;
// parameter ES = 2;

// // ---------- DUT inputs ----------
// reg  [N-1:0] posit_val;

// // ---------- DUT outputs ----------
// wire signed [5:0] scale_val;
// wire [2:0] frac_val;

// // ---------- Instantiate DUT ----------
// posit_decoder #(
//     .N(N),
//     .ES(ES)
// ) dut (
//     .posit_val(posit_val),
//     .scale_val(scale_val),
//     .frac_val(frac_val)
// );

// // ---------- Test Procedure ----------
// initial begin

//     $display("Time\tPosit\tScale\tFraction");
//     $monitor("%0t\t%b\t%d\t%b",$time, posit_val, scale_val, frac_val);

//     // Test vectors

//     posit_val = 8'b01100101; #10;   // example posit

//     #10;
//     $finish;

// end

// endmodule
