#!/usr/bin/env bash
# H2, H4 : une étape du tuto validée joue UI_Tuto_Check de Clément depuis le tuto v4 (L-796, allumé partout le 17/12), un seul son, plus UI_Success. Allumé : banc tutov4. W3 : voir le .pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" sonpass sonpass-banc/run.sh "TutorialV4" "$@"
