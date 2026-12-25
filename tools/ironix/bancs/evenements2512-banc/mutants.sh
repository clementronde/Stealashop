#!/usr/bin/env bash
# Mutants du banc evenements2512 (voir run.sh) ; ceux de 10 et de 17 sont dans eventtop-banc et tapisneufs-banc.
exec bash "$(cd "$(dirname "$0")" && pwd)/run.sh" "${1:-}" mutants
