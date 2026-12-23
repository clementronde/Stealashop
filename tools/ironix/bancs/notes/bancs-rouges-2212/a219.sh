#!/usr/bin/env bash
# F2 à F4 : revenu qui vole à la pose, retiré par PlaceIncomeFlyOff (Clément, 14/12). Allumé : banc tutov5.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a219 f102-bancs/a219/run.sh "PlaceIncomeFlyOff" "$@"
