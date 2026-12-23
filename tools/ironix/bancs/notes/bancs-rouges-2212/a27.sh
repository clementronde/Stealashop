#!/usr/bin/env bash
# Coup trop loin refusé tout de suite, coups au même instant : d'avant WindowHitSmooth (Cantin 21/12). Allumé : banc vitrecoups.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a27 pc3-lot98-bancs/cantin/a27/run.sh "WindowHitSmooth" "$@"
