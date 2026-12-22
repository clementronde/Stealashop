#!/usr/bin/env bash
# Le chrono de police d'avant TheftAlertV4 (L-898, validé par Clément 13/12) : « POLICE » puis « 9s » sur deux lignes, au lieu de « POLICE IN 9s ».
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a135 a305-banc/autres-bancs/a135/run.sh "TheftAlertV4" "$@"
