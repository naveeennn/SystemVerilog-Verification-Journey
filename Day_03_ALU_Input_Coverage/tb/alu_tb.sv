`timescale 1ns / 1ps
module alu_tb;


logic  [3:0] a;
logic  [3:0] b;
logic  [2:0] op;
logic  [3:0] result;
logic  zero;
int hits [0:7][0:15][0:15];
int add [0:4];
real coverage;
real miss;
real repeated;

alu dut(
 .a(a),
 .b(b),
 .op(op),
 .result(result),
 .zero(zero)
 );
 
 
         int pass_counter  [0:7];
         int fail_counter  [0:7];
         int total_counter [0:7];
         int sum[0:2];

task automatic check_alu(input logic [3:0] x,
                          input logic [3:0] y,
                          input logic [2:0] opcode1);
          
         
         logic [4:0] expected;   
                      
         a = x;
         b = y;
         op = opcode1;
         expected = ref_alu(a,b,op);
         #10;
         
         hits[op][a][b]++;
         total_counter[op]++;
         assert({zero,result} === expected)
         begin
         $display("PASSED : INPUT A = %d INPUT B = %d OP = %d RESULT = %d ZEROFLAG = %d",a,b,op,result,zero);
         pass_counter[op]++;
         end
         else
         begin
         $error("FAILED :INPUT A = %d INPUT B = %d OP = %d EXPECTED RESULT = %b GOT RESULT = %b",a,b,op,expected,{zero,result});
         fail_counter[op]++;
         end
  
                         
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
   if(i===3)
   {a,b,op} = 2;
   else
   {a,b,op} = i;
   check_alu(a,b,op);
  end
  
   foreach (total_counter[i])
   begin
   $display("OPCODE:%d,TOTAL:%d,PASS:%d,FAIL:%d" ,i,total_counter[i],pass_counter[i],fail_counter[i]);
   end
   
   foreach (total_counter[i])
   begin
   sum[0] = sum[0] + total_counter[i];
   sum[1] = sum[1] + pass_counter[i];
   sum[2] = sum[2] + fail_counter[i];
   end
   
   foreach(hits[i,j,k])
   begin
   add[0] = add[0] + hits[i][j][k];
   if(hits[i][j][k] >= 1)
   add[1]++;
   if(hits[i][j][k] > 1)
   add[2]++;
   if(hits[i][j][k] === 0)
   add[3]++;  
   end
   
   add[4] = add[3] + add[1];
   $display("TOTAL TEST: %d TOTAL PASS: %d TOTAL FAIL: %d",sum[0],sum[1],sum[2]);
   coverage = 100.0*add[1]/add[4];
   miss     = 100 - 100.0*add[1]/add[4];
   repeated = 100.0*add[2]/add[4];
   
   
   $display("TOTAL POSSIBLE INPUT COMBINATIONS : %.2f%% ",add[4]);
   $display("TESTED INPUTS                     : %.2f%% ",add[0]);
   $display("UNIQUE INPUT COMBINATIONS         : %.2f%% ",add[1]);
   $display("REPEATED INPUT COMBINATIONS       : %.2f%% ",add[2]);
   $display("MISSED INPUT COMBINATIONS         : %.2f%% ",add[3]);
   
  $display("coverage : %.2f%% ",coverage);
  $display("miss     : %.2f%% ",miss);
  $display("repeated : %.2f%% ",repeated);
  $finish; 
end
endmodule
