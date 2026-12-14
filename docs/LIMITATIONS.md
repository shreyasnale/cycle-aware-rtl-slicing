# Known Limitations — Cycle-Aware RTL Slicing Tool

This document records limitations of the current implementation
(`src/cycle_slicing/cycle_slice_tool_v4_portfix.py`) that were identified
and empirically confirmed during generalization testing, rather than
assumed from reading the code alone. Each limitation below was triggered
by an actual benchmark run, with the exact tool output showing the
failure mode.

## 1. Scope of what is currently validated

The tool has been validated, with real `circt-opt` structural checks and
real Icarus Verilog simulation-based equivalence, against:

- Flat, single-`hw.module` designs only
- Combinational logic (`comb.add`, `comb.mux`, `comb.xor`, `comb.and`,
  `comb.or`, `comb.icmp`, `comb.extract`)
- Sequential registers (`seq.firreg`) with:
  - plain (no-reset) registers
  - `reset sync %rst, %resetval` with a constant reset value
  - `reset sync %rst, %resetval` with a reset value computed by
    combinational logic (non-constant)
  - `reset async %rst, %resetval` with a constant reset value
- Clock structural dependencies (`seq.to_clock`)
- Multiple *disjoint* (non-interacting) clock domains within a single
  module — a criterion in one clock's register cone correctly causes
  an unrelated, independently-clocked register cone to be identified
  as irrelevant and removed

Everything below is outside this validated scope. In particular, a
dependency chain that crosses *between* two differently-clocked
registers (as opposed to two clock domains that never interact) is
validated only in the limited sense described in §5 below: the keep/
remove decision was correct in the one case tested, but the cycle
index's cross-domain labeling is not representationally coherent.

## 2. No multi-module / hierarchy support

### Evidence

Benchmark: `benchmarks/rtl/hierarchy_test.sv`, a trivial two-module
design (`top` instantiating `child`), converted to real CIRCT MLIR via
`circt-verilog`:

```mlir
module {
  hw.module private @child(in %data_in : i4, out result : i4) {
    %c1_i4 = hw.constant 1 : i4
    %0 = comb.add %data_in, %c1_i4 : i4
    hw.output %0 : i4
  }
  hw.module @top(in %data_in : i4, out output_value : i4) {
    %child_inst.result = hw.instance "child_inst" @child(data_in: %data_in: i4) -> (result: i4)
    hw.output %child_inst.result : i4
  }
}
```

Running the slicer with `--output output_value --cycle 0` against this
file produced:

```
CIRCT SSA criterion:
    <%0,0>
```

`%0` is `@child`'s internal value, not `@top`'s `%child_inst.result` —
i.e. the criterion the user actually asked for (`top.output_value`) was
silently resolved to the wrong module's internal signal.

### Root cause

The function responsible for mapping an output port name to its SSA
value uses single-match `re.search` against the whole file text, with
no awareness of module boundaries and no check that the found output's
name matches the requested `--output` argument:

```python
module_match = re.search(..., text)      # first hw.module in the file
...
output_match = re.search(
    r"hw\.output\s+(.*?)\s*:",
    text
)                                          # first hw.output in the file
```

Because `@child` is textually defined before `@top` in the generated
file, both searches return `@child`'s declaration and output line.
`--output output_value` is never actually matched against anything —
the function assumes exactly one `hw.module` and exactly one
`hw.output` per file, and this assumption holds, by coincidence, for
every single-module benchmark validated so far.

### Compounding issue: dotted instance-result names

CIRCT's standard naming convention for a destructured `hw.instance`
result is `%<instancename>.<resultname>` (e.g. `%child_inst.result`).
Every identifier regex in the tool uses `[\w-]+`, which does not match
a literal `.`:

```python
re.match(r"%[\w-]+\s*=", stripped)                        # read_mlir_operations
re.match(r"(%[\w-]+)\s*=\s*([\w.]+)\s+(.*)", line)         # build_dependencies
re.match(r"(%[\w-]+)\s*=", operation)                      # get_result_ssa
```

Against `%child_inst.result = hw.instance ...`, each of these regexes
matches only `%child_inst` and then fails to find `=` at the following
character (`.`), so the whole line fails to match. The `hw.instance`
operation is therefore never added to `operations` or `dependencies` —
it is invisible to the tool, independent of the criterion-resolution
bug above.

## 3. Underlying limitation: closed allowlist of operation kinds

The two functions that drive the entire dependency graph,
`get_dependency_type` and `get_offset`, only recognize three cases:

```python
if operation == "seq.firreg": ...
if operation.startswith("comb."): ...
if operation == "seq.to_clock": ...
return None   # everything else
```

When `get_offset` returns `None`, `build_dependencies` skips the line
entirely (`if offset is None: continue`) — the defining operation is
never even entered into the dependency dictionary, with no warning or
error. `hw.instance` is one concrete instance of this gap, but the same
mechanism would silently exclude any other dialect's operations too:
array ops (`hw.array_get`, `hw.array_create`), struct ops
(`hw.struct_extract`), memory ops (`seq.hlmem`, `seq.read`, `seq.write`),
bitcasts (`hw.bitcast`), and any `sv.*` operation. None of these have
been tested, but the failure mode would be the same as `hw.instance`'s:
silent omission rather than an explicit error.

## 4. Regex-based textual parsing, not a real MLIR parser

