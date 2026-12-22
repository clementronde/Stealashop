#!/usr/bin/env bash
# Vitrine de la zone 1 à 15 PV : 5 PV, Clément 14/12 (Zone1WindowHP5).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" unevitrine unevitrine-banc/run.sh "Zone1WindowHP5" "$@"
