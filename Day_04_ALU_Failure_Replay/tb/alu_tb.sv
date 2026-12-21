`timescale 1ns / 1ps
module alu_tb;


logic  [3:0] a;
logic  [3:0] b;
logic  [2:0] op;
logic  [3:0] result;
logic  zero;
int hits [0:7][0:15][0:15];
int add [0:4];
int n = 0;
int m = 0;
logic [10:0] arr [];
logic [10:0] arr1 [];
int replay;
real coverage;
real miss;
real repeated;
real reproduce;
int zero_error;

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
         int replay_pass   [0:7];
         int replay_fail   [0:7];
         int replay_counter[0:7];
         int sum[0:2];
         int replay_sum[0:2];

task automatic check_alu(input logic [3:0] x,
                          input logic [3:0] y,
                          input logic [2:0] opcode1);
          
         
         logic [4:0] expected;   
                      
         a = x;
         b = y;
         op = opcode1;
         expected = ref_alu(a,b,op);
         #10;
         
         
         
         if(replay)
         replay_counter[op]++;
         else
         begin
         total_counter[op]++;
         hits[op][a][b]++;
         end
         
         assert({zero,result} === expected)
         begin
         $display("PASSED : INPUT A = %d INPUT B = %d OP = %d RESULT = %d ZEROFLAG = %d",a,b,op,result,zero);
         if(replay)
         replay_pass[op]++;
         else
         pass_counter[op]++;
         end
         else
         begin
         $error("FAILED :INPUT A = %d INPUT B = %d OP = %d EXPECTED RESULT = %b GOT RESULT = %b",a,b,op,expected,{zero,result});
         if(replay)
         replay_fail[op]++;
         else
         begin
         fail_counter[op]++;
         arr1 = new[arr1.size()+1](arr1);
         arr1[m] = {a,b,op};
         m++;
         end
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
   
  n = 2048;
  arr = new[n];
  
  foreach(arr[y])
  arr[y] = y;
  
  foreach(arr[i])
  begin
   {a,b,op} = arr[i];
   check_alu(a,b,op);
  end
   
   $display("ALLOCATED ARRAY SIZE : %d",arr.size());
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
   
   assert(arr1.size()===sum[2])
   $display("failed-vector array size equals the original failure count and the size of the array is : %d",arr1.size());
   else
   $error("failed-vector array size not equals the original failure count and the size of the array is : %d",arr1.size());
   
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

   $display("TOTAL POSSIBLE INPUT COMBINATIONS : %d ",add[4]);
   $display("TESTED INPUTS                     : %d ",add[0]);
   $display("UNIQUE INPUT COMBINATIONS         : %d ",add[1]);
   $display("REPEATED INPUT COMBINATIONS       : %d ",add[2]);
   $display("MISSED INPUT COMBINATIONS         : %d ",add[3]);
   
  $display("coverage : %.2f%% ",coverage);
  $display("miss     : %.2f%% ",miss);
  $display("repeated : %.2f%% ",repeated);
  
  if(sum[2]>=1)
  zero_error = 1;
  else
  zero_error = 0;
  
  replay = 1;
  foreach(arr1[i])
  begin
  $display("a:%d  b:%d  op:%d",arr1[i][10:7],arr1[i][6:3],arr1[i][2:0]);
  check_alu(arr1[i][10:7],arr1[i][6:3],arr1[i][2:0]);
  end
  
  foreach(replay_counter[i])
   begin
   replay_sum[0] = replay_sum[0] + replay_counter[i];
   replay_sum[1] = replay_sum[1] + replay_pass[i];
   replay_sum[2] = replay_sum[2] + replay_fail[i];
   end
   
    
  
  $display("TOTAL REPLAYED: %d REPLAY PASS: %d REPLAY FAIL: %d",replay_sum[0],replay_sum[1],replay_sum[2]);
  if(zero_error)
  begin
  reproduce = 100.0*replay_sum[2] /replay_sum[0];
  $display("REPRODUCIBILTY: %.2f%% ",reproduce);
  end
  else
  $display("REPRODUCIBILTY = NA");
  $finish; 
  
end
endmodule
