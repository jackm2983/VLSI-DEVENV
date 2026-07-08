#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
asic_root="$(cd "$script_dir/.." && pwd)"
rtl_dir="$asic_root/rtl"

if [[ ! -d "$rtl_dir" ]]; then
  echo "No rtl directory found at $rtl_dir" >&2
  exit 0
fi

first_sv="$(find "$rtl_dir" -maxdepth 1 \( -name '*.sv' -o -name '*.v' \) | sort | head -n 1 || true)"
if [[ -z "$first_sv" ]]; then
  echo "No RTL source files found under $rtl_dir" >&2
  exit 0
fi

module_name="$(basename "$first_sv")"
module_name="${module_name%.*}"
printf '%s\n' "$module_name"