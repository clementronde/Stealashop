#!/usr/bin/env bash
# Banc crochetarbre (L-941, Cantin 16/12, lot L : crochetage de l'ouverture dans l'arbre de compétences, à la place de la
# tuile Box Luck ; Features.LockpickSkill / LockpickSkillDev ; Config/Lockpick.OnOpen.SkillWindows). Passes :
#   regle-on, regle-prodon, regle-prod, regle-off  (tests.regle.luau, faux arbre du banc crochetage + SkillTree, OpenLuck,
#        SkillTreeReadable, vrai Reveal/OpenPick) : tuile (nom, prix, icône, textes), SkillFactor sans effet, largeurs par
#        niveau, demi-zones envoyées, niveau lu côté serveur, rien d'écrit ; on = jeu DEV, prodon = jeu hors DEV
#        (allumés), prod = hors DEV où LockpickSkill = false, off = les deux à false (éteints : Box Luck et crochetage comme avant), sanspick =
#        copie où LockpickOnOpenDev = false (tuile Lock Pick, crochetage coupé : Box Luck ×1,1 à ×1,5 comme avant).
#   rayon : niveau0, niveau1, niveau5, tuto, coupe, sanspick (tests.rayon.luau, vrais StoreHeistService et Reveal/OpenPick sur le
#        harnais gelé du banc a453, comme crochetage-banc) : niveau 0 sans roue, niveaux 1 et 5 avec leurs zones, tuto sans
#        série, coupé (copie) = série pour tous aux zones d'avant ; profil et attribut Skill_BoxLuck jamais écrits.
# Rouge sur la base f40d9b7e (ni LockpickSkill, ni SkillWindows, ni OpenPick.Allowed).
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
shift || true
PASSES="${*:-regle-on regle-prodon regle-prod regle-off regle-sanspick niveau0 niveau1 niveau5 tuto coupe sanspick}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="${NOTES_BANCS:-$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
CROCHET="$NOTES/crochetage-banc"
A453="$NOTES/a453-banc"
LABEL="banc crochetarbre (crochetage dans l'arbre à la place de Box Luck, L-941)"
total=0
failed=0
TMP="${KEEP_TMP:-$(mktemp -d)}"; mkdir -p "$TMP"; [ -z "${KEEP_TMP:-}" ] && trap 'rm -rf "$TMP"' EXIT
F="$ROOT/src/shared/Config/Features.luau"
if ! grep -qE "^	LockpickSkill = true," "$F" || ! grep -qE "^	LockpickSkillDev = true," "$F"; then
	echo "ÉCHEC : interrupteurs LockpickSkill = true (alignement du 17/12 tard ; avant : false) / LockpickSkillDev = true absents de Config/Features"
	echo "$LABEL : 1 vérification(s), 1 échec(s)"
	exit 1
fi
# Alignement du 17/12 tard (copie d'avant : run.sh.avant-alignement) : les coupes remettent X ET XDev à false.
# Copie de src où LockpickSkill et LockpickSkillDev = false (passes regle-off et coupe ; modèle vitreferme-banc/coupe.sh).
COUPE="$TMP/src-off"
cp -r "$ROOT/src" "$COUPE"
perl -pi -e 's/^(\t)LockpickSkill(Dev)? = true,/${1}LockpickSkill${2} = false,/' "$COUPE/shared/Config/Features.luau"
[ "$(grep -cE "^	LockpickSkill(Dev)? = false," "$COUPE/shared/Config/Features.luau")" = "2" ] || { echo "ÉCHEC : copie coupée, LockpickSkillDev introuvable"; failed=$((failed + 1)); }
# 22/12 : copie où LockpickSkill seul = false (passe regle-prod : jeu hors DEV éteint ; regle-prodon : fichier, allumé).
PRODCOUPE="$TMP/src-prod"
cp -r "$ROOT/src" "$PRODCOUPE"
perl -pi -e 's/^(\t)LockpickSkill = true,/${1}LockpickSkill = false,/' "$PRODCOUPE/shared/Config/Features.luau"
grep -qE "^	LockpickSkill = false," "$PRODCOUPE/shared/Config/Features.luau" || { echo "ÉCHEC : copie prod, LockpickSkill introuvable"; failed=$((failed + 1)); }
# Relecture du chef : copie de src où LockpickOnOpenDev = false (passes regle-sanspick et sanspick) : LockpickSkill allumé,
# crochetage de l'ouverture coupé : Box Luck doit s'appliquer comme avant, aucune série.
SANSPICK="$TMP/src-sanspick"
cp -r "$ROOT/src" "$SANSPICK"
# 22/12 : LuckP3 coupé aussi : depuis la Luck additive (Cantin 18/12, Config/LuckP3), Box Luck ne compte plus dans la somme
# (OpenLuck : « ni Skill ni Gift ») ; N4 garde la preuve de la règle d'avant (×2,25).
perl -pi -e 's/^(\t)(LockpickOnOpen|LuckP3)(Dev)? = true,/${1}${2}${3} = false,/' "$SANSPICK/shared/Config/Features.luau"
[ "$(grep -cE "^	LockpickOnOpen(Dev)? = false," "$SANSPICK/shared/Config/Features.luau")" = "2" ] || { echo "ÉCHEC : copie sanspick, LockpickOnOpenDev introuvable"; failed=$((failed + 1)); }

wrap() { # $1 clé du module, $2 fichier
	echo "MODULES[\"$1\"] = function(script: any, require: any): any"
	tr -d '\r' < "$2" | sed -e 's/^export type /type /' -e 's/^--!strict$//'
	echo "end"
}
sources() { # $1 racine src, $2 liste de fichiers et de dossiers
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
run() { # $1 nom de la passe, $2 fichier assemblé, $3 motif de la ligne de résumé
	local out line c f w
	w="$2"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$2")"
	out=$("$LUAU" "$w" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | head -30 || true; fi
	line=$(printf '%s\n' "$out" | grep -E "$3" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -12
		echo "  $1 : arrêté avant la fin : 0 vérification(s), 1 échec(s)"
		failed=$((failed + 1))
		return
	fi
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	echo "  $1 : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}

SERVER_FILES="shared server/Services/BatService.luau server/Services/CarryService.luau server/Services/GuardService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/StatsService.luau server/Services/TruckEventService.luau server/Services/Reveal/OpenPick.luau client/Controllers/BatController.luau client/Controllers/HitController.luau client/Controllers/TruckController.luau"
for pass in $PASSES; do
	OUT="$TMP/$pass.luau"
	case "$pass" in
	regle-*)
		mode="${pass#regle-}"
		SRC="$ROOT/src"
		[ "$mode" = off ] && SRC="$COUPE"
		[ "$mode" = prod ] && SRC="$PRODCOUPE"
		[ "$mode" = sanspick ] && SRC="$SANSPICK"
		{
			if [ "${VERBOSE:-}" = "1" ]; then echo "local VERBOSE = true"; else echo "local VERBOSE = false"; fi
			cat "$CROCHET/prelude.luau"
			for module in DeepFreeze Features LiveFeatures Lockpick Unbox Rarities Reveal ShelfOpen SkillTree PvP Balance Offline; do
				wrap "Config/$module" "$SRC/shared/Config/$module.luau"
			done
			wrap Lockpick "$SRC/shared/Lockpick.luau"
			wrap UnboxPlan "$SRC/shared/UnboxPlan.luau"
			wrap ZoneLuckScale "$SRC/shared/ZoneLuckScale.luau"
			wrap OpenLuck "$SRC/shared/OpenLuck.luau"
			wrap SkillTreeReadable "$SRC/shared/SkillTreeReadable.luau"
			wrap "Net/Definitions" "$SRC/shared/Net/Definitions.luau"
			wrap "Net/Validate" "$SRC/shared/Net/Validate.luau"
			wrap OpenPick "$SRC/server/Services/Reveal/OpenPick.luau"
			printf 'OPENPICK_SOURCE = [==========[\n'; tr -d '\r' < "$SRC/server/Services/Reveal/OpenPick.luau"; printf '\n]==========]\n'
			printf 'HEIST_SOURCE = [==========[\n'; tr -d '\r' < "$SRC/server/Services/StoreHeistService.luau"; printf '\n]==========]\n'
			echo "ARBRE_MODE = \"$mode\""
			tr -d '\r' < "$H/tests.regle.luau"
		} > "$OUT"
		run "$pass" "$OUT" "^banc crochetarbre $mode : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
		;;
	*)
		SRC="$ROOT/src"
		[ "$pass" = coupe ] && SRC="$COUPE"
		[ "$pass" = sanspick ] && SRC="$SANSPICK"
		{
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
			cat "$A453/harnais/avant.luau"
			sources "$SRC" "$SERVER_FILES"
			cat "$A453/harnais/apres.luau"
			cat "$A453/harnais/head453.luau"
			echo "ARBRE_SCENARIO = \"$pass\""
			tr -d '\r' < "$H/tests.rayon.luau"
		} > "$OUT"
		run "$pass" "$OUT" "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
		;;
	esac
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
