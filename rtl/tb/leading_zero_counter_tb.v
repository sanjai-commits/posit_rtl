`timescale 1ns/1ps

module leading_zero_counter_tb;

    localparam WIDTH = 16;
    localparam OUT_W = 4;   // log2(16)

    reg  [WIDTH-1:0] data_i;
    wire [OUT_W-1:0] count_o;
    wire             all_zero_o;

    // DUT
    leading_zero_counter #(
        .WIDTH(WIDTH),
        .OUT_W(OUT_W)
    ) dut (
        .data_i(data_i),
        .count_o(count_o),
        .all_zero_o(all_zero_o)
    );

    task apply;
        input [WIDTH-1:0] din;
        begin
            data_i = din;
            #5;
            $display("time=%0t data=%b count=%0d all_zero=%b",
                     $time, data_i, count_o, all_zero_o);
        end
    endtask

    initial begin
        $display("-----------------------------------------------");
        $display("      data               count    all_zero");
        $display("-----------------------------------------------");

        apply(16'b1000_0000_0000_0000); // LZ = 0
        apply(16'b0100_0000_0000_0000); // LZ = 1
        apply(16'b0010_0000_0000_0000); // LZ = 2
        apply(16'b0001_0000_0000_0000); // LZ = 3

        apply(16'b0000_1000_0000_0000); // LZ = 4
        apply(16'b0000_0100_0000_0000); // LZ = 5
        apply(16'b0000_0010_0000_0000); // LZ = 6
        apply(16'b0000_0001_0000_0000); // LZ = 7

        apply(16'b0000_0000_1000_0000); // LZ = 8
        apply(16'b0000_0000_0100_0000); // LZ = 9
        apply(16'b0000_0000_0010_0000); // LZ = 10
        apply(16'b0000_0000_0001_0000); // LZ = 11

        apply(16'b0000_0000_0000_1000); // LZ = 12
        apply(16'b0000_0000_0000_0100); // LZ = 13
        apply(16'b0000_0000_0000_0010); // LZ = 14
        apply(16'b0000_0000_0000_0001); // LZ = 15

        apply(16'b0000_0000_0000_0000); // All zeros

        $display("-----------------------------------------------");
        $finish;
    end

endmodule