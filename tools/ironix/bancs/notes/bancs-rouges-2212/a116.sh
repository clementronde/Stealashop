#!/usr/bin/env bash
# Vitrine refaite 10 s après la casse et sortie libre (NpcWindowRegen, 14/12 ; StoreReentryFree, Cantin 16/12) : le rideau et la réouverture d'avant. Allumés : bancs vitrepnj, volsimple.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a116 a453-banc/s/a116.sh "NpcWindowRegen StoreReentryFree" "$@"
