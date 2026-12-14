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

## Step 12 — Multi-Module / Hierarchy Limitation (Documented, Deferred)

### Benchmark

`benchmarks/rtl/hierarchy_test.sv`, a trivial two-module design (`top`
instantiating `child`), converted to real CIRCT MLIR via `circt-verilog`.

### Result

Running the slicer with `--output output_value --cycle 0` resolved the
criterion to `<%0,0>` — `@child`'s internal value — instead of `@top`'s
actual output `%child_inst.result`. The criterion-resolution function
uses an unscoped, single-match `re.search` across the whole file for
both `hw.module` and `hw.output`, with no module boundary awareness and
no check that the found output's name matches the requested `--output`
argument. This has held, by coincidence, for every single-module
benchmark so far, since there was only ever one `hw.module`/`hw.output`
pair to find.

A second, compounding issue was also confirmed: CIRCT's dotted
destructured-instance-result naming (`%child_inst.result`) does not
match the `[\w-]+` identifier regex used throughout the tool, so
`hw.instance` operations are invisible to dependency construction
independent of the criterion bug above.

### Decision

Full hierarchy support requires a module-aware (`ModuleInfo`-based)
redesign, not a local patch — contrast with the `seq.firreg` reset
fixes, each of which was a localized addition to an already-correct
architecture. This was deliberately deferred in favor of completing
generalization testing across single-module RTL patterns first (the
existing architecture covers these without requiring a redesign).

Full details, root-cause code citations, and a sketch of the required
redesign are recorded in `docs/LIMITATIONS.md`.

## Step 13 — Asynchronous Reset Generalization

### Benchmark

`benchmarks/rtl/reset_async_test.sv`, converted to real CIRCT MLIR via
`circt-verilog`:

```mlir
hw.module @reset_async_test(in %clk : i1, in %rst : i1, in %data_in : i4, out output_value : i4) {
  %c1_i4 = hw.constant 1 : i4
  %c0_i4 = hw.constant 0 : i4
  %0 = comb.add %data_in, %c1_i4 : i4
  %1 = seq.to_clock %clk
  %output_value = seq.firreg %0 clock %1 reset async %rst, %c0_i4 : i4
  hw.output %output_value : i4
}
```

Criterion: `<output_value, 1>`

This benchmark replaces the `reset sync` keyword used in Steps 10–11
with `reset async`, keeping a constant reset value, to test whether the
existing reset-dependency regex (`reset\s+(?:sync|async)\s+...`)
generalizes to the async spelling without modification.

### Slice Result

- Temporal semantic slice includes `%0`, `%c0_i4`, `%c1_i4`, `%data_in`,
  `%rst`, and `%output_value`
