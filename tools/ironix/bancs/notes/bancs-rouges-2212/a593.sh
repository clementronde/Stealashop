#!/usr/bin/env bash
# Les étiquettes de la chance à l'éclatement ont leur propre fonction, burstBoard (6bddc46d, L-941, 16/12). Voir a593.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a593 a593-banc/run.sh "" "$@"
