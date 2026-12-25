#!/usr/bin/env bash
# Mutants du banc homerun2512 (mut-court… de scenes2412-banc/mutants.luau) : une règle cassée à la fois, le banc doit rougir.
MUTANTS=1 COURT_SEUL=1 exec bash "$(cd "$(dirname "$0")" && pwd)/../scenes2412-banc/run.sh" "$@"
