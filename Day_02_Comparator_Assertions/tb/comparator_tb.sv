`timescale 1ns/1ps

module comparator_tb;
    logic [3:0] a, b;
    logic eq, gt, lt;

  comparator dut(
    .a(a), .b(b), .eq(eq), .gt(gt), .lt(lt)
  );
  
  
    int pass = 0;
    int fail = 0;
    int count = 0;
    
  task automatic check_comparator(input logic [3:0] x,
                                  input logic [3:0] y);
    
    logic [2:0] expected;
    
    a = x;
    b = y;
    expected = reference_comparator(a,b);
    #10;
    
     assert ({eq,gt,lt}===expected)
      begin
        $display("PASSED: a = %d , b = %d , eq = %d , gt = %d, lt = %d",a,b,eq,gt,lt);
        pass++;
      end
    else
      begin
        $error("FAILED: Expected a = %d , b = %d , eq = %d , gt = %d, lt = %d , got a = %d , b = %d , eq = %d , gt = %d, lt = %d" ,a,b,expected[2],expected[1],expected[0],a,b,eq,gt,lt);
        fail++;
      end
    assert ($onehot({eq,gt,lt}))
      else
        $error("FAILED: Expected a = %d , b = %d , eq = %d , gt = %d, lt = %d , got a = %d , b = %d , eq = %d , gt = %d, lt = %d" ,a,b,expected[2],expected[1],expected[0],a,b,eq,gt,lt);
    assert (!$isunknown({eq,gt,lt}))
       else
        $error("FAILED: Expected a = %d , b = %d , eq = %d , gt = %d, lt = %d , got a = %d , b = %d , eq = %d , gt = %d, lt = %d" ,a,b,expected[2],expected[1],expected[0],a,b,eq,gt,lt);
      
     
  endtask
  
  function automatic logic [2:0] reference_comparator(input logic [3:0] a,
                                                      input logic [3:0] b);
    
    logic expected_eq;
    logic expected_gt;
    logic expected_lt;
    logic [2:0] result;
    
    expected_eq = (a == b);
    expected_gt = (a > b);
    expected_lt = (a < b);
    return {expected_eq,expected_gt,expected_lt};
  endfunction
    
  
  
  initial 
    begin
      for(int i = 0 ; i < 256 ; i++)
        begin
          {a,b} = i[7:0];
          check_comparator(a,b);
        end
      
      count = pass + fail;
      
      $display("Total test ; %d",count);
      $display("Total pass ; %d",pass);
      $display("Total fail ; %d",fail);
      
     $finish;
    end
endmodule
