`timescale 1ns / 1ps
module alu_tb;


logic  [3:0] a;
logic  [3:0] b;
logic  [2:0] op;
logic  [3:0] result;
logic  zero;

alu dut(
 .a(a),
 .b(b),
 .op(op),
 .result(result),
 .zero(zero)
 );


         int pass  = 0;
         int fail  = 0;
         int count = 0;

task automatic check_alu(input logic [3:0] x,
                          input logic [3:0] y,
                          input logic [2:0] opcode1);


         logic [4:0] expected;

         a = x;
         b = y;
         op = opcode1;
         expected = ref_alu(a,b,op);
         #10;

         assert({zero,result} === expected)
         begin
         $display("PASSED : INPUT A = %d INPUT B = %d OP = %d RESULT = %d ZEROFLAG = %d",a,b,op,result,zero);
         pass++;
         end
         else
         begin
         $error("FAILED :INPUT A = %d INPUT B = %d OP = %d EXPECTED RESULT = %b GOT RESULT = %b",a,b,op,expected,{zero,result});
         fail++;
         end
         assert(!$isunknown({zero,result}))
         else
         $error("UNKNOWN :INPUT A = %d INPUT B = %d OP = %d EXPECTED RESULT = %b GOT RESULT = %b",a,b,op,expected,{zero,result});

endtask

function automatic logic [4:0] ref_alu(input logic [3:0] a,
                              input logic [3:0] b,
                              input logic [2:0] op);

          logic [3:0] result;
          logic zero;


          case (op)
            3'b000:result = a + b;                   // ADD
            3'b001:result = a - b;                   // SUB
            3'b010:result = a & b;                   // AND
            3'b011:result = a | b;                   // OR
            3'b100:result = a ^ b;                   // XOR
            3'b101:result = a << b[1:0];             // Logical left shift
            3'b110:result = a >> b[1:0];             // Logical right shift
            3'b111:result = (a < b) ? 4'd1 : 4'd0;   // Unsigned less-than
            default:result = 4'bxxxx;
        endcase

        zero = (result == 4'd0);
        return ({zero,result});

endfunction

initial
begin

  for(int i = 0;i<2048;i++)
  begin
   {a,b,op} = i;
   check_alu(a,b,op);
  end

   count = pass + fail;

   $display("TOTAL TEST: %d" , count);
   $display("PASS: %d" , pass);
   $display("FAIL: %d" , fail);

   $finish;

end



endmodule
