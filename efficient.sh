#!/usr/bin/env bash
set -euo pipefail

g++ efficient.cpp -o efficient.out
./efficient.out "$1" "$2"

