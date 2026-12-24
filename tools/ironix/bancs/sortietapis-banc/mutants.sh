#!/usr/bin/env bash
# Mutants du banc sortietapis (voir run.sh) : une règle cassée à la fois, le banc doit rougir.
MUTANTS=1 exec bash "$(cd "$(dirname "$0")" && pwd)/run.sh" "$@"
