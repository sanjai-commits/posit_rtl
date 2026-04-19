`timescale 1ns/1ps

module posit_top_tb;

parameter N  = 8;
parameter ES = 2;

// DUT input
reg [N-1:0] posit_val;

// DUT output
wire signed [31:0] p_val;

// reference value
reg signed [31:0] expected;

// counters
integer pass_count;
integer fail_count;

// Instantiate DUT
posit_top #(
    .N(N),
    .ES(ES)
) dut (
    .posit_val_i(posit_val),
    .p_val_o(p_val)
);


// ---------------- Reference Model ----------------
task compute_expected;
begin
    case(posit_val)

        8'b00000000: expected = 0;        // zero
        8'b10000000: expected = 0;        // NaR (handled as 0 here)

        // example known values
        8'b01000000: expected = 1;
        8'b11000000: expected = -1;

        8'b01001000: expected = 2;

        8'b01011111: expected = 15;

        // default: expected = p_val; // placeholder (can extend later)

    endcase
end
endtask


// ---------------- Compare task ----------------
task check_result;
begin
    if(p_val === expected) begin
        $display("PASS  posit=%b  p_val=%0d", posit_val, p_val);
        pass_count = pass_count + 1;
    end
    else begin
        $display("FAIL  posit=%b  DUT=%0d  EXP=%0d",
                  posit_val, p_val, expected);
        fail_count = fail_count + 1;
    end
end
endtask


// ---------------- Test Procedure ----------------
initial begin

    pass_count = 0;
    fail_count = 0;

    // Positive cases
    //posit_val = 8'b0_10_01_000; #10;
    //posit_val = 8'b01001000; #10;
    //posit_val = 8'b01001001; #10;
    posit_val = 8'b01001010; #10;
    posit_val = 8'b01001011; #10;
    
    posit_val = 8'b01001100; #10;
    posit_val = 8'b01001101; #10;
    posit_val = 8'b01001110; #10;
    posit_val = 8'b01001111; #10;
    
    posit_val = 8'b01010000; #10;
    posit_val = 8'b01010001; #10;
    posit_val = 8'b01010010; #10;
    posit_val = 8'b01010011; #10;
    
    posit_val = 8'b01010100; #10;
    posit_val = 8'b01010101; #10;
    posit_val = 8'b01010110; #10;
    posit_val = 8'b01010111; #10;
    
    posit_val = 8'b01011000; #10;
    posit_val = 8'b01011001; #10;
    posit_val = 8'b01011010; #10;
    posit_val = 8'b01011011; #10;
    
    posit_val = 8'b01011100; #10;
    posit_val = 8'b01011101; #10;
    posit_val = 8'b01011110; #10;
    posit_val = 8'b01011111; #10;
    
    posit_val = 8'b01100100; #10;
    posit_val = 8'b01100101; #10;
    posit_val = 8'b01100110; #10;
    posit_val = 8'b01100111; #10;
    
    posit_val = 8'b01101000; #10;
    posit_val = 8'b01101001; #10;
    posit_val = 8'b01101010; #10;
    posit_val = 8'b01101011; #10;
    
    posit_val = 8'b01101100; #10;
    posit_val = 8'b01101101; #10;
    posit_val = 8'b01101110; #10;
    posit_val = 8'b01101111; #10;
    
    posit_val = 8'b01110010; #10;
    compute_expected();
    check_result();

    $display("------------------------------");
    $display("PASS = %0d", pass_count);
    $display("FAIL = %0d", fail_count);
    $display("------------------------------");

    $finish;

end

endmodule
