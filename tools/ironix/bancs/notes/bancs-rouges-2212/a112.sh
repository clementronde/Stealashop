#!/usr/bin/env bash
# Vitrine de la zone 1 à 15 PV : 5 PV, Clément 14/12 (Zone1WindowHP5), cassée au premier coup du banc (donc aucun chrono à annoncer).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a112 a157-banc/autres-bancs/a112/run.sh "Zone1WindowHP5" "$@"
