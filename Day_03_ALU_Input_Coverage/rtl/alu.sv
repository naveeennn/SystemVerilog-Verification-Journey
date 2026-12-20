`timescale 1ns/1ps

// 4-bit unsigned ALU for exhaustive verification.
// ADD and SUB wrap modulo 16. Both shifts use b[1:0] (0 to 3 places).
// The zero flag describes the final four-bit result.
module alu (
    input  logic [3:0] a, b,
    input  logic [2:0] op,
    output logic [3:0] result,
    output logic       zero
);
    always_comb begin
        case (op)
            3'b000: result = a + b;                   // ADD
            3'b001: result = a - b;                   // SUB
            3'b010: result = a & b;                   // AND
            3'b011: result = a | b;                   // OR
            3'b100: result = a | b;                  // INTENTIONAL OR 
            3'b101: result = a << b[1:0];             // Logical left shift
            3'b110: result = a >> b[1:0];             // Logical right shift
            3'b111: result = (a < b) ? 4'd1 : 4'd0;   // Unsigned less-than
            default: result = 4'bxxxx;
        endcase
    end

    assign zero = (result == 4'd0);
endmodule
