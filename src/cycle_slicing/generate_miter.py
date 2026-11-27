"""
generate_miter.py

Builds a self-checking "miter" MLIR module that behaviourally
validates a cycle-bounded reduced module (produced by
cycle_slice_tool_v4_portfix.py) against the original design it was
sliced from.

WHY THIS IS A MEANINGFUL CHECK (not a tautology)
-------------------------------------------------
cycle_slice_tool_v4_portfix.py promotes every SSA value that a kept
operation needs, but whose producing operation was cut by the cycle
bound, into a new boundary *input port* on the reduced module. Those
boundary ports are exactly the internal signals of the ORIGINAL
design that the reduced circuit can no longer compute for itself.

To check the reduced circuit is behaviourally faithful, this script:

  1. Builds an INSTRUMENTED copy of the ORIGINAL module that
     additionally exposes every one of those boundary SSA values as
     extra output ports. No logic changes -- only new hw.output
     operands/ports are added.

  2. Builds a MITER top module that instantiates the instrumented
     original and the reduced module side by side, feeding both the
     SAME primary inputs, and wiring the reduced instance's boundary
     input ports directly to the corresponding debug outputs of the
     live original instance (i.e. the exact true value those cut
     signals held at that same cycle).

  3. Compares the two modules' criterion output every cycle with
     comb.icmp eq, exposing the result as a 1-bit `match` output.

If (and only if) the retained operation graph in the reduced module
is complete and correctly wired, `match` will be 1 on every cycle,
for ANY cycle bound used to build the reduced module. A bug in the
slicing algorithm (wrong dependency offset, a missing retained
operation, a mis-wired boundary port, a wrong SSA substitution, ...)
shows up as a concrete `match == 0` on some cycle in simulation --
this is exactly the class of bug that produced the dangling-SSA
issue fixed in Step 8, and the port-rewiring here is the part of the
tool most likely to carry a similar one.

This is a SIMULATION-based equivalence check: lower miter.mlir with
your CIRCT build, drive it with Icarus Verilog (see the companion
testbench template), and check `match` stays 1. It is not a formal
proof; a --bmc-hint note is printed at the end for the bounded
model-checking alternative (circt-bmc), which needs verification
against your specific CIRCT build's exact invocation.
"""

import argparse
import re


# ============================================================
# PARSING HELPERS
# ============================================================

def read_text(path):
    with open(path, "r") as f:
        return f.read()


def parse_hw_module(text):
    """
    Extract (module_name, ports_text, body_text) from the first
    hw.module found in `text`. Tolerates an outer `module { ... }`
    wrapper (present in the benchmark source files) or no wrapper
    (the reduced files the slicer emits have none) by brace-matching
    rather than assuming a fixed structure.
    """
    name_match = re.search(r"hw\.module\s+@([\w$]+)\s*\(", text)
    if not name_match:
        raise RuntimeError("No hw.module found in input text.")
    module_name = name_match.group(1)

    paren_start = name_match.end() - 1
    depth = 0
    i = paren_start
    while i < len(text):
        if text[i] == "(":
            depth += 1
        elif text[i] == ")":
            depth -= 1
            if depth == 0:
                paren_end = i
                break
        i += 1
    else:
        raise RuntimeError("Unbalanced parens in hw.module port list.")
    ports_text = text[paren_start + 1:paren_end]

    brace_start = text.index("{", paren_end)
    depth = 0
    i = brace_start
    while i < len(text):
        if text[i] == "{":
            depth += 1
        elif text[i] == "}":
            depth -= 1
            if depth == 0:
                brace_end = i
                break
        i += 1
    else:
        raise RuntimeError("Unbalanced braces in hw.module body.")
    body_text = text[brace_start + 1:brace_end]

    return module_name, ports_text, body_text


def parse_ports(ports_text):
    """
    Returns (inputs, outputs):
      inputs  = [(name_with_percent, type), ...]   e.g. ("%clk", "i1")
      outputs = [(bare_name, type), ...]            e.g. ("count", "i4")
    """
    inputs, outputs = [], []
    parts = [p.strip() for p in ports_text.split(",") if p.strip()]
    for part in parts:
        m_in = re.match(r"in\s+(%[\w\-]+)\s*:\s*(.+)", part)
        m_out = re.match(r"out\s+([\w$]+)\s*:\s*(.+)", part)
        if m_in:
            inputs.append((m_in.group(1), m_in.group(2).strip()))
        elif m_out:
            outputs.append((m_out.group(1), m_out.group(2).strip()))
        else:
            raise RuntimeError(f"Unrecognized port spec: {part!r}")
    return inputs, outputs


