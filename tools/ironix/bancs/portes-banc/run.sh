#!/usr/bin/env bash
# Banc portes (Cantin 21/12, lot 3 « objets portés ») :
#   poids    vrais CarryService et StatsService (faux Roblox d'a202, comme perf3) : Features.CarryWeightPhysics, vitesse et
#            saut selon le poids, plancher de poursuite, remise en état ;
#   fondu    vrai CarryController, Weight, Features dans un petit faux monde : Features.CarryFadeForAll ;
#   reglages vrais SettingsController et SettingsService (harnais du banc reglages) : la rangée OTHERS' TRAILS reste
#            montrée et suivie (Cantin 22/12).
# Passes : on (interrupteurs du lot à true dans une copie de src), off (à false : comme avant), mutants (une copie abîmée
# par règle : le banc doit rougir).
# Entrée du lanceur :  "portes:$REPO/tools/ironix/bancs/portes-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]   PO_PASSES="on off mutants" ; VERBOSE=1 : sortie complète
# Copies de travail : sous R1_D (dossier du lanceur), sinon le dossier temporaire ; le banc n'efface rien.
set -u
H="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
N="${NOTES:?dossier des notes de bancs introuvable}"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc portes (objets portés : fondu chez tous, vitesse et saut selon le poids)"
: "${R1_D:=$(d="${R1_RUN:-${TMPDIR:-/tmp}/r1-bancs}"; mkdir -p "$d" && mktemp -d "$d/b.XXXXXX")}"
TMP="$(mktemp -d "$R1_D/portes.XXXXXX")"
total=0
failed=0
LAST_FAILS=0

check() { # check <condition 0/1> <texte>
	total=$((total + 1))
	if [ "$1" != "0" ]; then echo "  ÉCHEC $2"; failed=$((failed + 1)); LAST_FAILS=$((LAST_FAILS + 1)); fi
}
count() { # count <étiquette> <sortie> : ajoute « N vérification(s), M échec(s) » aux totaux ; sans cette ligne : 1 échec
	local label="$1" out="$2" line c f
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$label] /"
		echo "  $label : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1)); LAST_FAILS=$((LAST_FAILS + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | sed "s/^/[$label] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	total=$((total + c)); failed=$((failed + f)); LAST_FAILS=$((LAST_FAILS + f))
}
sources() {
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

A202="$N/a202-banc"
BASE202="$N/a66-banc/autres-bancs/a30-banc"
HEAD202="$N/a114-banc/autres-bancs/a103-banc/head.luau"
A134="$N/a134-banc"
FILES="shared server/Services/BatService.luau server/Services/CarryService.luau server/Services/GuardService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/StatsService.luau server/Services/TruckEventService.luau client/Controllers/BatController.luau client/Controllers/HitController.luau client/Controllers/TruckController.luau"
partPoids() { # partPoids <passe> <copie de src>
	local OUT="$TMP/poids.$1.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "PO_PASS = \"$1\""
		cat "$BASE202/stubs.luau" "$BASE202/../stub-anticheat.luau"
		sources "$2" "$FILES"
		cat "$A134/levier-force.luau" "$A134/coups-en-rafale.luau" "$A202/pre.luau" "$BASE202/setup.luau" "$HEAD202" "$A202/head.luau"
		tr -d '\r' < "$H/tests.poids.luau"
	} > "$OUT"
	sed -E -i -f "$N/f56-banc/patches/a202.sed" "$OUT"
	count "poids $1" "$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)"
}
partFondu() { # partFondu <passe> <copie de src>
	local OUT="$TMP/fondu.$1.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "PO_PASS = \"$1\""
		echo "SOURCES = {}"
		sources "$2" "shared client/Controllers/CarryController.luau"
		tr -d '\r' < "$H/tests.fondu.luau"
	} > "$OUT"
	count "fondu $1" "$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)"
}
# Harnais du banc reglages, avec nos vérifications à la place des siennes (copie de scenarios.sh dans $TMP).
partReglages() { # partReglages <passe> <copie de src>
	local D
	D="$(mktemp -d "$TMP/reglages.XXXXXX")"
	tr -d '\r' < "$N/reglages-banc/scenarios.sh" | sed -E "s#^H=.*#H=\"$N/reglages-banc\"#; s#\\\$H/tests\\.#$D/tests.#g" > "$D/scenarios.sh"
	{ echo "PO_PASS = \"$1\""; tr -d '\r' < "$H/tests.reglages.luau"; } > "$D/tests.reglages.luau"
	count "reglages $1" "$(bash "$N/f101-bancs/corrige.sh" reglages bash "$D/scenarios.sh" "${2%/src}" reglages 2>&1)"
}
copie() { # copie <true|false> : nouvelle copie de src, interrupteurs du lot à cette valeur ; chemin dans COPY
	COPY="$(mktemp -d "$TMP/copie.XXXXXX")/src"
	cp -r "$SRC" "$COPY"
	perl -pi -e "s/^(\\t)((CarryFadeForAll|CarryWeightPhysics)(Dev)?) = (true|false),/\${1}\${2} = $1,/" "$COPY/shared/Config/Features.luau"
}
mutant() { # mutant <partie> <fichier> <perl> <texte>
	copie true
	local before applied got f0=$failed t0=$total
	before=$(cksum < "$COPY/$2")
	perl -0pi -e "$3" "$COPY/$2"
	applied=1; [ "$before" != "$(cksum < "$COPY/$2")" ] && applied=0
	LAST_FAILS=0
	"$1" on "$COPY" >/dev/null 2>&1
	got=$LAST_FAILS
	failed=$f0; total=$t0
	[ "$applied" = 0 ] && [ "$got" -gt 0 ]; check $? "mutant « $4 » : le banc doit rougir (posé : $applied, échecs : $got)"
	echo "  mutant « $4 » : $got échec(s) (attendu > 0)"
}

for PASS in ${PO_PASSES:-on off mutants}; do
	if [ "$PASS" = "mutants" ]; then
		mutant partPoids server/Services/StatsService.luau 's/value \* load\.factor/value/' "vitesse non réduite"
		mutant partPoids server/Services/StatsService.luau 's/math\.max\(slowed, math\.min\(value, load\.floor\)\)/slowed/' "sans plancher de poursuite"
		mutant partPoids server/Services/CarryService.luau 's/\t\tcarry\.unload\(\)/\t\t-- rien/' "rien n'est remis à la fin"
		mutant partFondu client/Controllers/CarryController.luau 's/ and model\.Name ~= HELD_NAME//' "objet en main oublié"
		mutant partFondu client/Controllers/CarryController.luau 's/:Connect\(apply\)/:Connect(function() end)/' "fondu non rendu après un autre effet"
		mutant partPoids server/Services/CarryService.luau 's/payload\.Kind == "PlayerItem"\)/false)/' "objet volé à un joueur aussi dur qu'un objet de PNJ"
		mutant partPoids server/Services/CarryService.luau 's/if type\(tutorialStep\) == "number" and tutorialStep > 0 then/if false then/' "poids senti pendant le tuto"
		mutant partPoids server/Services/StatsService.luau 's/state\.height \* product/humanoid.JumpHeight * product/' "saut calculé sur le saut déjà réduit"
		mutant partReglages shared/Config/Settings.luau 's/return if type\(value\) == "boolean" then value else toggle\.Default/return toggle.Default/' "OTHERS' TRAILS ignoré"
		continue
	fi
	copie "$([ "$PASS" = on ] && echo true || echo false)"
	partPoids "$PASS" "$COPY"
	partFondu "$PASS" "$COPY"
	partReglages "$PASS" "$COPY"
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
