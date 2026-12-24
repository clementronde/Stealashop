#!/usr/bin/env bash
# Mutants du banc vitredefense (voir run.sh et la table MUTANTS de tests.luau) : une règle cassée à la fois, le banc doit rougir.
MUTANTS=1 exec bash "$(cd "$(dirname "$0")" && pwd)/run.sh" "$@"
