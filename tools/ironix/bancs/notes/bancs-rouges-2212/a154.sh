#!/usr/bin/env bash
# Les deux sons d'avant L-1057 (Heist_Escape seul depuis, vu par momentsons2512) : MomentSounds coupé.
# Quinze remotes ajoutés à la fin de Net/Definitions depuis le 17/12 (a154.pl, commits nommés).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a154 lot3-bancs/a154.sh "MomentSounds" "$@"
