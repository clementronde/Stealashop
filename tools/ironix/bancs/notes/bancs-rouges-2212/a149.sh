#!/usr/bin/env bash
# Chrono « POLICE IN 8s » sur une ligne, d'avant TheftAlertV4 (L-898, Clément 13/12 : « POLICE » puis « 9s »). Allumé : banc l898.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a149 f102-bancs/a149/run.sh "TheftAlertV4" "$@"
