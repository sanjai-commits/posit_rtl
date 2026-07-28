class pack;

  rand  bit [3:0] addr1;
  randc bit [3:0] addr2;

endclass


module random_tb;
    integer min;
    integer max;
    
    
  pack p1;

  initial begin
    min = 2;
    max = 8;
    p1 = new();

    repeat(20) begin

      assert(
        p1.randomize() with {
        addr1>min; 
        addr1<max;
        addr2<min;
        });

      $display("addr1 = %0d   addr2 = %0d",
                p1.addr1, p1.addr2);

    end

  end

endmodule