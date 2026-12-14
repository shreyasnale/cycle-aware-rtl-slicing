# Reproducibility Notes

## 1. Existing dependency-graph example

Run from the repository root:

```powershell
python .\src\pdg_from_mlir.py .\examples\simple_mux.mlir .\output\simple_mux.dot
```

If Graphviz is installed:

```powershell
dot -Tpng .\output\simple_mux.dot -o .\output\simple_mux.png
```

The script has no external Python package dependencies according to the current `requirements.txt`. Graph rendering requires the Graphviz `dot` executable.

## 2. Generate hardware IR from SystemVerilog

The project notes record a local Windows installation at `F:\Projects\circt\build\bin`. Adjust all paths for your setup.

For a source file `mixed_test.sv`, a typical frontend invocation from the working notes is:

```powershell
& "F:\Projects\circt\build\bin\circt-verilog.exe" --ir-hw .\mixed_test.sv -o .\mixed_test_hw.mlir
```

Confirm the exact options with your installed binary's `--help`, because CIRCT CLI options may differ by build/version.

## 3. V5 → V6 lowering and export

These commands are transcribed from the working notes and assume `mixed_test_reduced_v5.mlir` already exists:

```powershell
& "F:\Projects\circt\build\bin\circt-opt.exe" .\mixed_test_reduced_v5.mlir --lower-seq-to-sv -o .\mixed_test_reduced_v6_lowered.mlir
& "F:\Projects\circt\build\bin\circt-opt.exe" .\mixed_test_reduced_v6_lowered.mlir --export-verilog -o NUL > .\mixed_test_reduced_v6.sv
```

Inspect the generated SystemVerilog before compiling it. The historical line-extraction command below is brittle and must not be used blindly if the emitted file changes:

```powershell
Get-Content .\mixed_test_reduced_v6.sv |
    Select-Object -Skip 45 -First 41 |
    Set-Content .\mixed_test_reduced_v6_clean.sv
```

Prefer a stable generated module boundary or a checked-in, manually reviewed generated source file instead of relying on fixed line numbers.

## 4. Simulation comparison

The working notes use Icarus Verilog (`iverilog` and `vvp`) with three inputs: original RTL, reduced generated SystemVerilog, and a comparison testbench.

```powershell
iverilog -g2012 -s tb_compare -o .\v6_compare.vvp .\mixed_test.sv .\mixed_test_reduced_v6_clean.sv .\tb_compare.sv
vvp .\v6_compare.vvp
```

Recorded output in the working notes was PASS for the tested sequences. That is simulation evidence only. A reproducible result requires publishing the exact input files, testbench, tool versions, full output log, and the test sequences or stimulus-generation logic.

## 5. Record each experiment

For each result, record:
- Git commit and operating system
- CIRCT/MLIR build version or commit
- Icarus Verilog version
- Input RTL and exact intermediate/final MLIR
- Slicing criterion and temporal horizon
- Exact commands
- Original and retained operation counting rule
- Full stdout/stderr or testbench transcript
- Known limitations and whether the result is manually reviewed, simulated, or formally proven

## 5. Current repository completeness (reviewed 2026-11-30)

The active repository now contains the benchmark inputs for the temporal-chain, mixed-logic, and synchronous-reset cases; the V4 port-fix slicer; the miter generator and SSA checker; the associated testbench sources; and selected reduced-design/validation artifacts.

Available experiment folders:

- experiments/count_cycle1/
- experiments/output_value_cycle3/
- experiments/reset_sync_cycle1/

The saved validation transcripts identify a local CIRCT executable at F:\Projects\circt\build\bin\circt-opt.exe. The slicer source currently hardcodes this machine-specific path in its CIRCT_OPT constant. Update that constant for another machine, or make it a command-line/environment configuration before treating the workflow as portable.

Still missing for full fresh-clone reproducibility:

- Historical V4/V5 analysis scripts and exact reduced-MLIR outputs.
- Generated Step 9 miter MLIR/SystemVerilog files for the temporal-chain and mixed-test sweeps.
- Full captured stdout/stderr and tool-version information for every run.
- A formal-equivalence command and preserved formal result.

## 6. Run the current cycle-aware slicer

The current command-line options are --mlir, --output, --cycle, optional --min-cycle, and optional --reduced.

Example for the temporal-chain benchmark:

    python .\src\cycle_slicing\cycle_slice_tool_v4_portfix.py --mlir .\benchmarks\mlir\temporal_chain_hw.mlir --output output_value --cycle 1

Example for the mixed-test counter:

    python .\src\cycle_slicing\cycle_slice_tool_v4_portfix.py --mlir .\benchmarks\mlir\mixed_test_hw.mlir --output count --cycle 1

