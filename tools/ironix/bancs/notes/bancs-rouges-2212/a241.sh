#!/usr/bin/env bash
# Comme a116 : fermé pour le joueur qui sort, d'avant NpcWindowRegen (14/12) et StoreReentryFree (Cantin 16/12). Allumés : bancs vitrepnj, volsimple.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a241 a453-banc/s/a241.sh "NpcWindowRegen StoreReentryFree" "$@"
