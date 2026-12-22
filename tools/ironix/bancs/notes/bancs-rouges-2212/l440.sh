#!/usr/bin/env bash
# Le trail acheté d'avant AutoEquipFastestTrail (L-935 point 27, Cantin 17/12) : il s'équipe tout seul s'il est le plus rapide.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" l440 l440-banc/run.sh "AutoEquipFastestTrail" "$@"
