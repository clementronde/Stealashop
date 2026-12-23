#!/usr/bin/env bash
# Prix d'Offline Time : le niveau 1 passe de 98 M à 10 M $ (prix du début, L-977 point 3, Cantin 22/12). Voir arbrev2.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" arbrev2 arbre-v2-banc/run.sh "" "$@"
