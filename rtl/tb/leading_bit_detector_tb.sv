`timescale 1ns/1ps

module tb_leading_bit_detector;

parameter input_dim  = 7;
parameter output_dim = 3;

reg  [input_dim-1:0] data_in;
reg                  leading_bit;
wire [output_dim-1:0] run_count;

// DUT
leading_bit_detector #(
    .IN_W(input_dim),
    .OUT_W(output_dim)
) dut (
    .data_in_i(data_in),
    .leading_bit_i(leading_bit),
    .run_count_o(run_count)
);

// ---------------- TEST PROCEDURE ----------------
initial begin

    $display("Time\tleading_bit\tdata_in\t\t run_count");

    // Test 1 : Leading ones (2)
    leading_bit = 1;
    data_in     = 7'b1001010;
    #10;
    assert(run_count == 1)
        else $error("Test1 FAILED");

//    // Test 2 : Leading ones (4)
//    leading_bit = 1;
//    data_in     = 7'b1111001;
//    #10;
//    assert(run_count == 4)
//        else $error("Test2 FAILED");

//    // Test 3 : Leading ones (1)
//    leading_bit = 1;
//    data_in     = 7'b1010101;
//    #10;
//    assert(run_count == 1)
//        else $error("Test3 FAILED");

//    // Test 4 : Leading zeros (3)
//    leading_bit = 0;
//    data_in     = 7'b0001010;
//    #10;
//    assert(run_count == 3)
//        else $error("Test4 FAILED");

//    // Test 5 : Leading zeros (1)
//    leading_bit = 0;
//    data_in     = 7'b0111111;
//    #10;
//    assert(run_count == 1)
//        else $error("Test5 FAILED");

//    // Test 6 : Leading zeros (5)
//    leading_bit = 0;
//    data_in     = 7'b0000011;
//    #10;
//    assert(run_count == 5)
//        else $error("Test6 FAILED");
        
//   //Test 7 Leading zeros(0)
//   leading_bit = 0;
//   data_in     = 7'b1000000;
//   #10;
//   assert(run_count == 0)
//        else $error("Test7 FAILED");

//    //Test 7 Leading zeros(0)
//    leading_bit = 1;
//    data_in     = 7'b0100000;
//    #10;
//    assert(run_count == 0)
//        else $error("Test8 FAILED");
    $display("All tests completed.");
    $finish;

end

// waveform printing
initial begin
    $monitor("%0t\t\t%b\t\t%d",
             $time, data_in, run_count);
end

endmodule
