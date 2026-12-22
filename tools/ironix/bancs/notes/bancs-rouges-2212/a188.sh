#!/usr/bin/env bash
# La pluie d'objets d'avant le 18/12 : LuckP3 (Cantin 18/12, Luck additive) et ItemRainClientFall (Cantin 18/12, chute jouée chez les clients). Allumés : bancs luckp3 et perf3.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a188 f102-bancs/a188/run.sh "LuckP3 ItemRainClientFall" "$@"