The tool parses MLIR as plain text, one line per operation, using
hand-written regular expressions rather than CIRCT's own C++/Python
MLIR APIs. This works for the canonical one-operation-per-line output
of `circt-opt`'s default pretty-printer, which is what every benchmark
in this thesis has used. It is not robust to:

- MLIR's generic operation syntax (`"dialect.op"(...) : (...) -> (...)`)
- an operation's textual representation wrapping across multiple lines
  (possible for operations with many operands or long type signatures)
- nested regions/blocks beyond a single flat module body

This has not caused a failure in any benchmark so far, because
`circt-opt`'s default printer has consistently produced one-line,
pretty-printed operations for everything tested. It is a structural
fragility rather than a confirmed bug.

## 5. Cross-clock-domain dependency chains: cycle index conflates two concepts

### Evidence

Benchmark: `benchmarks/rtl/cdc_chain_test.sv` — a register clocked by
`clk_b` feeding, via plain combinational logic with no synchronizer,
directly into the next-state input of a register clocked by `clk_a`:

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

Running the slicer with `--output output_value --cycle 1 --min-cycle -1`
produced this trace:

```
Visiting %reg_a at cycle 1
Visiting %2 at cycle 0
Visiting %c1_i4 at cycle 0
Visiting %reg_b at cycle 0
Visiting %0 at cycle -1
Visiting %c1_i4 at cycle -1
Visiting %data_in at cycle -1
```

The traversal crosses directly from `%reg_a` (an edge of `clk_a`)
through `%reg_b` (an edge of `clk_b`) using the same shared integer
`cycle` counter, with adjacent labels (1, 0, -1) and no indication that
`reg_a` and `reg_b` belong to two different, physically unrelated
clocks. This is confirmed to be a real risk, not a hypothetical one:
the project's own multi-clock-domain benchmark
(`benchmarks/rtl/multi_clock_test.sv`) deliberately runs its two clocks
at incommensurate periods (10ns and 7ns) with no fixed phase
relationship.

### Root cause

`backward_slice` computes `source_cycle = current_cycle + offset` using
a single, flat integer per SSA value, with no concept of which clock a
given value's defining register belongs to. This is, in effect, a
*register-hop-depth* counter: it is decremented by one for every
register boundary crossed walking backward, regardless of which clock
that register uses. In every single-clock-domain benchmark validated
so far (the three reset benchmarks, the multi-clock *disjoint*-domain
benchmark), hop-depth and physical clock-edge index coincide exactly,
because there is only one clock to hop across. `cdc_chain_test` is the
first benchmark to force the two concepts apart, by chaining two
differently-clocked registers directly together.

### What this does and does not establish

This does **not** demonstrate an incorrect keep/remove decision in the
tested benchmark: the full retained operation set is exactly the
correct, necessary and sufficient set for computing `output_value` in
real hardware, whether `--min-cycle` is 0 (partial slice, correctly
stopped at the clock boundary) or -1 (full slice, correctly including
everything, since nothing is prunable). The finding is specifically
about the *representational coherence* of the cycle labels themselves:
`reg_b`'s label and `reg_a`'s label are numerically adjacent with no
basis for that adjacency in real time, since the two clocks have no
defined phase or frequency relationship.

Whether a cross-domain numerical-label collision could cause an
actually incorrect decision in a more complex topology — for instance,
a mux whose two inputs come from different clock domains and happen to
receive the same numeric cycle label — is a separate, still-open
question that no benchmark constructed so far answers either way.

## 6. Path to fixing hierarchy support (future work)

Supporting `hw.instance` correctly requires more than a local patch
(contrast with the `seq.firreg reset sync`/`reset async` fix, which was
~20 lines added to an already-correct architecture). A sketch of the
needed design:

```
MLIR file
   |
   v
parse into per-module ModuleInfo records
   |
   +-- @child: inputs, outputs, operations
   +-- @top:   inputs, outputs, operations
   |
   v
resolve hw.instance edges:
   top.input  -> child.input   (instance argument binding)
   child.output -> top.%instname.result  (instance result binding)
   |
   v
hierarchy-aware backward slice
(node identity = (module, signal, cycle), not just (signal, cycle),
 since the same bare name, e.g. %data_in, can exist in more than
 one module)
   |
   v
reconstruct ALL required modules in the reduced output,
not just a single flattened hw.module
```

This has not been implemented. It was deliberately deferred in favor
of completing generalization testing on single-module designs first
(FSM, pipeline, mixed combinational/sequential, multi-register non-chain
topologies), which exercise the existing architecture without requiring
it to change.

## 7. Summary

| Limitation | Confirmed by | Severity |
|---|---|---|
| No multi-module / hierarchy support | `hierarchy_test` benchmark, wrong criterion resolved | High — affects any hierarchical design |
| Dotted instance-result names unparseable | Same benchmark, code inspection | High — compounds the above |
| Closed allowlist of operation kinds | Code inspection (`get_dependency_type`/`get_offset`) | Medium — silent, not just for `hw.instance` |
| Regex-based parsing, not a real MLIR parser | Code inspection | Low (unconfirmed in practice) — structural risk only |
| Cross-clock-domain cycle index conflates hop-depth with physical edge index | `cdc_chain_test` benchmark, direct trace | Medium — confirmed representational gap; no wrong output demonstrated yet |
