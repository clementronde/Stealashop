#!/usr/bin/env bash
# Clés du journal admin d'avant RtbfKeysFix (droit à l'effacement, audit 15/12, 4507bd6f : la ligne d'un admin va dans sa clé User_<UserId>). Allumé : bancs rtbf, adminjournal.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" adminprod adminprod-banc/run.sh "RtbfKeysFix" "$@"
