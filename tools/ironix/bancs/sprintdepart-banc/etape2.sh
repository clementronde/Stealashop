#!/usr/bin/env bash
# sprintdepart (copie de l795) : 2e étape de run.sh (comme storespeed-banc/etape2.sh) : correctifs a172 et a158 du banc a36, GuardChaseV2 coupé
# (a153), puis le harnais d'ici (harnais.sh).
H="$(cd "$(dirname "$0")" && pwd)"
REPO="${1%/src}"
exec bash "$NOTES/a172-banc/corrige.sh" a36 bash "$NOTES/a158-banc/corrige.sh" a36 bash "$NOTES/a153-banc/regle-coupee.sh" "$H/harnais.sh" repo "$REPO"
