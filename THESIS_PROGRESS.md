# Thesis Progress Log

Project: Cycle-aware backward slicing for CIRCT/MLIR hardware descriptions  
Repository: [cycle-aware-rtl-slicing](https://github.com/shreyasnale/cycle-aware-rtl-slicing) (active implementation repository; master branch)

## Purpose

This file records thesis implementation milestones, experiments, observed results, and open questions. Entries distinguish between code that runs and behavior that has been validated.

## Current baseline: Steps 1–6

### Step 1 — Create a small RTL test case
- **Goal:** Start with a circuit whose behavior and dependencies are easy to inspect.
- **Work:** Created a SystemVerilog counter with clock, reset, enable, and a 4-bit count output.
- **Result:** The counter is the initial test design used in the local prototype.
- **Status:** Implemented for the initial test case.

### Step 2 — Convert RTL to CIRCT/MLIR
- **Goal:** Work with a hardware-oriented intermediate representation.
- **Work:** Used `circt-verilog` with `--ir-hw` to generate `counter_hw.mlir`.
- **Result:** The generated IR contains combinational operations and a sequential register operation, including `comb.add`, `comb.mux`, and `seq.firreg`.
- **Status:** Generated successfully for the counter example.

### Step 3 — Extract SSA dependencies
- **Goal:** Determine which SSA values are used by each operation.
- **Work:** Implemented Python parsing logic to extract operation results and operand references from MLIR text.
- **Result:** The prototype prints initial result-to-operand relationships.
- **Status:** Prototype implemented; parser robustness needs further testing.

### Step 4 — Add dependency types and cycle offsets
- **Goal:** Represent initial data/control/state relationships and their temporal interpretation.
- **Work:** Added heuristic labels such as `DATA`, `CONTROL`, and `STATE`; combinational operations use offset 0 and `seq.firreg` data dependencies use offset -1. The clock operand is excluded from the data/state slice.
- **Result:** A typed dependency graph is produced for the counter IR.
- **Status:** Initial model only; operation semantics and offset conventions must be validated.

### Step 5 — Implement backward slicing
- **Goal:** Find values that may influence a chosen signal at a selected cycle within a cycle horizon.
- **Work:** Added a worklist of (signal, cycle) pairs, a visited set, and a minimum-cycle boundary.
- **Result:** The traversal runs and produces slices for different criterion cycles.
- **Status:** Prototype runs; correctness, completeness, and minimality are not yet established.

### Step 6 — Integrate the prototype
- **Goal:** Combine MLIR parsing, dependency construction, temporal labels, and backward traversal.
- **Work:** Integrated the workflow in `cycle_slice_auto.py` for the counter example.
- **Result:** The script prints visited signal/cycle pairs and a final slice.
- **Status:** End-to-end prototype runs on the initial example; this is not yet proof of semantic correctness.

## Current limitations and risks

- The parser uses text/regular-expression heuristics and may not support all valid MLIR forms.
- Operand roles, especially mux control/data operands, must be checked against CIRCT operation semantics.
- Sequential behavior, reset/enable logic, and the cycle-offset convention need manual validation.
- The current counter example is insufficient to demonstrate generality.
- Research novelty must be assessed through a focused literature review; no novelty claim is made here.

## Next milestone — Step 7: Validate against a manual reference

1. Write down the expected dependencies for the counter from the RTL and generated IR.
2. Verify each operation's operand roles and register-update semantics against CIRCT documentation or verified examples.
3. Compare the manual reference with the script output for selected criterion signals and cycles.
4. Record mismatches, fix the implementation, and rerun the tests.
5. Add at least one additional small combinational or sequential test case after the counter baseline is understood.

## Repeatable GitHub update workflow

For every milestone:

1. Make a focused code or documentation change.
2. Run the relevant command/test and preserve the actual output.
3. Update this log with **Goal**, **Changes**, **Validation**, **Outcome**, and **Open issues**.
4. Inspect the diff and ensure no credentials, local absolute paths, build artifacts, or unrelated files are included.
5. Commit with a concise message, for example `test: validate counter slice against manual reference`.
6. Push the commit and verify it appears on GitHub.

## Entry template

Copy this section for each new milestone:

### Step N — Short title
- **Goal:**
- **Changes:**
- **Validation command/test:**
- **Observed result:**
- **Status:** Not started / In progress / Implemented / Validated
- **Open issues:**
- **Next action:**

### Step 8 — Fix dangling-SSA bug in reduced-MLIR generation and validate cycle-bounded reduction
- **Goal:** Fix the cases where `generate_reduced_mlir` kept an operation (usually a `seq.firreg`) that referenced an operand whose defining operation had been cut by the cycle bound, producing MLIR that failed `circt-opt` validation. Then confirm cycle-bounded slicing actually reduces finite-depth logic and correctly does *not* reduce feedback logic.
- **Changes:**
  - `src/cycle_slicing/cycle_slice_tool_v4_portfix.py`: in `generate_reduced_mlir`, any SSA value used by a retained operation but no longer produced within the retained set is promoted to a new module input port (same SSA name, inferred type from the original IR) instead of being left dangling.
  - Added two benchmark designs: `benchmarks/mlir/mixed_test_hw.mlir` / `benchmarks/sv/mixed_test.sv` (feedback counter `count`, plus `data_copy`, `debug_value`, `status`) and `benchmarks/mlir/temporal_chain_hw.mlir` / `benchmarks/sv/temporal_chain.sv` (3-stage register chain `data -> reg_a -> reg_b -> reg_c -> output_value`, no feedback).
- **Validation command/test:** `python cycle_slice_tool_v4_portfix.py --mlir <file> --output <signal> --cycle <k>` for every cycle 0–5 on both designs, checked against real `circt-opt` (not a hand-rolled checker).
- **Observed result:**

  `temporal_chain` / `output_value` (14 original ops, depth 3, no feedback):

  | cycle | ops kept | reduction |
  |---|---|---|
  | 0 | 2 | 85.71% |
  | 1 | 9 | 35.71% |
  | 2 | 12 | 14.29% |
  | 3 | 14 | 0% |
  | 4 | 14 | 0% |
  | 5 | 14 | 0% |

  `mixed_test` / `count` (20 original ops, register with feedback):

  | cycle | ops kept | reduction |
  |---|---|---|
  | 0 | 2 | 90% |
  | 1 | 11 | 45% |
  | 3 | 11 | 45% |

  All cases: `CIRCT VALIDATION: PASS`, `CIRCT SV generation: PASS`.
- **Status:** Implemented, validated against `circt-opt`.
- **Open issues:**
  - `seq.firreg ... reset sync %rst, %val` (reset as an explicit register operand) is not yet followed as a dependency — only designs where `circt-verilog` lowers reset into a `comb.mux` are correctly handled.
  - Only operation-count reduction and syntactic (`circt-opt`) validity are shown. Behavioral equivalence between original and reduced design up to cycle k (e.g. via a miter + `circt-bmc`, or simulation) is not yet implemented — this is the next milestone.
  - Parser is still text/regex-based (`re.findall` over MLIR text), not CIRCT's own SSA/operation API, per the exposé's stated methodology.
- **Next action:** Implement a correctness check (miter comparing original vs. reduced design, formal via `circt-bmc -b k` or simulation) so that reduction results can be reported alongside a behavior-preservation guarantee, not operation counts alone.


## Later experiments — V4 to V6

The working notes for V4–V6 are summarized in [docs/DEVELOPMENT_HISTORY.md](docs/DEVELOPMENT_HISTORY.md), with commands in [docs/REPRODUCIBILITY.md](docs/REPRODUCIBILITY.md). The exact V4/V5 scripts and V6 RTL/testbench artifacts are not yet in this repository snapshot, so these measurements are labeled as working-note-reported rather than independently reproduced.

### V4 — reduction experiment
- **Reported files:** `reduction_analysis_v4.py`, `mixed_test_hw.mlir`, `mixed_test_reduced_v4.mlir`.
- **Observed result:** Not confirmed from the available repository snapshot.
- **Status:** Historical experiment noted; artifacts/results need upload and verification.

### V5 — mixed sequential/combinational reduction
- **Reported criterion:** RTL `<status,3>` mapped to SSA `<%7,3>`.
- **Reported counts:** 20 original MLIR operations, 13 retained, 7 removed (35% of counted operations).
- **Interpretation:** Operation-count metric only; not a gate-area, power or timing estimate.
- **Status:** Working-note-reported; scripts and input/output MLIR are not yet in this repository snapshot.

### V6 — lower and simulate
- **Reported workflow:** lower reduced MLIR with `--lower-seq-to-sv`, export SystemVerilog, then compile and simulate the original and reduced designs with Icarus Verilog.
- **Reported result:** PASS for status outputs over the test sequences exercised by the recorded testbench.
- **Limitation:** Simulation agreement for tested sequences is not a formal equivalence proof.
- **Status:** Working-note-reported; exact generated files and testbench still need to be uploaded for reproduction.

### Next concrete task
Upload the actual V4/V5 scripts, helper modules, source RTL, intermediate MLIR, reduced MLIR, reduced generated SystemVerilog and `tb_compare.sv`. Then rerun from a clean checkout and replace note-reported results with verified results and logs.

### Step 9 — Behavioural equivalence miter for cycle-bounded reduction
- **Goal:** `circt-opt` validation (Step 8) only proves the reduced MLIR is syntactically well-formed; it says nothing about whether the reduced circuit computes the same value as the original. Build a check that actually exercises this.
- **Approach:** `src/cycle_slicing/generate_miter.py` builds a self-contained "miter" MLIR file from an (original, reduced) pair:
  1. An **instrumented copy of the original module** that additionally exposes, as extra output ports, every SSA value the port-fix step promoted to a boundary input on the reduced module (i.e. every internal signal the reduced circuit could no longer compute for itself).
  2. A **renamed copy of the reduced module**, with any purely-numeric boundary port name (e.g. `%5`, legal as an MLIR SSA name but not as an `hw.instance` named-argument label) aliased to a safe identifier (`%bnd_5`) throughout its port list and body.
  3. A top-level `hw.module @miter` that instantiates both side by side, feeds them the same primary inputs, wires the reduced instance's boundary inputs to the live debug outputs of the original instance (i.e. the true value those cut signals held at that same cycle, not an arbitrary stimulus), and exposes `match = comb.icmp eq(origCriterion, reduCriterion)`.
  - If the retained operation graph is complete and correctly wired, `match` must be `1` on every cycle for any cycle bound used to build the reduced module — a wrong dependency offset, a missing retained op, or a mis-wired boundary port shows up as a concrete `match == 0` in simulation, which is exactly the class of bug Step 8 fixed.
  - `src/cycle_slicing/check_miter_ssa.py`: a structural self-checker (undefined-SSA-use and instance-result-arity checks across all 3 modules in the miter file) used to validate the generator's own output before spending a real toolchain run. Had to special-case `seq.firreg` forward references (a register's value can legally be used before its `seq.firreg` definition line in a flat `hw.module` body — already present and `circt-opt`-validated in the original benchmark files), since a naive linear SSA check flags these as false positives.
  - `benchmarks/tb/tb_miter_temporal_chain.sv`: example Icarus Verilog testbench driving the lowered miter with a reset pulse followed by randomized `data_in` stimulus, asserting `match` every cycle.
