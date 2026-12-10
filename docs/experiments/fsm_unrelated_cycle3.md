# FSM and unrelated-cone benchmark — 2026-12-10

## Purpose

Check whether the cycle-aware backward slicer follows a finite-state-machine state dependency across multiple cycles while excluding an independent sequential cone that shares the same clock.

## Inputs

- RTL: `benchmarks/rtl/fsm_unrelated_test.sv`
- CIRCT input: `benchmarks/mlir/fsm_unrelated_test_hw.mlir`
- Criterion: `<state,3>`
- Cycle horizon: 0 through 3

The RTL contains a three-state FSM (IDLE, RUN, DONE) controlled by `rst` and `start`. A separate register computes `extra_in + 1` into `unrelated_out`. The two sequential cones share `clk`, but have no data/control dependency between them.

## Recorded run

Commands executed in the user's Windows development environment:

```powershell
F:\Projects\circt\build\bin\circt-verilog.exe benchmarks\rtl\fsm_unrelated_test.sv -o benchmarks\mlir\fsm_unrelated_test_hw.mlir
F:\Projects\circt\build\bin\circt-opt.exe benchmarks\mlir\fsm_unrelated_test_hw.mlir
python src\cycle_slicing\cycle_slice_tool_v4_portfix.py --mlir benchmarks\mlir\fsm_unrelated_test_hw.mlir --output state --cycle 3 --min-cycle 0 --reduced experiments\fsm_unrelated_state_cycle3.mlir
```

The user-provided console transcript records successful RTL-to-MLIR conversion, successful `circt-opt` parsing/printing, and the slicer result below. The slicer reports:

| Metric | Result |
|---|---:|
| Original MLIR operations | 18 |
| Temporal slice nodes | 49 |
| Unique relevant SSA values | 16 |
| Relevant MLIR operations | 14 |
| Structural dependencies | 1 |
| Final retained operations | 15 |
| Final removable operations | 3 |
| Potential operation-count reduction | 16.67% |

The semantic keep set contains the FSM logic, including state comparisons, mux/control logic, reset, start, and state. The structural keep set contains `seq.to_clock` (`%9`). The remove set contains the unrelated constant `%c1_i4`, addition `%10`, and register `%unrelated_out`.

The transcript records:

- CIRCT MLIR validation: PASS
- SystemVerilog generation: PASS
- Reduced MLIR written to `experiments/fsm_unrelated_state_cycle3.mlir`
- Reduced SystemVerilog written to `experiments/state_cycle3/reduced.sv`

## Interpretation and limits

This is evidence that, for this specific CIRCT lowering and criterion, the traversal retained the FSM dependency cone and removed an independent sequential cone despite the shared clock. The reported 16.67% is an MLIR operation-count reduction, not an area, power, timing, or PPA measurement.

The evidence is based on the console transcript supplied during the work session. The commands were not rerun in the GitHub automation environment. The reduced MLIR and generated SystemVerilog were not included in this commit because their exact file contents were not available for independent inspection here. No original-versus-reduced behavioral miter or formal equivalence check was run for this FSM benchmark.

## Next validation

- Add an original-versus-reduced miter and a testbench that exercises reset, start, and all FSM transitions.
- Compare original and reduced state outputs over the same stimulus.
- Test additional FSM encodings and state-output forms before claiming broad FSM generalization.
