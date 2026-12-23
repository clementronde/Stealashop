#!/usr/bin/env bash
# Objet ramené avec un inventaire plein : rangé quand même, jamais perdu (CarryNeverLost). Allumé : banc carrynotlost.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a535 a535-banc/run.sh "CarryNeverLost" "$@"