The progress log records the Step 8 cycle sweep and its operation counts. The checked-in validation transcripts are available in the corresponding experiment folders. These counts describe MLIR operations, not physical gate count, area, power, or timing.

## 7. Generate and structurally check a miter

The miter generator accepts an original MLIR module, a reduced MLIR module, the output criterion, and an output path:

    python .\src\cycle_slicing\generate_miter.py --original <original.mlir> --reduced <reduced.mlir> --criterion output_value --output <miter.mlir>
    python .\src\cycle_slicing\check_miter_ssa.py <miter.mlir>

The custom checker looks for undefined SSA references, duplicate module names, and instance result-arity mismatches. It is a lightweight structural check, not a replacement for circt-opt.

The Step 9 progress entry records that selected generated miters passed this custom checker. It also explicitly records that the temporal-chain and mixed-test miters had not yet been run through the real CIRCT lowering/export and Icarus simulation flow. Verify the flags supported by the installed CIRCT build before running the next stage.

## 8. Synchronous-reset experiment

The current reset-specific inputs and evidence are:

- MLIR benchmark: benchmarks/mlir/reset_sync_test_hw.mlir
- Testbench: benchmarks/tb/tb_miter_reset_sync_test.sv
- Reduced design and CIRCT validation transcript: experiments/reset_sync_cycle1/

The progress log records CIRCT validation PASS, SystemVerilog generation PASS, miter SSA validation PASS, and a 20-cycle simulation in which the reduced module matched the original on every checked cycle. This is finite-stimulus simulation evidence, not formal equivalence.

The exact temporary generated-miter paths and full command transcript were not committed with this experiment. For a fresh reproduction, regenerate the miter and reduced SystemVerilog, then compile the generated miter module together with the reset testbench using Icarus Verilog. Preserve the exact commands, tool versions, and complete simulator output in the experiment directory.

## 9. Record each future experiment

For every new benchmark or criterion, record:

- Git commit and operating system
- CIRCT/MLIR version or build commit
- Icarus Verilog version, if used
- Input RTL and exact input MLIR
- Slicing criterion and minimum cycle
- Exact commands and output paths
- Original and retained operation-counting rule
- CIRCT validation and SystemVerilog-generation results
- Miter structural-check result
- Simulation stimulus and cycle count, if simulated
- Formal tool, options, assumptions, and result, if formally checked
- Known limitations and any failed cases

Do not label a result formally equivalent unless a formal equivalence run was actually completed and its inputs, assumptions, command, and result are preserved.

## 10. Known tooling caveat: experiment-directory collisions

`cycle_slice_tool_v4_portfix.py` derives its validation/SV-generation
output directory as:

```python
experiment_dir = os.path.join(
    "experiments",
    f"{criterion_output}_cycle{criterion_cycle}"
)
```

This is computed solely from the `--output`/`--cycle` arguments and is
**independent of `--reduced`**, which only redirects where the reduced
MLIR itself is written. Any two runs that share the same criterion
output-port name and cycle number — regardless of which benchmark they
actually belong to — silently write their `validation.txt` and
`reduced.sv` into the same `experiments/<name>_cycle<N>/` folder,
overwriting whatever was there.

Confirmed in practice: `benchmarks/rtl/hierarchy_test.sv` (Step 12),
`benchmarks/rtl/reset_async_test.sv` (Step 13), and
`benchmarks/rtl/cdc_chain_test.sv` (Step 15) all use the output-port
name `output_value` at `--cycle 1`, so all three wrote their
`validation.txt`/`reduced.sv` into `experiments/output_value_cycle1/`.
By the time the Step 15 CDC experiment ran, that folder held a mixed,
internally inconsistent state: `reduced.mlir` from the Step 13 run
(the only file `--reduced` actually redirects) alongside
`validation.txt`/`reduced.sv` from whichever run went last — a snapshot
that does not correspond to any single historical experiment.

This has not corrupted the thesis record itself: each run's full
console output was captured into `THESIS_PROGRESS.md` at the time it
ran, and that transcript is authoritative. But the on-disk
`experiments/<name>_cycle<N>/` folder should not be treated as a
reliable snapshot of a specific past run unless its criterion name is
unique across all benchmarks, or it was backed up immediately after
that run (as done for Step 15 — see
`experiments/cdc_chain_cycle1/artifacts_before_min_minus1/`).

**Workaround until fixed:** use a distinct `--output` port name per
benchmark where possible, or back up `experiments/<name>_cycle<N>/`
immediately after each run before running anything else with the same
name/cycle. **Proper fix (not yet applied):** derive `experiment_dir`
from the same path the user passes via `--reduced` (or an explicit
`--experiment-dir` argument), rather than recomputing it from
`--output`/`--cycle`.

