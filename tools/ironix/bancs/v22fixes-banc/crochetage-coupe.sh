#!/usr/bin/env bash
# Banc crochetage (dossier des notes) sur une copie de src où UnboxV22Fixes et UnboxV22FixesDev sont coupés (coupe.sh).
# 22/12 : LockpickOnOpen vaut true partout depuis le 17/12 (Cantin, f0cd3ef2) ; le banc pose lui-même ses passes en partant de
# LockpickOnOpen = false, LockpickOnOpenDev = true : remis ainsi sur la copie. PROD allumée : bancs v22fixes et crochetarbre.
# Attente V1 de la passe « dev » corrigée au vol (notes/bancs-rouges-2212/crochetage.pl), une seule fois.
if [ -z "${CROCHETAGE_PATCH:-}" ]; then
	export CROCHETAGE_PATCH=1
	exec bash "$(cd "$(dirname "$0")/.." && pwd)/notes/bancs-rouges-2212/enveloppe.sh" crochetage bancs:v22fixes-banc/crochetage-coupe.sh "" "$@"
fi
export PROD_COUPE="LockpickOnOpen LuckP3"
# LuckP3 (Cantin 18/12 : Luck additive, +1 par réussite) : les passes « PROD » prouvent la série d'avant (+1,5), la passe « dev »
# (LuckP3Dev) la série additive. LuckRecalLockpick (Cantin 17/12, 58fddcf9 : à 4/4 sans boost, le tirage d'avant le crochetage) :
# coupé, T1 compare les parts à ×1 et ×7. Allumés : bancs crochetarbre (tests.rayon), luckp3 et luckrecal.
export COUPE_PLUS="LuckRecalLockpick"
exec bash "$(cd "$(dirname "$0")" && pwd)/coupe.sh" crochetage-banc/run.sh "$@"
