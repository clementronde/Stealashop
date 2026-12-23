#!/usr/bin/env bash
# Durées du verrou d'avant LockPlusFive (Clément précisé par Cantin 14/12 : +5 s). Allumé : banc lockplus5.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a84 f104-bancs/a84/run.sh "LockPlusFive" "$@"
