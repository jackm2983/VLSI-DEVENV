#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
asic_root="$(cd "$script_dir/.." && pwd)"
run_dir="$asic_root/runs/recent"

cat <<EOF
puts "OpenROAD launch helper"
if { [file exists "$run_dir/final/odb"] } {
  puts "Using run directory: $run_dir"
} else {
  puts "No OpenROAD run directory found; skipping automatic load"
}
exit
EOF