- `%rst` and `%c0_i4` are both correctly tracked at cycle 0 (offset -1,
  the same offset as the register's next-value operand `%0`) — i.e.
  identical treatment to the `reset sync` case
- Relevant MLIR operations: 4
- Structural dependencies: 1
- Final retained operations: 5
- Final removable operations: 0
- Potential reduction: 0.00%

No code change was required. The existing fix already generalizes
correctly to the async spelling, because both keywords are matched by
the same regex and are given the same offset treatment.

### Structural Validation

- CIRCT MLIR validation (`circt-opt`, round-tripped unchanged): PASS
- Miter SSA validation: PASS
- Instance arity: MATCH
- Undefined SSA references: NONE

### Behavioral Validation

A dedicated testbench was created at `benchmarks/tb/tb_miter_reset_async_test.sv`.
Unlike the Step 10/11 testbenches, this one asserts and releases `rst`
asynchronously, mid-cycle, with no clock edge occurring during the
pulse — specifically exercising the asynchronous-reset path rather than
reusing synchronous-style, clock-edge-aligned stimulus.

The testbench exercises:

1. reset initially
2. normal operation
3. asynchronous reset re-engagement during the run (mid-cycle, not
   clock-edge-aligned)
4. reset release
5. continued normal operation

Result: PASS - reduced module matched original on every cycle (20 cycles checked).

This is simulation-based behavioral equivalence for the tested
benchmark and stimulus, not a formal proof of equivalence for arbitrary
RTL designs.

### Conclusion

The existing reset dependency implementation correctly generalizes from
synchronous to asynchronous reset. This benchmark closes
**Generalization Benchmark #3 — Asynchronous reset** (module hierarchy,
Benchmark #2, remains open and documented in `docs/LIMITATIONS.md`).

## Step 14 — Multiple Clock Domain Generalization (Disjoint Domains)

### Benchmark

`benchmarks/rtl/multi_clock_test.sv`: two registers, each clocked by its
own independent clock (`clk_a`, `clk_b`), with no logical connection
between the two domains. Converted to real CIRCT MLIR via
`circt-verilog`:

```mlir
hw.module @multi_clock_test(in %clk_a : i1, in %clk_b : i1, in %data_in : i4, out out_a : i4, out out_b : i4) {
  %c2_i4 = hw.constant 2 : i4
  %c1_i4 = hw.constant 1 : i4
  %0 = comb.add %data_in, %c1_i4 : i4
  %1 = seq.to_clock %clk_a
  %out_a = seq.firreg %0 clock %1 : i4
  %2 = comb.add %data_in, %c2_i4 : i4
  %3 = seq.to_clock %clk_b
  %out_b = seq.firreg %2 clock %3 : i4
  hw.output %out_a, %out_b : i4, i4
}
```

This benchmark is the first with **two output ports on a single
`hw.output` line** in a single module (as opposed to Step 12's separate
multi-module case), exercising the multi-output-port path of criterion
resolution for the first time. It is also the first generalization
benchmark where a genuine, non-trivial reduction is expected, since
`out_b`'s entire fan-in cone is logically irrelevant to a criterion on
`out_a`.

Criterion: `<out_a, 1>`

### Slice Result

- Criterion correctly resolved to `%out_a`, not confused with `%out_b`,
  confirming multi-output-port resolution works correctly within a
  single module (the Step 12 hierarchy bug was specifically about
  resolving across separate `hw.module`s, not multiple ports within one)
- The entire `clk_b` domain (`%c2_i4`, `%2 = comb.add`, `%3 =
  seq.to_clock %clk_b`, `%out_b = seq.firreg ...`) was correctly
  identified as irrelevant and removed
- Original MLIR operations: 8
- Final retained operations: 4
- Final removable operations: 4
- **Potential reduction: 50.00%**

This is the first generalization benchmark with a genuine, non-trivial
reduction (the three reset benchmarks and the async-reset benchmark all
reduced 0%, since every operation in those minimal designs was relevant
to the criterion).

The reduced module's `out_b` output port is dropped entirely from the
signature (`hw.output %out_a : i4` only). The unused `clk_b` input port
is retained in the signature even though nothing in the reduced body
references it — ports are structurally preserved as boundary
interfaces, consistent with the structural-keep handling already
established for retained clocks in earlier benchmarks; only unused
*operations* are pruned, not unused *input ports*.

### Structural Validation

- CIRCT MLIR validation (`circt-opt`, round-tripped unchanged): PASS
- Miter SSA validation: PASS
- Instance arity: MATCH
- Undefined SSA references: NONE

The generated miter correctly handles the asymmetric output lists
between the original (`out_a`, `out_b`) and reduced (`out_a` only)
modules: `orig_out_b` is bound from the original instance but simply
not included in the comparison, since only the criterion signal is
compared.

### Behavioral Validation

A dedicated testbench was created at
`benchmarks/tb/tb_miter_multi_clock_test.sv`, driving `clk_a` (10ns
period) and `clk_b` (7ns period) at deliberately incommensurate
frequencies, so `clk_b`'s edges fall at arbitrary, unrelated points
relative to `clk_a`'s — stress-testing that `out_a`'s correctness does
not depend on `clk_b`'s behavior at all.

**Testbench-race finding:** the first run of this testbench, sampling
`match` immediately after `@(posedge clk_a)` with no settling delay
(the same pattern used in Steps 10, 11, and 13), reported a mismatch at
cycle 0 (`orig_out_a=x redu_out_a=x`). This is not a slicing-tool defect:
`out_a` has no reset in this design, so before the first clock edge it
is genuinely `X` in simulation, and sampling in the same delta-cycle as
the edge reads the pre-update (`X`) value before the nonblocking
assignment retires. In the reset-based benchmarks (Steps 10, 11, 13)
this same sampling race was harmless, because original and reduced are
identical replicas racing identically, so even a stale sample compares
equal; here, at cycle 0 specifically, there is no prior defined value
for the race to be stale *with* — it is true `X`, and `X == X`
evaluates to `X`, which correctly fails a `!== 1'b1` check. Adding a
`#1` settling delay after `@(posedge clk_a)` before sampling resolved
this. This is the first empirical manifestation of the testbench
sampling-race class that was flagged theoretically earlier in this
project; the fix (settle before sampling) should be applied to new
testbenches going forward, particularly for any future no-reset design.

After the fix, result: PASS - reduced module matched original on every
cycle (20 cycles checked).

### Conclusion

**Confirmed:** disjoint clock domains are correctly isolated by the
current slicer. The benchmark contains two independent register cones
driven by different clocks. For the criterion `<out_a, 1>`, the
backward slice remains entirely within the `clk_a` dependency cone and
removes the independent `clk_b` cone. This demonstrates that disjoint
clock domains are structurally isolated correctly, with CIRCT-validated
and simulation-validated correctness of the result, and is the first
generalization benchmark to demonstrate a genuine (non-zero) reduction.

**Not tested by this benchmark:** a dependency chain that crosses from
one clock domain into another. `backward_slice`'s traversal never
visited `clk_b`'s register at all in this experiment — not because the
tool reasoned about clock domains, but because there is no dependency
edge whatsoever between the two disjoint register cones. The global
`cycle` index in this trace only ever meant "cycle N of `out_a`,
clocked by `clk_a`," because that was the only register the traversal
ever reached. Clock signals themselves (`seq.to_clock`) are not
cycle-indexed at all in this tool — they are handled as `STRUCTURAL
KEEP`, outside the temporal (`TEMPORAL SEMANTIC SLICE`) domain entirely.

**Open question:** whether the current single global cycle index
(`source_cycle = current_cycle + offset` in `backward_slice`) has a
coherent interpretation when a backward slice must traverse a
dependency edge from a register clocked by one clock into the
next-state logic of a register clocked by a different clock (e.g. an
unsynchronized clock-domain-crossing path). This benchmark does not
exercise that case, so it is left as an open generalization question —
see Step 15 — rather than a demonstrated defect.

This benchmark closes **Generalization Benchmark #4 — Multiple
*disjoint* clock domains**. Cross-clock-domain dependency chains remain
a separate, open item, addressed next in Step 15.

## Step 15 — Cross-Clock-Domain Dependency Chain (Open Question from Step 14, Now Settled)

### Motivation

Step 14 confirmed that *disjoint* clock domains are correctly isolated,
but explicitly left open whether the slicer's single global `cycle`
index has a coherent interpretation when a backward slice must
traverse a dependency edge *from* a register clocked by one clock
*into* the next-state logic of a register clocked by a different
clock. This step builds that case directly and inspects the trace.

### Benchmark

`benchmarks/rtl/cdc_chain_test.sv` — deliberately unsynchronized
clock-domain-crossing chain, with no synchronizer:

```systemverilog
module cdc_chain_test (
    input  logic       clk_a,
    input  logic       clk_b,
    input  logic [3:0] data_in,
    output logic [3:0] output_value
);
    logic [3:0] reg_b;
    logic [3:0] next_a;
    logic [3:0] reg_a;

    always_ff @(posedge clk_b)
        reg_b <= data_in + 4'd1;

    assign next_a = reg_b + 4'd1;

    always_ff @(posedge clk_a)
        reg_a <= next_a;

    assign output_value = reg_a;
endmodule
```

Converted via `circt-verilog` to:

```mlir
hw.module @cdc_chain_test(in %clk_a : i1, in %clk_b : i1, in %data_in : i4, out output_value : i4) {
  %c1_i4 = hw.constant 1 : i4
  %0 = comb.add %data_in, %c1_i4 : i4
  %1 = seq.to_clock %clk_b
  %reg_b = seq.firreg %0 clock %1 : i4
  %2 = comb.add %reg_b, %c1_i4 : i4
  %3 = seq.to_clock %clk_a
  %reg_a = seq.firreg %2 clock %3 : i4
  hw.output %reg_a : i4
}
```

`reg_b` (clocked by `clk_b`) feeds `reg_a` (clocked by `clk_a`)
directly through combinational logic, with no synchronizer — the
dependency chain crosses the clock boundary.

### Experiment 1 — default minimum cycle (0)

Criterion `<output_value, 1>`, default `--min-cycle 0`:

```
Visiting %reg_a at cycle 1
Visiting %2 at cycle 0
Visiting %c1_i4 at cycle 0
Visiting %reg_b at cycle 0
```

The traversal reached `%reg_b@0` but went no further, because
`%reg_b`'s own next-state dependency (`%0`) lives at cycle -1, which is
below the configured `--min-cycle 0` floor. Final retained operations:
6 of 7; removed: `%0 = comb.add %data_in, %c1_i4` (the operation
computing `reg_b`'s own next value). Potential reduction: 14.29%. This
by itself only shows the boundary was reached, not whether the index
crossing it is coherent.

### Experiment 2 — minimum cycle -1

Same criterion, `--min-cycle -1`:

```
Visiting %reg_a at cycle 1
Visiting %2 at cycle 0
Visiting %c1_i4 at cycle 0
Visiting %reg_b at cycle 0
Visiting %0 at cycle -1
Visiting %c1_i4 at cycle -1
Visiting %data_in at cycle -1
```

The traversal now continues straight through `%reg_b@0` into its own
`clk_b`-side next-state dependency at `%0@-1` and `%data_in@-1`, using
the same shared integer counter throughout. Final retained operations:
7 of 7 (0% reduction — correctly, since nothing here is prunable).

### Finding

**Confirmed:** the implementation's `cycle` index is, mechanically, a
*register-hop-depth* counter (`source_cycle = current_cycle + offset`,
decremented once per register crossing walked backward), not a
clock-aware physical-edge index. In every single-clock benchmark validated
so far (Steps 10–14), hop-depth and physical clock-edge index coincide,
because there is only one clock to hop across — so "cycle N" has
always meant both things at once, with no way to tell they were
distinct concepts. This benchmark is the first to force them apart:
`%reg_b` (an edge of `clk_b`) and `%reg_a` (an edge of `clk_a`) are
assigned adjacent integer cycle labels (0 and 1) with nothing in the
tool tracking that these refer to two different, physically unrelated
clocks — confirmed directly in Step 14's own benchmark to run at
incommensurate periods (10ns vs. 7ns) with no fixed phase relationship.

**What this does not show:** it does not demonstrate an incorrect
keep/remove decision in this benchmark. The full retained set (`%0`
through `%reg_a`, when `--min-cycle` is low enough to reach it) is
exactly the correct, necessary and sufficient set for computing
`output_value` in real hardware — nothing is wrongly pruned or wrongly
kept here. Whether a cross-domain numerical-label collision could
cause an actually wrong decision in a more complex topology (e.g. two
differently-clocked sources converging into one mux, where both
branches are mislabeled with the same cycle number by coincidence)
remains a separate, still-open question that this benchmark does not
construct or answer.

### Tooling note surfaced during this experiment

Running this experiment exposed a second, independent issue: the
`experiments/<name>_cycle<N>/` output directory is derived solely from
`--output`/`--cycle` and ignores `--reduced`, so this benchmark's run
wrote its `validation.txt`/`reduced.sv` into
`experiments/output_value_cycle1/` — the same folder already used by
Steps 12 and 13, which also criterion-name `output_value`. This is a
tooling/reproducibility defect, not a slicing-semantics finding; full
details and a backup of the pre-overwrite state are recorded in
`docs/REPRODUCIBILITY.md` §10.

### Conclusion

**Generalization Benchmark #5 — Cross-clock-domain dependency chains**
is closed as a *documented, confirmed limitation* of the temporal
model, not a bug in the sense of a demonstrated wrong output: the
tool's cycle index conflates register-hop depth with physical
clock-edge index, a distinction invisible in every single-clock design
but real once multiple independent clocks are chained together without
a synchronizer. A clock-domain-aware temporal model (tagging each cycle
label with the clock it belongs to, rather than a single shared
integer) is future work, in the same spirit as the hierarchy redesign
documented in `docs/LIMITATIONS.md`.

## Step 16 — Finite State Machine Generalization

### Benchmark

`benchmarks/rtl/fsm_test.sv`: a 3-state FSM (`IDLE → RUN → DONE →
IDLE`) with synchronous reset, written as an `always_ff` block with a
`case` statement on `state`. Converted to real CIRCT MLIR via
`circt-verilog`:

```mlir
hw.module @fsm_test(in %clk : i1, in %rst : i1, in %start : i1, out state : i2) {
  %true = hw.constant true
  %c1_i2 = hw.constant 1 : i2
  %c0_i2 = hw.constant 0 : i2
  %false = hw.constant false
  %0 = comb.icmp ceq %state, %c0_i2 : i2
  %1 = comb.concat %false, %start : i1, i1
  %2 = comb.icmp ceq %state, %c1_i2 : i2
  %3 = comb.concat %2, %false : i1, i1
  %4 = comb.xor %rst, %true : i1
  %5 = comb.or %0, %rst : i1
  %6 = comb.mux %5, %c0_i2, %3 : i2
  %7 = comb.and %0, %4 : i1
  %8 = comb.mux %7, %1, %6 : i2
  %9 = seq.to_clock %clk
  %state = seq.firreg %8 clock %9 : i2
  hw.output %state : i2
}
```

Notably, `circt-verilog` folded the synchronous reset entirely into
ordinary combinational mux/compare/boolean logic feeding `%8`, rather
than using `seq.firreg`'s native `reset` clause — unlike Steps 10, 11,
and 13. This exercises the *generic* `comb.*` → DATA handling path
(covering `comb.icmp`, `comb.concat`, `comb.xor`, `comb.and`,
`comb.or`, `comb.mux`, none of which needed special-casing) rather than
the dedicated reset-dependency code added in Step 10, and is the first
benchmark with a self-referential register (`state` feeds its own
next-value computation through several intervening combinational
operations).

Criterion: `<state, 3>`, `--min-cycle 0`

### Slice Result

The traversal correctly unrolled the self-referential dependency three
times, revisiting the full `%0`–`%8` combinational cloud at cycles 0,
1, and 2, each time correctly computing `source_cycle = current_cycle - 1`
through the `seq.firreg` STATE edge:

- Original MLIR operations: 15
- Final retained operations: 15
- Final removable operations: 0
- **Potential reduction: 0.00%**

This 0% result is structurally correct, not a weak result: this FSM has
a single flat `comb.mux` cascade that computes `state`'s entire next
value every cycle, with no independent sub-logic that is irrelevant to
*any* depth of a `<state, N>` criterion — unlike Step 14's
`multi_clock_test`, where `out_b`'s cone was genuinely disconnected
from `out_a`'s. No criterion on `state` alone can show reduction in
this specific design; that is a property of the RTL, not a slicer
limitation. (A design with a second, narrower-dependency output — e.g.
a `busy` signal defined only by `state == RUN` — would be needed to
demonstrate a genuinely reducible FSM benchmark; not built here, noted
as a possible follow-up.)

### Structural Validation

- CIRCT MLIR validation (`circt-opt`, round-tripped unchanged): PASS
- Miter SSA validation: PASS
- Instance arity: MATCH
- Undefined SSA references: NONE

### Behavioral Validation

A dedicated testbench was created at
`benchmarks/tb/tb_miter_fsm_test.sv`. As in Step 14, `state` has no
reset clause on the `seq.firreg` itself (reset is folded into the comb
logic instead), so the same no-reset power-up `X` hazard applies; the
settling-delay fix from Step 14 (`#1` after `@(posedge clk)` before
sampling `match`) was applied from the start this time, avoiding a
repeat of that false failure.

The testbench exercises:

1. reset held through the first two clock edges
2. `start` held asserted, letting the FSM free-run `IDLE → RUN → DONE
   → IDLE → ...`
3. reset re-engaged mid-run (cycle 10) and released (cycle 11)
4. continued free-running operation

Result: PASS - reduced module matched original on every cycle (20
cycles checked).

### Conclusion

The cycle-aware dependency analysis correctly handles a self-referential
register whose next-state is computed through a multi-operation,
multi-type (`comb.icmp`/`concat`/`xor`/`and`/`or`/`mux`) combinational
cloud, unrolling the same operation set correctly across multiple
cycles without any FSM-specific code. This benchmark closes
**Generalization Benchmark #6 — Finite state machines**.

## Step 17 — FSM with Unrelated Logic (Reducible FSM Benchmark)

### Motivation

Step 16 fully validated FSM traversal but showed 0% reduction, because
that FSM's entire `comb.mux` cascade is relevant to any depth of a
`<state, N>` criterion — a property of that specific RTL, not a slicer
limitation. This step adds a second, independent register cone to the
same module and slices only on `state`, to directly test whether the
slicer separates FSM-relevant logic from co-located irrelevant logic
sharing the same clock.

### Benchmark

`benchmarks/rtl/fsm_unrelated_test.sv`: the Step 16 FSM, with an added
unrelated register (`unrelated_out <= extra_in + 1`) on the same clock,
with zero dependency on `state`. Converted via `circt-verilog`:

```mlir
hw.module @fsm_unrelated_test(in %clk : i1, in %rst : i1, in %start : i1, in %extra_in : i4, out state : i2, out unrelated_out : i4) {
  ... (same FSM mux cascade as Step 16, operations %0-%8, %true/%c1_i2/%c0_i2/%false) ...
  %9 = seq.to_clock %clk
  %state = seq.firreg %8 clock %9 : i2
  %10 = comb.add %extra_in, %c1_i4 : i4
  %unrelated_out = seq.firreg %10 clock %9 : i4
  hw.output %state, %unrelated_out : i2, i4
}
```

Note both registers share the same `%9 = seq.to_clock %clk` — this
specifically tests whether a shared structural (clock) dependency is
distinguished correctly from the register's own semantic (STATE)
dependency.

Criterion: `<state, 3>`, `--min-cycle 0`

### Slice Result

- `%10 = comb.add %extra_in, %c1_i4`, `%c1_i4`, and `%unrelated_out =
  seq.firreg %10 clock %9` were all correctly identified as irrelevant
  and removed
- `%9 = seq.to_clock %clk` correctly retained as `STRUCTURAL KEEP`,
  shared by both the kept `%state` register and the removed
  `%unrelated_out` register — confirming a structural (clock)
  dependency shared across an irrelevant register cone does not cause
  that cone to be incorrectly retained
- Original MLIR operations: 18
- Final retained operations: 15
- Final removable operations: 3
- **Potential reduction: 16.67%**

The reduced module's `unrelated_out` output port is dropped entirely
from the signature; the unused `extra_in` input port is retained
(same boundary-port-preservation behavior as Steps 14 and elsewhere).

### Structural Validation

- CIRCT MLIR validation (`circt-opt`, round-tripped unchanged): PASS
- Miter SSA validation: PASS
- Instance arity: MATCH
- Undefined SSA references: NONE
- The generated miter correctly handles the asymmetric output lists
  (`orig_unrelated_out` bound but not compared), same pattern as Step 14

### Behavioral Validation

A dedicated testbench was created at
`benchmarks/tb/tb_miter_fsm_unrelated_test.sv`, reusing the Step 16 FSM
stimulus pattern (reset held initially, `start` held asserted to free-
run the FSM, reset re-engaged mid-run at cycle 10/11, settling delay
applied from the start) plus an independently varying `extra_in` to
confirm the unrelated logic running in the original module does not
interfere with the criterion signal.

Result: PASS - reduced module matched original on every cycle (20
cycles checked).

### Tooling note

This run's criterion (`state` at cycle 3) collided with Step 16's in
`experiments/state_cycle3/`, per the known directory-naming caveat in
`docs/REPRODUCIBILITY.md` §10. No new information was lost: Step 16's
full console output is already captured above.

### Conclusion

The cycle-aware dependency analysis correctly separates FSM-relevant
logic from co-located, same-clock, structurally-adjacent but
semantically irrelevant logic, producing a genuine, CIRCT-validated and
simulation-validated 16.67% reduction while preserving full FSM
correctness. Combined with Step 16, this closes **Generalization
Benchmark #6 — Finite state machines** with both a full-traversal
(0% reduction) and a reducible (16.67% reduction) case documented.

## Step 18 — Pipeline Generalization (Full-Chain Temporal Traversal)

### Benchmark

`benchmarks/rtl/pipeline_test.sv` — a 3-stage synchronous pipeline with
synchronous reset:

```systemverilog
module pipeline_test (
    input  logic       clk,
    input  logic       rst,
    input  logic [3:0] data_in,
    output logic [3:0] output_value
);
    logic [3:0] stage1, stage2, stage3;

    always_ff @(posedge clk) begin
        if (rst) begin
            stage1 <= 4'd0; stage2 <= 4'd0; stage3 <= 4'd0;
        end else begin
            stage1 <= data_in + 4'd1;
            stage2 <= stage1 + 4'd1;
            stage3 <= stage2 + 4'd1;
        end
    end

    assign output_value = stage3;
endmodule
```

Converted via `circt-verilog`. As with Steps 16/17's FSM designs, slang
folds the synchronous reset entirely into `comb.xor`/`comb.mux` logic
feeding each register's `next` operand, rather than using
`seq.firreg`'s native `reset sync` clause — all three registers are
plain (no-reset-keyword) `seq.firreg`s sharing one clock (`%7`) and one
reset-control signal (`%3 = comb.xor %rst, %true`).

Criterion: `<output_value, 3>`, `--min-cycle 0` — chosen specifically to
force a full 3-hop unroll of the register chain back to `data_in`.

### Slice Result

Backward traversal correctly walked three successive STATE-dependency
hops with consistent offset arithmetic at each:

- `stage3@3` → `%6@2` (next-value mux) → `stage2@2`
- `stage2@2` → `%5@1` → `stage1@1`
- `stage1@1` → `%4@0` → `data_in@0`

The shared reset-control chain (`%3`/`%true`/`%rst`) was correctly
re-tracked at every one of the three visited cycles (0, 1, 2), and the
shared clock (`%7`) was correctly placed in `STRUCTURAL KEEP`, never
cycle-indexed.

- Original MLIR operations: 14
- Final retained operations: 14
- Final removable operations: 0
- **Potential reduction: 0.00%**

This is structurally correct, not a tooling gap: every operation is
necessary to compute `output_value` three cycles deep through a clean,
non-branching 3-deep register chain — directly analogous to Step 16's
FSM full-traversal result (0% reduction where no sub-logic is
irrelevant to any depth of the criterion).

### Structural Validation

- CIRCT MLIR validation (`circt-opt`, round-tripped unchanged): PASS
- Miter SSA validation: PASS (3 modules, no undefined SSA references,
  instance arity matches)
- `circt-opt` syntax check on the miter: PASS (unchanged)
- This is a symmetric case: both `orig` and `reduced` instances share
  an identical port signature (`clk`, `rst`, `data_in` -> `output_value`)
  since nothing was removed

### Behavioral Validation

A dedicated testbench was created at `benchmarks/tb/tb_miter_pipeline_test.sv`.
Because this design (unlike Steps 14/16/17) has a genuine synchronous
reset rather than no reset at all, the testbench explicitly holds `rst`
high for 2 clock cycles before releasing it, then drives `data_in`
through a 20-cycle stimulus sequence, sampling `match` with the
Step-14 settling-delay fix (`#1` after the clock edge before checking).

Result: PASS - reduced module matched original on every cycle (20
cycles checked), with the expected 3-cycle pipeline latency visible in
the output trace (e.g. `output=0` through the reset/fill period, then
`output` tracking `data_in` from 3 cycles earlier).

### Conclusion

The cycle-aware dependency analysis correctly performs multi-hop
temporal traversal through a straight-line register chain of depth 3,
with correct offset propagation at every hop and correct re-tracking of
a reset-control signal shared across all three registers. The 0%
reduction result is a property of this RTL (a clean, fully-necessary
pipeline with no prunable sub-logic for a full-depth criterion), not a
limitation of the tool — see Step 19 for a variant engineered to
produce a genuine, non-trivial reduction.

## Step 19 — Pipeline with Unrelated Logic (Reducible Pipeline Benchmark)

Built in direct response to the same pattern that motivated Step 17: a
pipeline-only benchmark with 0% reduction demonstrates correct full
traversal, but does not demonstrate that the tool can *prune* logic
around a pipeline it must otherwise preserve in full.

### Benchmark

`benchmarks/rtl/pipeline_unrelated_test.sv` = Step 18's pipeline plus an
added, same-clock, same-reset, data-independent register:

```systemverilog
module pipeline_unrelated_test (
    input  logic       clk,
    input  logic       rst,
    input  logic [3:0] data_in,
    input  logic [3:0] extra_in,
    output logic [3:0] output_value,
    output logic [3:0] unrelated_out
);
    logic [3:0] stage1, stage2, stage3, unrelated_reg;

    always_ff @(posedge clk) begin
        if (rst) begin
            stage1 <= 4'd0; stage2 <= 4'd0; stage3 <= 4'd0;
            unrelated_reg <= 4'd0;
        end else begin
            stage1        <= data_in + 4'd1;
            stage2        <= stage1 + 4'd1;
            stage3        <= stage2 + 4'd1;
            unrelated_reg <= extra_in + 4'd1;
        end
    end

    assign output_value  = stage3;
    assign unrelated_out = unrelated_reg;
endmodule
```

MLIR: 4 independent `seq.firreg`s (`stage1`, `stage2`, `stage3`,
`unrelated_reg`) sharing one clock (`%9`) and one reset-control signal
(`%4`). `unrelated_reg`'s own cone (`%3 = comb.add %extra_in, %c1_i4`,
`%8 = comb.mux %4, %3, %c0_i4`) has zero data dependency on the
pipeline chain.

Criterion: `<output_value, 3>`, `--min-cycle 0`.

### Slice Result

- The full 3-stage pipeline chain (identical to Step 18's retained set)
  was correctly retained in its entirety
- `unrelated_reg`'s entire cone (`%3`, `%8`, and `unrelated_reg` itself)
  was correctly identified as irrelevant and removed
- The shared clock (`%9`) correctly stayed in `STRUCTURAL KEEP` without
  pulling `unrelated_reg`'s removed cone back in — confirming, as in
  Step 17, that a structural (clock) dependency shared across an
  irrelevant register cone does not cause that cone to be retained
- Original MLIR operations: 17
- Final retained operations: 14
- Final removable operations: 3
- **Potential reduction: 17.65%**

The reduced module's `unrelated_out` output port is dropped entirely
from the signature; the unused `extra_in` input port is retained (same
boundary-port-preservation behavior as Steps 14/17).

### Tooling note

This run's criterion (`output_value` at cycle 3) initially collided
with Step 18's `experiments/output_value_cycle3/` per the known
directory-naming caveat in `docs/REPRODUCIBILITY.md` §10; a unique
`pipeline_unrelated_output_cycle3` experiment directory was used for
`--reduced` to avoid this.

### Structural Validation

- CIRCT MLIR validation (`circt-opt`, round-tripped unchanged): PASS
- Miter SSA validation: PASS (3 modules, no undefined SSA references,
  instance arity matches)
- `circt-opt` syntax check on the miter: PASS (unchanged)
- The generated miter correctly handles the asymmetric output lists
  (original has 2 outputs, reduced has 1; `orig_unrelated_out` bound
  from the instance but excluded from the `match` comparison), same
  pattern as Steps 14 and 17

### Behavioral Validation

A dedicated testbench was created at
`benchmarks/tb/tb_miter_pipeline_unrelated_test.sv`. An initial draft
omitted driving `rst` and `extra_in` entirely (leaving them floating,
which would have produced spurious `X` propagation through the reset
mux for all 20 cycles, analogous in spirit to the Step 14 sampling-race
finding but caused by missing stimulus rather than a sampling race);
this was caught before simulation by inspecting the miter's actual
port list and corrected. The final testbench holds `rst` for 2 clock
cycles before releasing it, drives `data_in` through the same 20-cycle
stimulus sequence as Step 18, and drives `extra_in` independently
(`extra_in = cycle[3:0]`) to confirm it has no bearing on `match`.

Result: PASS - reduced module matched original on every cycle (20
cycles checked), with the same 3-cycle pipeline latency pattern as
Step 18's plain pipeline confirming the retained logic computes
`output_value` identically.

### Conclusion

Combined with Step 18, this closes **Generalization Benchmark #7 —
Pipelines** with both a full-traversal (0% reduction, Step 18) and a
reducible (17.65% reduction, Step 19) case documented, following the
same two-benchmark pattern established for FSMs in Steps 16/17.
