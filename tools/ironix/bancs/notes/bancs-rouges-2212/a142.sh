#!/usr/bin/env bash
# Pas de BB_Item sur l'objet tenu : il l'a depuis HeldItemInfo (Cantin 17/12). Allumé : banc tenuinfos.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a142 f102-bancs/a142/run.sh "HeldItemInfo" "$@"
