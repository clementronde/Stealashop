#!/usr/bin/env bash
# Module PreRoll absent du faux arbre (PreRollWait, Cantin 17/12) ; zones 7 à 12 préparées au contrat, 38f54596, 22/12 (a31.pl).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a31 pc3-lot98-bancs/a31/run.sh "" "$@"
