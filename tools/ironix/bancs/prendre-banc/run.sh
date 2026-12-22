#!/usr/bin/env bash
# Banc prendre (L-989, Clément et Cantin 22/12 ; Features.CarryInHands) : prendre et poser, l'objet reste dans les mains.
#   mains  vrais CarryController et Carry/HandPath dans un petit faux monde, image par image, avec les poses mesurées dans les
#          animations publiées : visible à chaque image, dessous au milieu des mains, sans tourner ni traverser la tête,
#          réseau lent, refus, marqueur absent, objets profonds et énormes, mort, éjection, première personne, pose ;
#   tete   vrai CarryService (faux Roblox d'a202, comme perf3) : demi-tour fixe sur la tête.
# Passes : on, off (interrupteurs à false : comme avant), mutants (une copie abîmée par règle : le banc doit rougir).
# Entrée du lanceur :  "prendre:$REPO/tools/ironix/bancs/prendre-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]   PR_PASSES="on off mutants" ; VERBOSE=1 : sortie complète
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
LABEL="banc prendre (l'objet reste dans les mains)"
if [ ! -f "$SRC/client/Controllers/Carry/HandPath.luau" ]; then
	echo "$LABEL : SAUTÉ, arbre sans Carry/HandPath : 0 vérification(s), 0 échec(s)"
	exit 0
fi
: "${R1_D:=$(d="${R1_RUN:-${TMPDIR:-/tmp}/r1-bancs}"; mkdir -p "$d" && mktemp -d "$d/b.XXXXXX")}"
TMP="$(mktemp -d "$R1_D/prendre.XXXXXX")"
total=0
failed=0
LAST_FAILS=0
CRASHED=0

check() { # check <condition 0/1> <texte>
	total=$((total + 1))
	if [ "$1" != "0" ]; then echo "  ÉCHEC $2"; failed=$((failed + 1)); LAST_FAILS=$((LAST_FAILS + 1)); fi
}
count() { # count <étiquette> <sortie>
	local label="$1" out="$2" line c f
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$label] /"
		echo "  $label : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1)); LAST_FAILS=$((LAST_FAILS + 1)); CRASHED=1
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
partMains() { # partMains <passe> <copie de src>
	local OUT="$TMP/mains.$1.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "PR_PASS = \"$1\""
		echo "SOURCES = {}"
		sources "$2" "shared client/Controllers/CarryController.luau client/Controllers/Carry/HandPath.luau"
		tr -d '\r' < "$H/tests.mains.luau"
	} > "$OUT"
	count "mains $1" "$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)"
}
partTete() { # partTete <passe> <copie de src>
	local OUT="$TMP/tete.$1.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "PR_PASS = \"$1\""
		cat "$BASE202/stubs.luau" "$BASE202/../stub-anticheat.luau"
		sources "$2" "$FILES"
		cat "$A134/levier-force.luau" "$A134/coups-en-rafale.luau" "$A202/pre.luau" "$BASE202/setup.luau" "$HEAD202" "$A202/head.luau"
		tr -d '\r' < "$H/tests.tete.luau"
	} > "$OUT"
	sed -E -i -f "$N/f56-banc/patches/a202.sed" "$OUT"
	count "tete $1" "$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)"
}
copie() { # copie <true|false> : nouvelle copie de src, interrupteurs à cette valeur ; chemin dans COPY
	COPY="$(mktemp -d "$TMP/copie.XXXXXX")/src"
	cp -r "$SRC" "$COPY"
	perl -pi -e "s/^(\\t)(CarryInHands(Dev)?) = (true|false),/\${1}\${2} = $1,/" "$COPY/shared/Config/Features.luau"
}
mutant() { # mutant <partie> <fichier> <perl> <texte> : rouge par une vérification, pas par un plantage
	copie true
	local before applied got f0=$failed t0=$total
	before=$(cksum < "$COPY/$2")
	perl -0pi -e "$3" "$COPY/$2"
	applied=1; [ "$before" != "$(cksum < "$COPY/$2")" ] && applied=0
	LAST_FAILS=0; CRASHED=0
	"$1" on "$COPY" >/dev/null 2>&1
	got=$LAST_FAILS
	failed=$f0; total=$t0
	[ "$applied" = 0 ] && [ "$got" -gt 0 ] && [ "$CRASHED" = 0 ]; check $? "mutant « $4 » : le banc doit rougir (posé : $applied, échecs : $got, plantage : $CRASHED)"
	echo "  mutant « $4 » : $got échec(s) (attendu > 0)"
}
P=client/Controllers/Carry/HandPath.luau
for PASS in ${PR_PASSES:-on off mutants}; do
	if [ "$PASS" = "mutants" ]; then
		mutant partMains $P 's/weld\.C0 = session\.home/local _ = weld/' "soudure du serveur pas rendue"
		mutant partMains $P 's/hands\.LookVector \* session\.ahead/hands.LookVector * 0/' "objet profond à travers la tête"
		mutant partMains $P 's/session\.ahead = depth \/ 2 \+ V\.Ahead/session.ahead = math.min(depth \/ 2 + V.Ahead, 4)/' "avance plafonnée"
		mutant partMains $P 's/ClearAt = 5\.45/ClearAt = 3.5/' "recul trop tôt"
		mutant partMains $P 's/BackMax = 0\.25/BackMax = 0.1/' "recul trop court pour un gros objet"
		mutant partMains $P 's/(session\.home = CFrame\.new\(0, head)/session.ahead = 0; $1/' "pose sans avance"
		mutant partMains $P 's/MaxDepth = 20/MaxDepth = 60/' "25 studs dans les mains"
		mutant partMains $P 's/session\.contact \* \(1 - riseAt\(u\)\)/0/' "hauteur du film ignorée"
		mutant partMains $P 's/ghost:Destroy\(\)/local _ = ghost/' "copie laissée dans Workspace"
		mutant partMains $P 's/root\.CFrame\.Rotation \+/(left :: any).CFrame.Rotation * CFrame.Angles(0, (left :: any).CFrame.Position.Y, 0) +/' "objet qui tourne dans les mains"
		mutant partMains client/Controllers/CarryController.luau 's/\tif startHands\(localPlayer\.Character, deferred\) then/\tif false then/' "caché jusqu à Grab"
		mutant partMains client/Controllers/CarryController.luau 's/\t\thideVisual\(model\)\r?\n\t\twatchFrames/\t\twatchFrames/' "objet posé visible avant Release"
		mutant partTete server/Services/CarryService.luau 's/visual\.offset \* CFrame\.Angles\(0, math\.pi, 0\)/visual.offset/' "sans demi-tour"
		continue
	fi
	copie "$([ "$PASS" = on ] && echo true || echo false)"
	partMains "$PASS" "$COPY"
	partTete "$PASS" "$COPY"
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
