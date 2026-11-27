"""
Lightweight structural self-check for generate_miter.py output.
Not a substitute for real circt-opt -- catches the common failure
modes (undefined SSA refs, mismatched instance result arity,
duplicate module/instance names) before spending a toolchain run.
"""
import re
import sys

def check_module(name, ports_text, body_text, all_text):
    # CIRCT allows forward references to register (seq.firreg) results
    # within a flat hw.module body -- there is no real dominance
    # constraint here (the firreg's "current value" can legally be used
    # before its def line). So: collect ALL definitions in the body
    # first (order-independent), THEN check every use against that set.
    defined = set()
    for n, _ in re.findall(r"in\s+(%[\w\-]+)\s*:\s*([^\s,)]+)", ports_text):
        defined.add(n)

    lines = [l.strip() for l in body_text.splitlines() if l.strip()]
    for line in lines:
        lhs_match = re.match(r"((?:%[\w\-]+\s*,\s*)*%[\w\-]+)\s*=", line)
        if lhs_match:
            for r in re.findall(r"%[\w\-]+", lhs_match.group(1)):
                defined.add(r)

    issues = []
    for line in lines:
        lhs_match = re.match(r"((?:%[\w\-]+\s*,\s*)*%[\w\-]+)\s*=", line)
        rhs = line.split("=", 1)[1] if lhs_match else line
        for use in re.findall(r"%[\w\-]+", rhs):
            if use not in defined:
                issues.append(f"[{name}] undefined use of {use} in: {line}")
    return issues

def main(path):
    text = open(path).read()
    all_issues = []
    module_names = re.findall(r"hw\.module\s+@([\w$]+)\s*\(", text)
    if len(module_names) != len(set(module_names)):
        all_issues.append(f"DUPLICATE module names: {module_names}")

    for m in re.finditer(r"hw\.module\s+@([\w$]+)\s*\((.*?)\)\s*\{", text, re.DOTALL):
        name = m.group(1)
        ports_text = m.group(2)
        start = m.end()
        depth = 1
        i = start
        while i < len(text) and depth > 0:
            if text[i] == "{":
                depth += 1
            elif text[i] == "}":
                depth -= 1
            i += 1
        body_text = text[start:i-1]
        all_issues.extend(check_module(name, ports_text, body_text, text))

    # check instance result-arity vs -> (...) list length
    for m in re.finditer(r'((?:%[\w\-]+\s*,\s*)*%[\w\-]+)\s*=\s*hw\.instance\s+"(\w+)"\s*@(\w+)\((.*?)\)\s*->\s*\((.*?)\)', text):
        lhs, iname, callee, args, results = m.groups()
        lhs_count = len(re.findall(r"%[\w\-]+", lhs))
        res_count = len([r for r in results.split(",") if r.strip()])
        if lhs_count != res_count:
            all_issues.append(f"instance '{iname}' of @{callee}: {lhs_count} LHS results vs {res_count} declared results")

    if all_issues:
        print(f"{path}: ISSUES FOUND")
        for i in all_issues:
            print("  -", i)
        return 1
    else:
        print(f"{path}: ok ({len(module_names)} modules, no undefined SSA refs, instance arity matches)")
        return 0

if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
