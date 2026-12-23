#!/usr/bin/env bash
# Vigile à 13 studs au lieu de 24 : map courte, L-873, Clément 13/12 (ShortCorridor) (close.pl).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" close close-banc/run.sh "" "$@"
