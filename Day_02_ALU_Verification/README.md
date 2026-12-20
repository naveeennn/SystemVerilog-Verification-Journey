# Day 2 · Verifying a 4-bit ALU in Vivado

The [testbench](tb/alu_tb.sv) checks all 16 × 16 input pairs for each of the [ALU’s eight operations](rtl/alu.sv). After each 10 ns delay, an immediate assertion compares `{zero, result}` with the reference function using `===`. An X or Z in either output fails the comparison for these binary inputs.

## Simulation results

| Vivado run | Tests | Passed | Failed | Console excerpt |
| --- | ---: | ---: | ---: | --- |
| Original ALU | 2,048 | 2,048 | 0 | [Correct run](results/correct.txt) |
| OR substituted for XOR | 2,048 | 1,873 | 175 | [Fault injection](results/xor-as-or.txt) |

The two excerpts show the final eight tests and totals from the original runs, before the testbench reported results by opcode.

## Per-opcode results

The new Vivado run isolates all **175 failures to opcode 4 (XOR)**. Each of the other seven operations passed all 256 input pairs.

![Vivado console showing 81 passes and 175 failures for opcode 4, with 1,873 passes across 2,048 tests](results/opcode-summary.png)

[View the console summary as text](results/opcode-summary.txt)

The testbench uses the three-bit `op` to index three unpacked arrays. Each input increments `total_counter[op]` and exactly one of `pass_counter[op]` or `fail_counter[op]`. After all 2,048 tests, two `foreach` loops print the eight rows and add up the totals.

### Why 175 tests fail

At **20,450 ns**, opcode 4 receives two operands equal to 15. XOR produces zero and sets the zero flag. OR produces 15 and clears the flag. In the testbench’s `{zero, result}` order, that changes `10000` to `01111`.

XOR and OR agree at a bit position for three input pairs out of four. Across four positions, 3⁴ = 81 of the 256 XOR cases still pass. The remaining **175 mismatches** account for all failures.

## Reproduce the runs

1. Add `rtl/alu.sv` as a design source and `tb/alu_tb.sv` as a simulation source. Set `alu_tb` as the simulation top.
2. Run behavioral simulation with assertions enabled and select **Run All**.
3. For the second run, change the XOR operation at opcode `3'b100` in the design from `a ^ b` to `a | b`. Leave the testbench unchanged.
4. Relaunch the simulation, run to completion, and restore the XOR operation afterward.
