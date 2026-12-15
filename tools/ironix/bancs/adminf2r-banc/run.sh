#!/usr/bin/env bash
# Banc adminf2r (L-910 point 8, décision de Cantin du 15/12 : le code s'adapte aux écrans F2R validés de Clément ;
# Features.AdminF2R / AdminF2RDev) : le VRAI AdminController et ses modules Admin/* (PanelV5, PanelV6, PanelV6b, PanelV7,
# TargetBoosts, PanelF2R) sur un faux PlayerGui (faux.luau).
#   F. Écran F2R (construit depuis le SPEC de tools/clement/f2r_ui_admin_pret.luau, la maquette validée : v10 depuis le 15/12, L-918)
#      à côté de l'ancien UI_Admin, jeu DEV, interrupteur allumé : chaque commande de la maquette branchée (clic → bon remote,
#      cibles et listes remplies ; v10 : PLAYERS, ANNOUNCE, RESET confirmé, STOP, MEGA, sondage en cours, onglet choisi), rien de
#      construit dans l'écran. Rouge sur la base be3bf5c3 (écran F2R jamais lu) et sur 1ded7205 (v10 pas lue : ResetTab…).
#   A. Ancien écran seul, interrupteur allumé : le panneau d'avant (cible, GIVE, mutation, reset, replis).
#   C. Coupé (copie de src, AdminF2R et AdminF2RDev à false) : ancien écran comme avant, écran F2R à côté pas touché.
# Usage : bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc adminf2r"
SCRIPT="$ROOT/tools/clement/f2r_ui_admin_pret.luau"
if [ ! -f "$SCRIPT" ]; then
	echo "$NAME : pas de $SCRIPT : 0 vérification(s), 1 échec(s)"
	exit 1
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
w() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
total=0
fails=0
partie() { # $1 = nom de la partie, $2 = fichier luau
	local out line t f
	out=$("$LUAU" "$(w "$2")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^$NAME $1 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "$NAME $1 : arrêté avant la fin (erreur ci-dessus)"
		fails=$((fails + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	t=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total=$((total + t)); fails=$((fails + f))
}
FILES="shared/Config/Admin.luau shared/Config/AdminAbuse.luau shared/Config/AdminAnnounce.luau shared/Config/AdminTarget.luau
shared/Config/LiveEvents.luau shared/Config/Titles.luau shared/Config/Features.luau shared/Config/DeepFreeze.luau
shared/Contract/Find.luau shared/Format.luau client/Controllers/AdminController.luau client/Controllers/Admin/PanelV5.luau
client/Controllers/Admin/PanelV6.luau client/Controllers/Admin/PanelV6b.luau client/Controllers/Admin/PanelV7.luau
client/Controllers/Admin/TargetBoosts.luau client/Controllers/Admin/PanelF2R.luau"
# Fichier luau : sources de `src` donné (absentes : pas de module), SPEC de la maquette, faux Roblox, réglages, tests.
monter() { # $1 = sortie, $2 = src, $3 = réglages (luau), $4 = fichier de tests
	local f
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "SOURCES = {}"
		for f in $FILES; do
			if [ -f "$2/$f" ]; then
				printf 'SOURCES["src/%s"] = [==========[\n' "$f"
				tr -d '\r' < "$2/$f"
				printf '\n]==========]\n'
			fi
		done
		# SPEC de la maquette, en fonction (évalué après le faux Roblox) : SPEC_FN().
		awk '/^local SPEC = \{/{f=1} f{print} f&&/^\}$/{exit}' "$SCRIPT" | tr -d '\r' | sed '1s/^local SPEC = {/function SPEC_FN() return {/; $s/^}$/} end/'
		printf '%s\n' "$3"
		tr -d '\r' < "$H/faux.luau"
		tr -d '\r' < "$H/$4"
	} > "$1"
}
monter "$T/f.luau" "$ROOT/src" "" tests.f2r.luau
partie F "$T/f.luau"
monter "$T/a.luau" "$ROOT/src" "" tests.ancien.luau
partie A "$T/a.luau"
# C : copie de src, interrupteur coupé (arbre d'avant, sans l'interrupteur : src tel quel).
mkdir -p "$T/coupe"
cp -r "$ROOT/src" "$T/coupe/src"
perl -0pi -e 's/^(\s)AdminF2R = true,/$1AdminF2R = false,/m; s/^(\s)AdminF2RDev = true,/$1AdminF2RDev = false,/m' "$T/coupe/src/shared/Config/Features.luau"
if grep -qE "^\sAdminF2R(Dev)? = true," "$T/coupe/src/shared/Config/Features.luau"; then
	echo "$NAME C : AdminF2R pas coupé"
	fails=$((fails + 1))
else
	monter "$T/c.luau" "$T/coupe/src" "WITH_F2R = true" tests.ancien.luau
	partie C "$T/c.luau"
fi
echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]
