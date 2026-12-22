#!/usr/bin/env bash
# Alerte de vol d'avant UI-021 v4 (L-898, Clément 13/12, TheftAlertV4 ; allumé : banc l898) ; objet porté cherché dans le personnage, alors qu'il est rangé dans Workspace/CarryVisuals (Cantin 18/12, CarryVisualOutside, 9ed9cd06).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a32 f100-bancs/a32/run.sh "TheftAlertV4 CarryVisualOutside" "$@"
