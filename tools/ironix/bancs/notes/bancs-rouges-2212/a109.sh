#!/usr/bin/env bash
# Chance additive (LuckP3, Cantin 18/12) : le tirage d'avant, par LuckTable. Allumé : banc luckp3.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a109 a453-banc/s/a109.sh "LuckP3" "$@"
