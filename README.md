# SV Verification Lab

[Day 4 · ALU failure replay](Day_04_ALU_Failure_Replay/) · [Day 3 · ALU input coverage](Day_03_ALU_Input_Coverage/) · [4-bit ALU verification](Day_02_ALU_Verification/) · [Per-opcode results](Day_02_ALU_Verification/#per-opcode-results) · [Comparator testbench](Day_02_Comparator_Assertions/tb/comparator_tb.sv)

## Day 2 · Testing a 4-bit unsigned comparator in Vivado

Changing `a > b` to `a >= b` breaks exactly **16 of 256 input pairs**. The two runs use the same [SystemVerilog testbench](Day_02_Comparator_Assertions/tb/comparator_tb.sv). Only the greater-than comparison changes in the [design](Day_02_Comparator_Assertions/rtl/comparator.sv).

| Comparator | Tests | Passed | Failed | Final `{eq, gt, lt}` at (15, 15) | Waveform |
| --- | ---: | ---: | ---: | :---: | --- |
| Correct · `a > b` | 256 | 256 | 0 | `100` | [Correct run](Day_02_Comparator_Assertions/results/correct-waveform.webp) |
| Injected fault · `a >= b` | 256 | 240 | 16 | `110` | [Faulty run](Day_02_Comparator_Assertions/results/faulty-waveform.webp) |

| Correct run | Faulty run |
| :---: | :---: |
| ![Correct run console showing 256 passes and zero failures](Day_02_Comparator_Assertions/results/correct-summary.webp) | ![Faulty run console showing 240 passes and 16 failures](Day_02_Comparator_Assertions/results/faulty-summary.webp) |

### Reading the waveforms

The cursor at **2,560 ns** shows both inputs at hexadecimal `f` (15). In the correct run, only `eq` is high. In the faulty run, `eq` and `gt` are high together. The faulty run's counters show `000000f0` passes and `00000010` failures in hexadecimal, matching the decimal console totals.

![Correct comparator waveform with eq high and gt low at the final pair](Day_02_Comparator_Assertions/results/correct-waveform.webp)

![Faulty comparator waveform with both eq and gt high at the final pair](Day_02_Comparator_Assertions/results/faulty-waveform.webp)

### What the assertions check

The loop enumerates all binary input pairs from (0, 0) through (15, 15). The task drives each pair, computes a reference value and waits 10 ns before checking the outputs.

| Immediate assertion | Purpose | Faulty result for equal inputs |
| --- | --- | --- |
| `{eq,gt,lt} === expected` | Compare all outputs with the reference function | Fails because `110` differs from `100` |
| `$onehot({eq,gt,lt})` | Check for exactly one high bit | Fails because two bits are high |
| `!$isunknown({eq,gt,lt})` | Check for X or Z | Passes because every bit is known |

Only the first assertion changes the pass and fail counters. Two failing assertions on the same pair therefore contribute one failed test. Each of the 16 possible input values has exactly one equal partner.

### Reproduce in Vivado

1. Add `rtl/comparator.sv` from the Day 2 folder to **Design Sources** and `tb/comparator_tb.sv` to **Simulation Sources**.
2. Select `comparator_tb` as the simulation top. Launch behavioral simulation with assertions enabled and choose **Run All**.
3. For the fault experiment, change only `assign gt = (a > b);` to `assign gt = (a >= b);` in the design. Relaunch the simulation and run to completion. The assertion errors are intentional.
4. Restore `>` after the experiment. Leave the reference function unchanged throughout.

The screenshots capture the two original Vivado runs. This source package contains the pasted testbench and a comparator implementation matching the exercise.
