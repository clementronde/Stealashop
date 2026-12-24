#!/usr/bin/env bash
# Mutants du banc tutoattente (L-1040) : chaque règle cassée une par une sur une copie du fichier ; le banc doit rougir à chaque fois.
#   bash mutants.sh [racine du dépôt]      SEULS="a b" : ceux-là
MUTANTS=1 exec bash "$(cd "$(dirname "$0")" && pwd)/run.sh" "${1:-/c/StealAShop}"
