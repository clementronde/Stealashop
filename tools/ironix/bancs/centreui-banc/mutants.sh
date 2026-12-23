#!/usr/bin/env bash
# Mutants du banc centreui : chacun doit rougir (run.sh, mutant.pl).   bash mutants.sh [racine du dépôt]
exec bash "$(cd "$(dirname "$0")" && pwd)/run.sh" "${1:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}" mutants