def parse_hw_output(body_text):
    """Returns (values, types) from the hw.output line in body_text."""
    m = re.search(r"hw\.output\s+(.*?)\s*$", body_text, re.MULTILINE)
    if not m:
        raise RuntimeError("No hw.output found in module body.")
    rhs = m.group(1).strip()
    if ":" in rhs:
        values_part, types_part = rhs.rsplit(":", 1)
    else:
        values_part, types_part = rhs, ""
    values = [v.strip() for v in values_part.split(",") if v.strip()]
    types = [t.strip() for t in types_part.split(",") if t.strip()]
    return values, types


def strip_hw_output(body_text):
    return re.sub(r"^\s*hw\.output\s+.*$", "", body_text, flags=re.MULTILINE)


def sanitize(ssa_name):
    """'%5' -> 'dbg_5', '%reg_b' -> 'dbg_reg_b' (valid bare identifier)."""
    return "dbg_" + re.sub(r"[^0-9A-Za-z_]", "_", ssa_name.lstrip("%"))


# ============================================================
# BUILD INSTRUMENTED ORIGINAL (exposes boundary values as outputs)
# ============================================================

def build_instrumented_original(orig_name, orig_ports_text, orig_body_text, boundary):
    """
    boundary: list of (ssa_name, type) -- the values the reduced
    module needs fed in live.

    Returns (new_module_name, mlir_text, all_output_names, all_output_types)
    where all_output_* include the module's original outputs followed
    by the newly-exposed boundary debug outputs, in hw.output order --
    this order is what the miter must use when binding instance results.
    """
    orig_values, orig_types = parse_hw_output(orig_body_text)

    extra_out_decls = []
    for ssa_name, typ in boundary:
        extra_out_decls.append(f"out {sanitize(ssa_name)} : {typ}")

    all_ports = orig_ports_text.strip()
    if extra_out_decls:
        all_ports = all_ports + ", " + ", ".join(extra_out_decls)

    body_no_output = strip_hw_output(orig_body_text).rstrip("\n ")

    out_values = orig_values + [ssa for ssa, _ in boundary]
    out_types = orig_types + [typ for _, typ in boundary]
    new_output_line = "    hw.output " + ", ".join(out_values) + " : " + ", ".join(out_types)

    new_module_name = orig_name + "_orig"
    text = (
        f"hw.module @{new_module_name}({all_ports}) {{\n"
        f"{body_no_output}\n"
        f"{new_output_line}\n"
        f"}}\n"
    )

    return new_module_name, text, out_values, out_types


# ============================================================
# MAIN GENERATOR
# ============================================================

