#!/usr/bin/env bash
# couloir : 2e étape de la partie 2 (comme storespeed-banc/etape2.sh) : correctifs a172 et a158 du banc a36, GuardChaseV2
# coupé (a153), puis le harnais d'ici (harnais.sh).
H="$(cd "$(dirname "$0")" && pwd)"
B="$NOTES_BANCS"
REPO="${1%/src}"
exec bash "$B/a172-banc/corrige.sh" a36 bash "$B/a158-banc/corrige.sh" a36 bash "$B/a153-banc/regle-coupee.sh" "$H/harnais.sh" repo "$REPO"
