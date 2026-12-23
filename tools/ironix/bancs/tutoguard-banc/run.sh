#!/usr/bin/env bash
# Comme safeline : la src testée est remise aux interrupteurs de main d'avant la sortie (sortie-lot1-banc/coupe.sh) ; chaque
# passe pose ensuite elle-même Features.TutorialGuardNoCatch.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc tutoguard (Cantin 14/12 : « pour le tuto, il faudrait que le vigile n'attrape jamais le joueur […] il lui reste tout le
# temps à la même distance […] seulement pour le tuto et pas pour la zone 1 ») : Features.TutorialGuardNoCatch, Guard/TutoHold,
# GuardService._TutoHoldStep. Harnais du banc safeline (vrai GuardService, réseau simulé, élan du vigile ; même assemblage :
# vigile0812-banc/assemble-close.sh des notes, copie de src à BaseSeconds 0,25), Guard/TutoHold rangé avant le démarrage, puis
# tests.tutoguard.luau. Scénarios : « tuto » (allumé dans la copie de src : joueur en tuto jamais attrapé, distance tenue ;
# hors tuto en zone 1 attrapé comme avant) et « tutocoupe » (coupé : le fichier, joueur en tuto attrapé comme avant).
# Pas de « SAUTÉ » : sur l'arbre d'avant, le banc rougit (module absent, joueur en tuto attrapé).
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : lignes ok
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
B="$NOTES"
SCENARIOS="${*:-tuto tutocoupe}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cp -r "$SRC" "$TMP/srcclose"
perl -pi -e 's/^(\s*)BaseSeconds = 0\.34,/${1}BaseSeconds = 0.25,/' "$TMP/srcclose/shared/Config/Chase.luau"
C="$B/close-banc"
I="$B/intercept-banc"
V="$B/vigile0812-banc"
total_checks=0
total_fails=0
for name in $SCENARIOS; do
	OUT="$TMP/run.$name.luau"
	{
		cat "$B/a443-banc/tests.tete.luau"
		awk '/^\tif S == "loi" then$/ { exit } { print }' "$B/a443-banc/tests.scenarios.luau"
		cat "$I/tests.intercept.luau" "$C/tests.close.luau" "$C/tests.calcul.luau" "$C/tests.gestes.luau"
		head -n -1 "$I/tests.rayon.luau"
		cat "$C/tests.rayon.suite.luau" "$C/tests.divers.luau" "$V/tests.lisse.luau"
		tr -d '\r' < "$ME/tests.tutoguard.luau"
		cat "$I/tests.fin.luau"
	} > "$TMP/tests.$name.luau"
	# 23/12 : distance de croisière 13 au lieu de 24, map courte (ShortCorridor, L-873, 807a9322, 13/12), dans les aides d'a443.
	perl -0pi -e 's/V3\.HoldDistance == 24 and/V3.HoldDistance == 13 and/ and s/HoldDistance 24,/HoldDistance 13,/ or die "HoldDistance introuvable\n"' "$TMP/tests.$name.luau" || { echo "banc tutoguard : contrôle 0 d'a443 introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
	rm -rf "$TMP/src.$name"
	cp -r "$TMP/srcclose" "$TMP/src.$name"
	F="$TMP/src.$name/shared/Config/Features.luau"
	# 23/12 : allumé partout depuis le 17/12 (f0cd3ef2, Cantin : plus aucune différence entre DEV et PROD) : chaque passe pose sa valeur.
	ALLUME=false; [ "$name" = "tuto" ] && ALLUME=true
	ALLUME=$ALLUME perl -pi -e 's/^(\s*)TutorialGuardNoCatch = (?:true|false),/${1}TutorialGuardNoCatch = $ENV{ALLUME},/' "$F"
	grep -qE "^	TutorialGuardNoCatch = $ALLUME," "$F" || { echo "banc tutoguard : TutorialGuardNoCatch pas posé : 0 vérification(s), 1 échec(s)"; exit 1; }
	# Guard/TutoHold rangé dans le dossier Guard des services, avant le démarrage du serveur (comme range.sleep.luau).
	bash "$V/assemble-close.sh" "$TMP/src.$name" "$TMP/tests.$name.luau" "$name" \
		| awk -v range="$ME/range.tutoguard.luau" 'BEGIN { done = 0 } /^startBanc\(\)/ && !done { while ((getline line < range) > 0) { sub(/\r$/, "", line); print line } done = 1 } { print }' > "$OUT"
	out=$(timeout 500 bash "$B/a172-banc/corrige.sh" a168 bash -c '"$HOME/.rokit/bin/luau.exe" "$1"' _ "$(cygpath -w "$OUT")" 2>&1)
	pattern="^(scénario .* : )?[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
	line=$(printf '%s\n' "$out" | grep -E "$pattern" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"
		total_fails=$((total_fails + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then
		printf '%s\n' "$out"
	else
		printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|échoue|ÉCHOUÉ|^  mesure" || true
	fi
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "banc tutoguard (vigile qui n'attrape jamais un joueur en tuto) : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
