#!/usr/bin/env bash
# B2a : argent qui vole à l'encaissement hors ligne, retiré par HudFixes1612 (L-935 point 10, Clément 16/12). Pose : voir a524.pl. ROUGE tant que l'éclat blanc et les étoiles de la pose manquent (vrai défaut, agents-rapport/rouges-e-2312.md).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a524 a524-banc/run.sh "HudFixes1612" "$@"
