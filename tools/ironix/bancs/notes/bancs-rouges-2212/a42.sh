#!/usr/bin/env bash
# Entrée de zone et RUN! au contrat (L-1045, 24/12) : trois éléments facultatifs de plus, nommés un par un (a42.pl).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a42 a158-banc/autres-bancs/a42/run.sh "" "$@"
