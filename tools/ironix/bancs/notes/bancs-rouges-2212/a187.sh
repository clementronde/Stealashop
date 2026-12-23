#!/usr/bin/env bash
# task.spawn, task.wait et time() absents du faux Roblox : signal de fin de chargement (ShopHiddenWhileLoading, Cantin 18/12) (a187.pl).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a187 a187-banc/run.sh "" "$@"
