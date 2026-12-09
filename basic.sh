#!/usr/bin/env bash
set -euo pipefail

g++ basic.cpp -o basic.out
./basic.out "$1" "$2"

