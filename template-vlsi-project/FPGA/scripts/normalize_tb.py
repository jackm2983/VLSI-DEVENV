#!/usr/bin/env python3
"""
normalizes a testbench file to the tb_<name> convention.
called by vivado_export.tcl with a list of source files it found
living inside vivado_out. does four things per file:
  1. confirms exactly one module declaration exists
  2. renames the module and file to tb_<canonical_name>
  3. inserts a timescale directive if missing
  4. inserts a $dumpfile/$dumpvars block if missing
prints one line per file, OK / WARN / ERROR, and exits 0 always so the
calling tcl script never has to handle a nonzero exit code.
"""

import sys
import os
import re

MODULE_RE = re.compile(r'\bmodule\s+(\w+)')
ENDMODULE_RE = re.compile(r'\bendmodule\b(\s*//\s*(\w+))?')
TIMESCALE_RE = re.compile(r'`timescale')
DUMPFILE_RE = re.compile(r'\$dumpfile')

DEFAULT_TIMESCALE = "`timescale 1ns / 1ps\n\n"


def canonical_name(module_name):
    name = module_name.lower()
    if name.startswith("tb_"):
        name = name[3:]
    return name


def build_dump_block(test_name, module_name):
    return (
        "\n  initial begin\n"
        f'    $dumpfile("{test_name}.vcd");\n'
        f"    $dumpvars(0, {module_name});\n"
        "  end\n\n"
    )


def normalize(src_path, sim_root, claimed):
    with open(src_path, "r") as f:
        content = f.read()

    matches = MODULE_RE.findall(content)
    if len(matches) == 0:
        return f"ERROR: no module declaration in {os.path.basename(src_path)}, not exported"
    if len(matches) > 1:
        return (
            f"ERROR: {os.path.basename(src_path)} declares {len(matches)} modules, "
            "expected 1, not exported. split helpers into their own files"
        )

    old_module_name = matches[0]
    test_name = canonical_name(old_module_name)
    new_module_name = f"tb_{test_name}"
    ext = os.path.splitext(src_path)[1]
    dest_dir = os.path.join(sim_root, new_module_name)
    dest = os.path.join(dest_dir, f"{new_module_name}{ext}")

    # collision guard, only meaningful within a single invocation
    if test_name in claimed and claimed[test_name] != src_path:
        prior = os.path.basename(claimed[test_name])
        return (
            f"ERROR: {os.path.basename(src_path)} and {prior} both normalize to "
            f"'{test_name}', skipping {os.path.basename(src_path)}. rename one"
        )
    claimed[test_name] = src_path

    # mtime guard, refuse to clobber a tracked file that's newer
    if os.path.exists(dest):
        if os.path.getmtime(dest) > os.path.getmtime(src_path):
            return f"WARN: {dest} is newer than the project copy, skipped, check manually"

    # rename module declaration and matching endmodule comment
    if old_module_name != new_module_name:
        content = re.sub(
            rf'\bmodule\s+{re.escape(old_module_name)}\b',
            f'module {new_module_name}',
            content,
            count=1,
        )
        content = re.sub(
            rf'\bendmodule\b(\s*//\s*){re.escape(old_module_name)}\b',
            rf'endmodule\1{new_module_name}',
            content,
        )

    # enforce timescale
    if not TIMESCALE_RE.search(content):
        content = DEFAULT_TIMESCALE + content

    # enforce vcd dump block, inserted right before the final endmodule
    if not DUMPFILE_RE.search(content):
        dump_block = build_dump_block(test_name, new_module_name)
        last_endmodule = content.rfind("endmodule")
        if last_endmodule == -1:
            return f"ERROR: no endmodule found in {os.path.basename(src_path)}, not exported"
        content = content[:last_endmodule] + dump_block + content[last_endmodule:]

    os.makedirs(dest_dir, exist_ok=True)
    with open(dest, "w") as f:
        f.write(content)

    if old_module_name != new_module_name:
        return f"OK: {os.path.basename(src_path)} -> {dest} (module renamed to {new_module_name})"
    return f"OK: {os.path.basename(src_path)} -> {dest}"


def main():
    if len(sys.argv) < 3:
        print("usage: normalize_tb.py <sim_root> <file1> [file2 ...]")
        sys.exit(0)

    sim_root = sys.argv[1]
    files = sys.argv[2:]
    claimed = {}

    for src in files:
        try:
            print(normalize(src, sim_root, claimed))
        except Exception as e:
            print(f"ERROR: {os.path.basename(src)} failed to normalize: {e}")

    sys.exit(0)


if __name__ == "__main__":
    main()