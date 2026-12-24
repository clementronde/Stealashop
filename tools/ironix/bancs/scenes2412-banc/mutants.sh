#!/usr/bin/env bash
# Mutants du banc scenes2412 (mutants.luau) : une règle cassée à la fois dans le vrai code, le banc doit rougir.
MUTANTS=1 exec bash "$(cd "$(dirname "$0")" && pwd)/run.sh" "$@"
