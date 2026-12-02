#!/usr/bin/env bash

set -euo pipefail

root_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
english_source="$root_dir/latex/resume.tex"
chinese_source="$root_dir/latex/resume-zh.tex"
output_dir="$root_dir/static"
build_dir="$(mktemp -d)"
force_build=false

if [[ "${1:-}" == "--force" ]]; then
  force_build=true
elif [[ $# -gt 0 ]]; then
  printf 'Usage: %s [--force]\n' "$0" >&2
  exit 2
fi

trap 'rm -rf "$build_dir"' EXIT

mkdir -p "$output_dir"

if [[ "$force_build" == true || ! -f "$output_dir/resume.pdf" || "$english_source" -nt "$output_dir/resume.pdf" ]]; then
  latexmk \
    -pdf \
    -interaction=nonstopmode \
    -halt-on-error \
    -file-line-error \
    -outdir="$build_dir" \
    "$english_source"
  cp "$build_dir/resume.pdf" "$output_dir/resume.pdf"
  printf 'Generated %s\n' "$output_dir/resume.pdf"
else
  printf 'Unchanged %s\n' "$output_dir/resume.pdf"
fi

if [[ "$force_build" == true || ! -f "$output_dir/resume-zh.pdf" || "$chinese_source" -nt "$output_dir/resume-zh.pdf" ]]; then
  latexmk \
    -xelatex \
    -interaction=nonstopmode \
    -halt-on-error \
    -file-line-error \
    -outdir="$build_dir" \
    "$chinese_source"
  cp "$build_dir/resume-zh.pdf" "$output_dir/resume-zh.pdf"
  printf 'Generated %s\n' "$output_dir/resume-zh.pdf"
else
  printf 'Unchanged %s\n' "$output_dir/resume-zh.pdf"
fi