- **Self-validation performed (no real CIRCT toolchain available in this environment):** generated and structurally checked miters for `temporal_chain/output_value` at cycle 0, 1, 2, 3 (cycle 3 = full depth, zero boundary ports — degenerates to two structurally identical modules, a useful baseline sanity case) and for `mixed_test/count` at cycle 0, 1, 3, and `mixed_test/data_copy` at cycle 0. All passed the structural self-check (no undefined SSA references, instance LHS/result arity matches) across both the numeric-boundary-name case (`%5`/`%6`, needing the alias rename) and the register-name-boundary case (`%reg_a`).
- **Status:** Generator implemented and self-validated at the text/structure level only. **Not yet run through real `circt-opt`/`circt-verilog`/Icarus Verilog** — needs verification on the real CIRCT build, in particular: (a) whether `circt-opt` accepts the `hw.instance` named-argument syntax as emitted here, (b) whether the generated `miter.sv` actually compiles and simulates as expected.
- **Open issues:**
  - `circt-bmc -b k --module miter <file>` is suggested as a formal alternative to simulation but its exact invocation/flag set has not been verified against this CIRCT build.
  - Only one example testbench (temporal_chain's 3-input case) is provided; mixed_test's larger input set (clk, rst, enable, mode, data_in) needs its own testbench adapted from the template.
- **Next action:** Run `generate_miter.py` + the testbench on real hardware for both benchmarks across the full cycle sweep already validated in Step 8, confirm `match` holds every cycle, and record pass/fail results here.
## Step 10 — Synchronous Reset Dependency Support and Behavioral Validation

### Benchmark

`benchmarks/mlir/reset_sync_test_hw.mlir`

Criterion: `<output_value, 1>`

The benchmark contains a `seq.firreg` with next-state input `%next`, synchronous reset `%rst`, and reset value `%c0`.

### Reset Dependency Model

The slicer now explicitly represents the reset operands of `seq.firreg`:

- `%next -> %reg` — STATE dependency, offset `-1`
- `%rst -> %reg` — CONTROL dependency, offset `-1`
- `%c0 -> %reg` — DATA dependency, offset `-1`

For criterion `<output_value,1>`, the traversal reaches `%next`, `%rst`, and `%c0` at cycle 0.

This keeps the reset signal and reset value in the temporal semantic slice and prevents `%c0` from being incorrectly removed and promoted to a module input.

### Slice Result

- Original MLIR operations: 5
- Temporal slice nodes: 6
- Relevant MLIR operations: 4
- Final retained operations: 5
- Final removable operations: 0
- Potential reduction: 0.00%

The additional structurally required `%clk_wire` operation is retained to preserve the valid `seq.firreg` structure.

### Structural Validation

- CIRCT MLIR validation: PASS
- SystemVerilog generation: PASS
- Miter SSA validation: PASS
- Instance arity: MATCH
- Undefined SSA references: NONE

The generated miter exposes only the original primary inputs: `clk`, `rst`, and `data_in`. No artificial reset-value boundary port is introduced.

### Behavioral Validation

A dedicated testbench was created at `benchmarks/tb/tb_miter_reset_sync_test.sv`.

The testbench exercises:

1. reset initially
2. normal operation
3. synchronous reset re-engagement during the run
4. reset release
5. continued normal operation

Original and reduced designs were compared through the generated miter.

Result: PASS - reduced module matched original on every cycle (20 cycles checked).

This is simulation-based behavioral equivalence for the tested benchmark and stimulus, not a formal proof of equivalence for arbitrary RTL designs.

### Conclusion

Synchronous `seq.firreg` reset dependencies are now included in the cycle-aware dependency analysis. The implementation was validated through CIRCT structural checks and original-vs-reduced SystemVerilog simulation with reset exercised both initially and during operation.

## Step 11 — Non-constant Reset Value Generalization

### Benchmark

`benchmarks/mlir/reset_dynamic_test_hw.mlir`

Criterion: `<output_value, 1>`

This benchmark extends the synchronous reset case from Step 10 by replacing the constant reset value with a dynamically computed value.

The reset value is generated as:

```text
%reset_val = comb.add %fallback, %c1
```

and used by:

```text
seq.firreg %next clock %clk_wire reset sync %rst, %reset_val : i4
```

The existing synchronous reset dependency implementation was used without modification.

### Slice Result

- Temporal semantic slice includes `%c1`, `%data_in`, `%fallback`, `%next`, `%reset_val`, `%rst`, and `%reg`
- Relevant MLIR operations: 4
- Structural dependencies: 1
- Final retained operations: 5
- Final removable operations: 0
- Potential reduction: 0.00%

The zero reduction is expected because all operations contribute to the selected output through either the normal data path or the dynamically computed reset path.

### Structural Validation

- CIRCT MLIR validation: PASS
- SystemVerilog generation: PASS
- Miter SSA validation: PASS
- Instance arity: MATCH
- Undefined SSA references: NONE

### Behavioral Validation

A dedicated testbench was created at:

`benchmarks/tb/tb_miter_reset_dynamic_test.sv`

The testbench uses deterministic stimulus timing and exercises an initial synchronous reset, normal operation, a second synchronous reset with `fallback = 9`, reset release, and continued operation.

Original and reduced designs were compared through the generated miter for 20 cycles.

Result:

`PASS: reduced module matched original on every cycle (20 cycles checked).`

### Conclusion

The existing reset dependency implementation correctly generalizes from a constant reset value to a non-constant, dynamically computed synchronous reset value.

This benchmark therefore closes **Generalization Benchmark #1 — Non-constant reset value**.

This is simulation-based behavioral equivalence for the tested benchmark and stimulus, not a formal proof of equivalence for arbitrary RTL designs.


## Step 12 — FSM slicing with an independent sequential cone

- **Goal:** Check whether a cycle-aware slice of an FSM state excludes an unrelated register cone that shares the same clock.
- **Changes:** Added `benchmarks/rtl/fsm_unrelated_test.sv` and its CIRCT-lowered representation at `benchmarks/mlir/fsm_unrelated_test_hw.mlir`. The benchmark contains a three-state FSM and an independent `extra_in + 1` register driving `unrelated_out`.
- **Criterion:** `<state,3>`, minimum cycle 0.
- **Observed result:** 18 original operations; 15 retained; 3 removed; 16.67% operation-count reduction. The removed operations are the unrelated constant, addition, and register. The FSM logic remains in the semantic keep set; `seq.to_clock` is retained structurally.
- **Validation evidence:** The user-provided run transcript records `circt-opt` acceptance, slicer CIRCT validation PASS, and SystemVerilog generation PASS. This automation did not independently rerun the Windows toolchain. No behavioral miter or formal equivalence result is claimed.
- **Status:** Benchmark and structural slicing result recorded; behavioral equivalence remains open.
- **Next action:** Build and run an FSM original-versus-reduced miter with reset/start transition coverage, then test additional FSM encodings.
