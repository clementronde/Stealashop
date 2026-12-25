#!/usr/bin/env bash
# 25/12 (Cantin) : Codes lit Config/NextZone.NotBefore : module ajouté au banc, plancher à 0 pour les samedis, puis le vrai plancher vérifié (a245.pl).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a245 a245-banc/run.sh "" "$@"
