#!/usr/bin/env bash
# Poursuite de la longue map : le vigile y suit à 24 studs ; map courte, 13 studs, L-873, Clément 13/12 (ShortCorridor).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" nav nav-banc/run.sh "ShortCorridor" "$@"
