#!/usr/bin/env bash
# Deux contrôleurs plus récents branchés sur button.Activated, admis ligne par ligne (a290.pl) ; le cadeau Robux passe par Motion.Activated depuis le 23/12.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a290 a290-banc/run.sh "" "$@"
