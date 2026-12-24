#!/usr/bin/env bash
# Mutants du banc zoneslife : chacun doit rougir (run.sh, mutants.txt).   bash mutants.sh [racine du dépôt]
exec bash "$(cd "$(dirname "$0")" && pwd)/run.sh" "${1:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}" mutants