def generate_miter(original_path, reduced_path, criterion, output_path):
    orig_text = read_text(original_path)
    redu_text = read_text(reduced_path)

    orig_name, orig_ports_text, orig_body_text = parse_hw_module(orig_text)
    redu_name, redu_ports_text, redu_body_text = parse_hw_module(redu_text)

    orig_inputs, orig_outputs = parse_ports(orig_ports_text)
    redu_inputs, redu_outputs = parse_ports(redu_ports_text)

    orig_input_names = {n for n, _ in orig_inputs}
    boundary = [(n, t) for n, t in redu_inputs if n not in orig_input_names]

    orig_output_port_names = [n for n, _ in orig_outputs]  # bare names, hw.output order

    if criterion not in orig_output_port_names:
        raise RuntimeError(f"Criterion '{criterion}' not an output of original module.")
    if criterion not in [n for n, _ in redu_outputs]:
        raise RuntimeError(f"Criterion '{criterion}' not an output of reduced module.")

    criterion_type = dict(orig_outputs)[criterion]

    instrumented_name, instrumented_text, orig_all_out_values, orig_all_out_types = (
        build_instrumented_original(orig_name, orig_ports_text, orig_body_text, boundary)
    )
    all_out_port_names = orig_output_port_names + [sanitize(n) for n, _ in boundary]

    # --------------------------------------------------------
    # SAFE-ALIAS any purely-numeric boundary SSA name (e.g. "%5"),
    # since it is a valid MLIR SSA/block-arg name but NOT a valid
    # bare identifier for the hw.instance named-argument label
    # syntax (labels can't start with a digit). Non-numeric names
    # (e.g. "%reg_a") are left untouched -- they are already safe.
    # --------------------------------------------------------
    def alias_for(ssa_name):
        bare = ssa_name.lstrip("%")
        if bare.isdigit():
            return "%bnd_" + bare
        return ssa_name

    boundary_aliases = {n: alias_for(n) for n, _ in boundary}

    redu_ports_renamed = redu_ports_text
    redu_body_renamed = redu_body_text
    for original_name, alias in boundary_aliases.items():
        if alias == original_name:
            continue
        pattern = re.compile(re.escape(original_name) + r"(?![\w\-])")
        redu_ports_renamed = pattern.sub(alias, redu_ports_renamed)
        redu_body_renamed = pattern.sub(alias, redu_body_renamed)

    reduced_name_new = orig_name + "_reduced"
    reduced_text = (
        f"hw.module @{reduced_name_new}({redu_ports_renamed.strip()}) {{\n"
        f"{redu_body_renamed.strip()}\n"
        f"}}\n"
    )

    # --------------------------------------------------------
    # TOP-LEVEL MITER MODULE
    # --------------------------------------------------------
    miter_ports = ", ".join(f"in {n} : {t}" for n, t in orig_inputs)
    miter_ports += f", out match : i1, out orig_{criterion} : {criterion_type}, out redu_{criterion} : {criterion_type}"

    body_lines = []

    # -- instantiate instrumented original --
    orig_result_names = [f"%orig_{n}" for n in all_out_port_names]
    orig_arg_bindings = ", ".join(f"{n.lstrip('%')}: {n}: {t}" for n, t in orig_inputs)
    orig_result_bindings = ", ".join(f"{n}: {t}" for n, t in zip(all_out_port_names, orig_all_out_types))
    lhs = ", ".join(orig_result_names)
    body_lines.append(
        f'    {lhs} = hw.instance "orig" @{instrumented_name}({orig_arg_bindings}) -> ({orig_result_bindings})'
    )

    orig_result_by_port = dict(zip(all_out_port_names, orig_result_names))

    # -- instantiate reduced --
    redu_arg_parts = []
    for n, t in orig_inputs:
        redu_arg_parts.append(f"{n.lstrip('%')}: {n}: {t}")
    for ssa_name, t in boundary:
        source_val = orig_result_by_port[sanitize(ssa_name)]
        callee_port_name = boundary_aliases[ssa_name].lstrip("%")
        redu_arg_parts.append(f"{callee_port_name}: {source_val}: {t}")
    redu_args = ", ".join(redu_arg_parts)
    body_lines.append(
        f'    %redu_{criterion} = hw.instance "redu" @{reduced_name_new}({redu_args}) -> ({criterion}: {criterion_type})'
    )

    # -- compare --
    body_lines.append(
        f"    %match = comb.icmp eq {orig_result_by_port[criterion]}, %redu_{criterion} : {criterion_type}"
    )
    body_lines.append(
        f"    hw.output %match, {orig_result_by_port[criterion]}, %redu_{criterion} : i1, {criterion_type}, {criterion_type}"
    )

    miter_text = (
        f"hw.module @miter({miter_ports}) {{\n"
        + "\n".join(body_lines)
        + "\n}\n"
    )

    full_text = instrumented_text + "\n" + reduced_text + "\n" + miter_text

    with open(output_path, "w") as f:
        f.write(full_text)

    return full_text


def main():
    parser = argparse.ArgumentParser(description="Generate a behavioural-equivalence miter for a cycle-bounded reduced module.")
    parser.add_argument("--original", required=True)
    parser.add_argument("--reduced", required=True)
    parser.add_argument("--criterion", required=True)
    parser.add_argument("--output", required=True)
    args = parser.parse_args()

    generate_miter(args.original, args.reduced, args.criterion, args.output)

    print("Miter MLIR written to:", args.output)
    print()
    print("Next steps:")
    print(f"  circt-opt {args.output}   # syntactic check")
    print(f"  circt-opt --lower-seq-to-sv {args.output} | circt-opt --export-verilog -o miter.sv")
    print("  then simulate miter.sv with a testbench driving the primary inputs")
    print("  for several cycles and asserting `match` stays 1 (see tb_miter.sv template).")
    print()
    print("BMC alternative (verify invocation against your CIRCT build):")
    print(f"  circt-bmc -b <cycles> --module miter {args.output}")


if __name__ == "__main__":
    main()
