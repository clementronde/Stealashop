#!/usr/bin/env bash
# La mutation tirée reste sur l'objet : le tirage prend un argument de plus depuis LuckP3 (Cantin 18/12). Voir a512.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a512 a512-banc/run.a584.sh "" "$@"
