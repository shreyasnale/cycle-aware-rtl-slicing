# Cycle-Aware RTL Slicing in CIRCT/MLIR
## Detailed implementation and experiment work log

**Review date:** 2026-11-30  
**Repository:** [shreyasnale/cycle-aware-rtl-slicing](https://github.com/shreyasnale/cycle-aware-rtl-slicing)  
**Reviewed baseline:** 7553ded — Add synchronous reset dependency support  
**Scope:** This document consolidates implementation and evidence already recorded in the repository. It does not claim that CIRCT or Icarus was rerun during this documentation update.

## 1. Research objective

The thesis topic is **Control and Data Dependence Analysis in CIRCT/MLIR for Hardware Designs**. The current implementation focuses on a prototype for **cycle-aware backward RTL slicing**.

A conventional dependency question asks which values can influence a signal. A cycle-aware slice asks which values can influence a selected signal at a selected cycle. The slicing criterion is therefore represented as a pair: <signal, cycle>.

For example, <output_value, 3> means that the analysis starts from output_value at cycle 3 and walks backwards through dependencies that can affect it.

The intended outcome is a reduced hardware description that retains operations relevant to the selected criterion, together with structural operations required to keep the reduced CIRCT/MLIR valid.

## 2. Why the analysis is temporal

Consider a three-register chain:

data_in → reg_a → reg_b → reg_c → output_value

The value at the output is affected by values stored across earlier clock cycles. Under the prototype's cycle-indexing convention, a register next-state dependency moves the backward traversal one cycle earlier:

reg_c @ 3 → reg_b @ 2 → reg_a @ 1 → data_in @ 0

Combinational operations are traversed at the same cycle. This is why the analysis tracks pairs of SSA value and cycle, rather than only SSA values.

The exact dependency semantics are operation-specific. The current implementation is a research prototype with a limited, text-based parser; the rules below describe the implemented subset, not every possible CIRCT operation.

## 3. Processing pipeline

The current prototype follows this high-level flow:

1. Read a CIRCT/MLIR hardware module.
2. Extract SSA-producing operations and operand references.
3. Build typed dependency edges.
4. Associate dependency edges with temporal offsets.
5. Start a worklist traversal from the selected output and cycle.
6. Collect visited SSA-value/cycle pairs.
7. Determine which operations are semantically relevant.
8. Add structural dependencies required by retained operations.
9. Repair cut dependencies by promoting appropriate missing producers to module boundary inputs.
10. Emit reduced MLIR.
11. Run CIRCT validation and SystemVerilog generation.
12. Generate an original-versus-reduced miter where required, structurally check it, and simulate it with a testbench.

The main implementation is src/cycle_slicing/cycle_slice_tool_v4_portfix.py.

## 4. Implemented dependency model

| Source operation / operand | Dependency label | Offset | Current interpretation |
|---|---|---:|---|
| Supported comb.* operand | DATA (or operation-specific control) | 0 | Same-cycle combinational dependency |
| comb.mux operand 0 | CONTROL | 0 | Select signal controls the result |
| comb.mux remaining operands | DATA | 0 | Candidate data values |
| seq.firreg next-state operand | STATE | -1 | Previous-cycle value contributes to the current register state |
| seq.firreg reset signal | CONTROL | -1 | Reset condition controls the register update |
| seq.firreg reset value | DATA | -1 | Reset value contributes to the register update |
| seq.to_clock | Structural, not a semantic data edge | — | Retained when required by a retained register |

The reset edges were added for the explicit reset sync/async clause of seq.firreg. The current parser recognizes both spellings in its text pattern, but the committed behavioral experiment in this milestone validates synchronous reset only.

The offset of -1 is the prototype's convention for operands participating in the register update associated with the next cycle. It should be documented and tested against the intended cycle semantics; it must not be generalized to all sequential operations without checking their CIRCT semantics.

## 5. Backward traversal

The slicer uses a worklist of (signal, cycle) nodes and a visited set. For each dependency of the current target, it computes:

source_cycle = current_cycle + dependency_offset

A minimum-cycle bound prevents traversal beyond the selected history window. The visited set prevents repeatedly processing the same signal/cycle pair.

This is the mechanism that makes the result depend on the requested criterion cycle. A later criterion in a finite sequential chain generally requires more of the earlier chain than an earlier criterion.

## 6. Structural retention and boundary-port repair

Semantic slicing and structural repair solve different problems.

- **Semantic slicing** decides which values and operations can influence the selected criterion.
- **Structural repair** ensures that retained operations do not refer to SSA values whose definitions were removed.

The V4 port-fix implementation scans retained operations for operands whose producers are no longer retained. Appropriate cut values are promoted to additional module input ports, with types inferred from the original module text. The reduced module retains its original input ports and selected output, plus any required boundary ports.

This prevents dangling SSA references. However, boundary promotion is not a substitute for dependency analysis. The reset experiment exposed this distinction: a reset constant should be discovered as a semantic dependency and retained locally, rather than being incorrectly removed and then repaired as an external input.

## 7. Benchmark and experiment results

### 7.1 Temporal-chain benchmark

**Input:** benchmarks/mlir/temporal_chain_hw.mlir  
**RTL reference:** benchmarks/sv/temporal_chain.sv  
**Criterion:** output_value at cycles 0 through 5  
**Structure:** Three sequential registers separated by combinational additions and reset mux logic; no feedback loop in the data chain.

The Step 8 progress record reports 14 original MLIR operations:

| Criterion | Retained operations | Operation-count reduction |
|---|---:|---:|
| output_value @ 0 | 2 / 14 | 85.71% |
| output_value @ 1 | 9 / 14 | 35.71% |
| output_value @ 2 | 12 / 14 | 14.29% |
| output_value @ 3 | 14 / 14 | 0.00% |
| output_value @ 4 | 14 / 14 | 0.00% |
| output_value @ 5 | 14 / 14 | 0.00% |

**Interpretation:** the recorded retained-operation count increases as the criterion moves deeper into the finite chain. These percentages are based on counted MLIR operations. They are not measurements of gate count, area, power, timing, or physical implementation quality.

The progress log reports CIRCT validation and SystemVerilog generation passing for the Step 8 cycle sweep. The currently committed experiment directory includes experiments/output_value_cycle3/ with a reduced SystemVerilog artifact and a CIRCT validation transcript. The transcript records return code 0.

### 7.2 Mixed sequential/combinational benchmark

**Input:** benchmarks/mlir/mixed_test_hw.mlir  
**RTL reference:** benchmarks/sv/mixed_test.sv  
**Criterion:** count  
**Structure:** A feedback counter plus other datapaths such as debug and data-copy logic.

The Step 8 progress record reports 20 original MLIR operations:

| Criterion | Retained operations | Operation-count reduction |
|---|---:|---:|
| count @ 0 | 2 / 20 | 90.00% |
| count @ 1 | 11 / 20 | 45.00% |
| count @ 3 | 11 / 20 | 45.00% |

The committed experiments/count_cycle1/validation.txt records CIRCT MLIR validation with return code 0. The Step 8 progress record reports CIRCT validation and SystemVerilog generation passing for the recorded cases.

**Important evidence boundary:** the Step 9 miter generator and testbench files exist, but the Step 9 progress entry explicitly says that the generated temporal-chain and mixed-test miters had only been structurally self-checked at that point, not run through the real CIRCT/SystemVerilog/Icarus toolchain. Therefore, the mixed-test 45% reduction is an operation-count and structural-validation result; it must not be described as a completed 30-cycle behavioral-equivalence simulation.

### 7.3 Miter generation and structural self-checking

Files:

- src/cycle_slicing/generate_miter.py
- src/cycle_slicing/check_miter_ssa.py
- benchmarks/tb/tb_miter_temporal_chain.sv
- benchmarks/tb/tb_miter_mixed_test.sv

The miter generator creates:
1. An instrumented copy of the original module that exposes the cut values required by the reduced design.
2. A renamed copy of the reduced module.
3. A top-level miter that applies the same primary inputs to both designs, connects reduced boundary inputs to the corresponding original internal values, and compares the selected outputs.

The checker looks for undefined SSA uses, duplicate module names, and mismatches between instance result arity and the declared result list. It also accounts for the register forward-reference pattern described in the checker source.

The Step 9 record reports structural self-checks for selected temporal-chain and mixed-test criteria. It also explicitly records that real circt-opt, SystemVerilog lowering/export, and Icarus simulation had **not yet been completed for those Step 9 cases**. The structural checker is useful, but it is not a replacement for CIRCT validation or behavioral equivalence checking.

### 7.4 Explicit synchronous-reset benchmark

**Input:** benchmarks/mlir/reset_sync_test_hw.mlir  
**Testbench:** benchmarks/tb/tb_miter_reset_sync_test.sv  
**Experiment artifacts:** experiments/reset_sync_cycle1/  
**Criterion:** <output_value, 1>

The benchmark uses a seq.firreg with:
- normal next-state input %next,
- synchronous reset signal %rst,
- reset value %c0.

The reset-aware dependency builder adds:

| Source | Target | Type | Offset |
|---|---|---|---:|
| %next | %reg | STATE | -1 |
| %rst | %reg | CONTROL | -1 |
| %c0 | %reg | DATA | -1 |

The recorded slice statistics are:

| Metric | Recorded value |
|---|---:|
| Original MLIR operations | 5 |
| Temporal slice nodes | 6 |
| Semantically relevant MLIR operations | 4 |
| Final retained operations | 5 |
| Final removable operations | 0 |
| Potential operation-count reduction | 0.00% |

The additional retained operation is the clock-conversion operation required structurally by the retained register. The zero-reduction result is expected for this small benchmark: the reset-aware slice reaches nearly all of its logic.

**Recorded structural checks:**
- CIRCT MLIR validation: PASS
- SystemVerilog generation: PASS
- Miter SSA validation: PASS
- Instance result arity: MATCH
- Undefined SSA references: NONE
- Miter primary inputs: clk, rst, and data_in
- No artificial reset-value boundary input was introduced.

**Recorded behavioral check:** the reset testbench applies reset initially, performs normal operation, re-engages reset during the run, releases reset, and continues operation. The saved progress record reports:

PASS: reduced module matched original on every cycle (20 cycles checked).

This is simulation-based agreement for the tested benchmark and stimulus. It is not a formal proof for all input sequences or all RTL designs.

## 8. Validation levels and what each establishes

| Validation layer | What it checks | Current evidence |
|---|---|---|
| Dependency analysis | Whether the intended temporal sources are reached | Demonstrated on the recorded chain and reset cases; general completeness is not proven |
| CIRCT structural validation | Whether emitted reduced MLIR is accepted by the tool | PASS results recorded for Step 8 and Step 10 |
| SystemVerilog generation | Whether the validated reduced IR can be exported | PASS results recorded for Step 8 and Step 10 |
| Miter structural self-check | Undefined SSA uses, module naming, instance result arity | PASS for selected Step 9 cases |
| Simulation comparison | Whether original and reduced outputs match under applied stimuli | Reset benchmark: 20 checked cycles, PASS |
| Formal equivalence | Whether equivalence holds for all allowed inputs/states under a formal model | Not completed |

Keep these claims separate in reports and thesis writing. In particular, a valid MLIR module is not necessarily behaviorally equivalent, and a passing finite simulation is not a formal proof.

## 9. Repository artifact map

| Path | Purpose |
|---|---|
| src/pdg_from_mlir.py | Initial text-based dependency-graph prototype |
| src/cycle_slicing/cycle_slice_tool_v4_portfix.py | Cycle-aware slicing, dependency construction, reduction, structural repair |
| src/cycle_slicing/generate_miter.py | Original-versus-reduced miter generation |
| src/cycle_slicing/check_miter_ssa.py | Structural checks for generated miter MLIR |
| benchmarks/mlir/ | MLIR benchmark designs |
| benchmarks/sv/ | Corresponding RTL reference designs |
| benchmarks/tb/ | Miter testbenches |
| experiments/count_cycle1/ | Mixed-test count criterion artifacts |
| experiments/output_value_cycle3/ | Temporal-chain cycle-3 artifacts |
| experiments/reset_sync_cycle1/ | Synchronous-reset cycle-1 artifacts |
| THESIS_PROGRESS.md | Milestone log and recorded outcomes |
| docs/DEVELOPMENT_HISTORY.md | Historical development narrative |
| docs/REPRODUCIBILITY.md | Commands and reproduction notes |

## 10. Current limitations and open questions

1. **Parser scope:** the implementation parses MLIR text with regular expressions. It is not yet a general parser built on CIRCT's native operation/SSA APIs.
2. **Operation coverage:** operand-role and temporal rules are implemented for a limited set of operations. More CIRCT operations need explicit semantic treatment.
3. **Mux semantics:** the current rule treats operand 0 as control and the remaining operands as data; this must be checked against each supported operation form.
4. **Sequential semantics:** the current register and reset offsets are a chosen model that needs broader tests, including initialization and cycle-boundary behavior.
5. **Asynchronous reset:** the text pattern recognizes both sync and async spellings, but this milestone's behavioral benchmark validates synchronous reset only.
6. **Enable/hold behavior:** no dedicated enabled-register benchmark has yet been completed and validated.
7. **Hierarchy:** complete slicing across nested module instances has not been demonstrated.
8. **Miter execution:** Step 9's temporal-chain and mixed-test miter cases still need real CIRCT lowering/export and simulation evidence.
9. **Formal proof:** formal equivalence has not been established.
10. **Reproducibility:** the slicer currently contains a machine-specific CIRCT_OPT path. Tool versions and exact command transcripts should be recorded, and the path should be made configurable.
11. **Metrics:** operation-count reduction is a software-level IR metric, not a physical hardware PPA metric.
12. **Research novelty:** no novelty claim should be made until a focused literature review is completed.

## 11. Recommended next stage: enabled register / hold behavior

The next focused benchmark should model a register with an enable:

- when enable is active, the register loads data;
- when enable is inactive, the register retains its previous value.

The dependency analysis must account for the data path, the enable/control path, and the previous-state hold path. Before changing the slicer, create a small benchmark and run the current implementation unchanged. Record the observed slice and any mismatch first. Then update the dependency model, add a regression test, validate the reduced IR, and compare original and reduced behavior.

## 12. Suggested thesis-meeting summary

> I have implemented a prototype for cycle-aware backward RTL slicing in CIRCT/MLIR. The slicing criterion is a signal and a cycle, such as <output_value, 3>. The analysis builds typed dependencies and traverses them backwards with temporal offsets: supported combinational dependencies remain in the same cycle, while register next-state dependencies move to the previous cycle. I added structural boundary-port handling to prevent dangling SSA references and extended seq.firreg dependency extraction to include explicit reset control and reset-value operands. The prototype has been evaluated on temporal-chain, mixed-logic, and synchronous-reset benchmarks. CIRCT validation and SystemVerilog generation results are recorded, and the synchronous-reset benchmark passed a 20-cycle original-versus-reduced simulation. The general Step 9 miter flow still needs real toolchain execution for the temporal-chain and mixed-test cases, and formal equivalence remains future work.

---


## 7.5 FSM with an independent sequential cone (2026-12-10)

**RTL:** `benchmarks/rtl/fsm_unrelated_test.sv`  
**MLIR:** `benchmarks/mlir/fsm_unrelated_test_hw.mlir`  
**Criterion:** `<state,3>`, minimum cycle 0  
**Experiment record:** `docs/experiments/fsm_unrelated_cycle3.md`

The benchmark combines a three-state FSM with a separate register that computes `extra_in + 1`. Both registers use the same clock, but the unrelated register has no dependency on the FSM state or its controls. The recorded temporal slice follows the FSM state and transition logic across cycles 0–3.

The user-provided slicer transcript reports 18 original MLIR operations, 15 retained operations, and 3 removable operations (16.67% operation-count reduction). The removed operations are the unrelated constant, addition, and register. The clock conversion operation remains as a structural dependency. The transcript records CIRCT validation PASS and SystemVerilog generation PASS.

**Evidence boundary:** These results are transcribed from the user's local Windows console output; the toolchain was not rerun during this documentation update. This benchmark has not yet been checked with an original-versus-reduced behavioral miter or formal equivalence. Therefore, the result demonstrates structural slice separation for this example, not general FSM correctness or behavioral equivalence.
