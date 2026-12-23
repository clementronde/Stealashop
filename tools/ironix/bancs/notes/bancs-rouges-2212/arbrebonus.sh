#!/usr/bin/env bash
# Tuile Box Luck : devenue Luck Pick, le crochetage à acheter dans l'arbre, niveaux en mots sans chiffres (LockpickSkill, L-941, Cantin 16 et 17/12, b89369c0). Allumé : banc crochetarbre.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" arbrebonus arbre-bonus-banc/run.sh "LockpickSkill" "$@"
