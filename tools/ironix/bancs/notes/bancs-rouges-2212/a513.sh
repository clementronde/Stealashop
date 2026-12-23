#!/usr/bin/env bash
# Prix, revenus et poids du début (EarlyPrices, L-977 point 3, Cantin 22/12). Allumé : banc debut2212.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a513 a513-banc/run.sh "EarlyPrices" "$@"
