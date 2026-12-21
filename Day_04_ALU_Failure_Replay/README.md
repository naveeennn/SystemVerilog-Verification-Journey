# Day 4 · Replaying failed ALU test vectors

The [testbench](tb/alu_tb.sv) stores every input that fails an assertion and runs those inputs again. The [ALU](rtl/alu.sv) deliberately performs OR at opcode 4, where the reference model expects XOR.

## How replay works

1. Generate all 2,048 combinations of two 4-bit operands and a 3-bit opcode. Store each 11-bit `{a, b, op}` vector in a dynamic array.
2. Apply each stored vector, wait 10 ns and check both the result and zero flag. On failure, grow a second dynamic array by one element, preserve its contents and append the failing vector.
3. Assert that the number of saved vectors equals the original failure count. Record coverage before replay.
4. Replay the saved vectors through the same checking task. Separate counters track the second pass. Replay leaves the original coverage counters and failure list unchanged.

## Expected results

| Phase | Executions | Passed | Failed |
| --- | ---: | ---: | ---: |
| Exhaustive test | 2,048 | 1,873 | 175 |
| Failed-vector replay | 175 | 0 | 175 |

The first pass covers **100% of the input combinations**. XOR and OR differ when both operands have a 1 at the same bit position. Of the 256 operand pairs for opcode 4, only 3⁴ = 81 pairs have no shared 1 bits. The other 175 should fail again, giving **100% reproducibility**. If the original run has no failures, the replay list stays empty and the testbench reports `NA`.

## Run in Vivado

1. Add [alu.sv](rtl/alu.sv) under Design Sources and [alu_tb.sv](tb/alu_tb.sv) under Simulation Sources. Select only the Day 4 versions to avoid duplicate module names.
2. Set `alu_tb` as the simulation top. Launch behavioral simulation with assertions enabled and select **Run All**.
3. Expect assertion errors from the injected fault in both phases. Check the saved array size and compare the two summaries with the table above.
