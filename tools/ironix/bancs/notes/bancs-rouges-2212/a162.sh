#!/usr/bin/env bash
# 25/12 (Cantin) : Codes.NextUpdateAt suit aussi Config/NextZone.NotBefore ; ce banc vérifie la règle du samedi seule : plancher à 0 (a162.pl).
# Le plancher lui-même : banc a245.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a162 a511-banc/autres-bancs/a162/run.sh "" "$@"
