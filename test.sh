#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

# Refuse to overwrite or remove an existing directory.
if ! mkdir tmp; then
  echo "Error: tmp already exists or could not be created." >&2
  exit 1
fi
trap 'rm -rf -- tmp' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

g++ basic.cpp -o tmp/basic.out
g++ efficient.cpp -o tmp/efficient.out

validate_output() {
  local input="$1" output="$2" expected_cost="$3"
  python3 - "$input" "$output" "$expected_cost" <<'PY'
import pathlib
import sys

input_path, output_path, expected_cost = sys.argv[1:]
strings = []
for raw_line in pathlib.Path(input_path).read_text().splitlines():
    line = raw_line.strip()
    if not line:
        continue
    if line.isdigit():
        current = strings[-1]
        index = int(line)
        strings[-1] = current[:index + 1] + current + current[index + 1:]
    else:
        strings.append(line)
if len(strings) != 2:
    raise SystemExit(f"expected two input strings, found {len(strings)}")

lines = pathlib.Path(output_path).read_text().splitlines()
if len(lines) != 5:
    raise SystemExit(f"expected 5 output lines, found {len(lines)}")
try:
    reported_cost = int(lines[0])
    float(lines[3])
    float(lines[4])
except ValueError as exc:
    raise SystemExit(f"invalid numeric output: {exc}")

x, y = strings
aligned_x, aligned_y = lines[1:3]
if len(aligned_x) != len(aligned_y):
    raise SystemExit("aligned strings have different lengths")
if any(c not in "ACGT_" for c in aligned_x + aligned_y):
    raise SystemExit("alignment contains characters outside ACGT_")
if any(a == b == "_" for a, b in zip(aligned_x, aligned_y)):
    raise SystemExit("alignment contains a gap opposite another gap")
if aligned_x.replace("_", "") != x or aligned_y.replace("_", "") != y:
    raise SystemExit("alignment strings do not reconstruct X and Y in order")

alpha = {
    "A": {"A": 0, "C": 110, "G": 48, "T": 94},
    "C": {"A": 110, "C": 0, "G": 118, "T": 48},
    "G": {"A": 48, "C": 118, "G": 0, "T": 110},
    "T": {"A": 94, "C": 48, "G": 110, "T": 0},
}
cost = sum(30 if "_" in pair else alpha[pair[0]][pair[1]]
           for pair in zip(aligned_x, aligned_y))
if cost != reported_cost:
    raise SystemExit(f"reported cost {reported_cost} != alignment cost {cost}")
if expected_cost != "-" and reported_cost != int(expected_cost):
    raise SystemExit(f"cost {reported_cost} != official cost {expected_cost}")
PY
}

shopt -s nullglob
inputs=(materials/Datapoints/*.txt)
if (( ${#inputs[@]} == 0 )); then
  echo "Error: no input files found in materials/Datapoints." >&2
  exit 1
fi

mkdir tmp/basic tmp/efficient
status=0
for input in "${inputs[@]}"; do
  name=${input##*/}
  if ! tmp/basic.out "$input" "tmp/basic/$name" ||
     ! tmp/efficient.out "$input" "tmp/efficient/$name"; then
    echo "FAIL $name: program execution failed" >&2
    status=1
    continue
  fi

  # Compare alignment scores (output line 1), not timings.
  mapfile -t basic_lines < "tmp/basic/$name"
  mapfile -t efficient_lines < "tmp/efficient/$name"
  if (( ${#basic_lines[@]} != 5 || ${#efficient_lines[@]} != 5 )); then
    echo "FAIL $name: expected five output lines" >&2
    status=1
    continue
  fi

  if ! validate_output "$input" "tmp/basic/$name" "-" ||
     ! validate_output "$input" "tmp/efficient/$name" "-"; then
    echo "FAIL $name: invalid alignment output" >&2
    status=1
    continue
  fi

  basic_score=${basic_lines[0]}
  efficient_score=${efficient_lines[0]}
  if [[ "$basic_score" == "$efficient_score" ]]; then
    echo "PASS $name: score $basic_score"
  else
    echo "FAIL $name: basic score $basic_score; efficient score $efficient_score"
    status=1
  fi
done

# Also check each official sample against its provided optimal cost.
for i in {1..5}; do
  input="materials/SampleTestCases/input$i.txt"
  expected="$(head -n 1 "materials/SampleTestCases/output$i.txt")"
  if ! tmp/basic.out "$input" "tmp/basic/sample$i.txt" ||
     ! tmp/efficient.out "$input" "tmp/efficient/sample$i.txt"; then
    echo "FAIL sample$i: program execution failed" >&2
    status=1
    continue
  fi
  if ! validate_output "$input" "tmp/basic/sample$i.txt" "$expected" ||
     ! validate_output "$input" "tmp/efficient/sample$i.txt" "$expected"; then
    echo "FAIL sample$i: invalid output" >&2
    status=1
    continue
  fi
  echo "PASS sample$i: both alignments valid; cost $expected"
done

exit "$status"
