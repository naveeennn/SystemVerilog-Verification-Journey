# Day 3 · Measuring input coverage for a 4-bit ALU

The [Vivado run](results/coverage-summary.txt) executed **2,048 tests** and exercised **2,047 distinct inputs**. A deliberate stimulus error repeated one input and skipped another. A separate fault in the [ALU](rtl/alu.sv) caused 175 assertion failures.

## What the coverage counters found

The [testbench](tb/alu_tb.sv) packs the loop index into `{a, b, op}`. At index 3 it drives the value 2 again. Only the three opcode bits change between those two inputs.

| Input (a, b, op) | Operation | Times applied | Total tests for opcode |
| --- | --- | ---: | ---: |
| (0, 0, 2) | AND | 2 | 257 |
| (0, 0, 3) | OR | 0 | 255 |

The testbench increments `hits[op][a][b]` before checking the output, so a failing assertion still counts as a visit. A final `foreach` loop scans all 8 × 16 × 16 counters.

| Metric | Count | Share of possible inputs |
| --- | ---: | ---: |
| Distinct inputs exercised | 2,047 | 99.95% |
| Missing inputs | 1 | 0.05% |
| Inputs exercised more than once | 1 | 0.05% |

The repeated input is included in the distinct count. The first five combination totals in the original console output carry a stray percent sign. The table shows those counts in their intended units.

## What the assertions found

The RTL deliberately performs OR at opcode 4, where the reference model expects XOR. All 256 operand pairs for this opcode were exercised. The results differ whenever the operands share a set bit, producing **81 passes and 175 failures** for opcode 4. The other seven operations passed every applied test. Overall, 1,873 tests passed and 175 failed.

## Reproduce the run

1. In Vivado, add this folder’s [RTL](rtl/alu.sv) as a design source and [testbench](tb/alu_tb.sv) as a simulation source. Select only the Day 3 versions because Day 2 uses the same module names.
2. Set `alu_tb` as the simulation top. Run behavioral simulation with assertions enabled and select **Run All**.
3. Expect assertion errors from the intentional fault. Compare the final summary at 20,480 ns with the [console excerpt](results/coverage-summary.txt).
