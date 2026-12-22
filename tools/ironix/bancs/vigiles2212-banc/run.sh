#!/usr/bin/env bash
# Banc vigiles2212 (22/12, L-987, Features.GuardLife / GuardWhistleSound ; Guard/Life, GuardLifeController, ChaseFeelController,
# WitnessController) : le vigile sifflote, sursaute, siffle au départ et dort sur une chaise, sans rien changer au jeu.
#   client       son éteint (réglage livré), modèles de Clément présents   client-son     son allumé
#   client-nu    animations présentes, gabarits et accessoires absents     client-coupe   interrupteur coupé
#   garde        vrai GuardService, allumé / coupé / sans les animations : même empreinte (places, directions, vitesses,
#                attributs, captures à chaque image)
#   cablage      interrupteurs livrés, contrat, sons sans ID dans le code
#   mutants      6 copies cassées, chacune doit rougir
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
# Faux Roblox : le rendu et le ressenti (poses, chaise, « Z », écoute) ne sont pas prouvés ici.
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
NAME="banc vigiles2212 (vigile vivant, L-987)"
N="${NOTES_BANCS:-}"
if [ -z "$N" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && N="$d"; done
fi
LUAU="$HOME/.rokit/bin/luau.exe"
A="$N/a71-banc/autres-bancs/a42-banc"
F="$N/a71-banc/autres-bancs/a68-banc"
PASSES="${*:-client client-son client-nu client-coupe garde cablage mutants}"
FILES="shared client/Controllers/UI client/Controllers/ChaseFeelController.luau client/Controllers/ChaseController.luau client/Controllers/WitnessController.luau client/Controllers/GuardLifeController.luau"
TMP="$(mktemp -d)"
trap 'rm -rf "${TMP:?}"' EXIT
checks=0
fails=0
LAST=""
sources() {
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
client() { # client <src> <passe> <sortie>
	local life=true son=false acc=true
	case "$2" in *-son) son=true ;; *-nu) acc=false ;; *-coupe) life=false ;; esac
	{
		[ "${VERBOSE:-}" = "1" ] && echo "VERBOSE = true"
		cat "$F/stubs.luau"
		sources "$1" "$FILES"
		echo "LIFE_ON, SON_ON, ACCESSOIRES = $life, $son, $acc"
		echo "function fmt(v) return if type(v) == \"number\" then string.format(\"%.2f\", v) else tostring(v) end"
		cat "$H/pre.client.luau" "$A/setup.luau" "$F/common.luau" "$H/tests.client.luau"
	} | tr -d '\r' > "$3"
}
garde() { # garde <src> <on|off|sans> <sortie> : interrupteurs d'avant la sortie comme sleepguards, ronde de jour allumée
	local copy="$TMP/src-garde" v=true
	[ "$2" = "off" ] && v=false
	rm -rf "$copy" "$TMP/avant"
	mkdir -p "$TMP/avant/tools/ironix"
	cp -r "$1" "$TMP/avant/src"
	cp "$ROOT"/tools/ironix/sortie-v1-candidate.changements.tsv "$TMP/avant/tools/ironix/" 2>/dev/null
	echo 'cp -r "$1/src" "$2"' > "$TMP/copie.sh"
	bash "$N/sortie-lot1-banc/coupe.sh" "$TMP/copie.sh" "$TMP/avant" "$copy"
	perl -pi -e "s/^(\\tGuardLife) = \\w+,/\$1 = $v,/; s/^(\\tGuardDayPatrol) = \\w+,/\$1 = true,/" "$copy/shared/Config/Features.luau"
	VIE="$2" bash "$H/assemble.sh" "$N" "$copy" "$H/tests.garde.luau" garderonde > "$3"
}
lire() { # lire <étiquette> <fichier> [muet] : lance, compte ; LAST = sortie
	local line c f
	case "$2" in
	*/g.luau) LAST=$(timeout 400 bash "$N/a172-banc/corrige.sh" a168 bash -c '"$HOME/.rokit/bin/luau.exe" "$1"' _ "$(cygpath -w "$2")" 2>&1) ;; # comme sleepguards
	*) LAST=$(timeout 400 "$LUAU" "$(cygpath -w "$2")" 2>&1) ;;
	esac
	line=$(printf '%s\n' "$LAST" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		[ "${3:-}" = "muet" ] && return 2
		printf '%s\n' "$LAST" | tail -20
		echo "  $1 : arrêté avant la fin (erreur ci-dessus)"
		fails=$((fails + 1))
		return 2
	fi
	c=${line%% *}
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	if [ "${3:-}" = "muet" ]; then [ "$f" -eq 0 ]; return; fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$LAST"; else printf '%s\n' "$LAST" | grep -E "ÉCHEC|ERREUR|^  mesure" | head -30; fi
	echo "  $1 : $c contrôles, $f raté(s)"
	checks=$((checks + c))
	fails=$((fails + f))
}
dit() { # dit <0|1> <texte>
	checks=$((checks + 1))
	if [ "$1" -eq 0 ]; then [ "${VERBOSE:-}" = "1" ] && echo "  ok   $2"; else echo "ÉCHEC $2"; fails=$((fails + 1)); fi
}
mutant() { # mutant <nom> <fichier sous src> <perl> <client|garde>
	local dir="$TMP/mutant" code before=""
	rm -rf "$dir"
	cp -r "$SRC" "$dir"
	perl -0pi -e "$3" "$dir/$2"
	if cmp -s "$SRC/$2" "$dir/$2"; then dit 1 "mutant $1 : pas posé"; return; fi
	if [ "$4" = "garde" ]; then
		garde "$dir" on "$TMP/g.luau"
		lire m "$TMP/g.luau" muet
		code=$?
		if [ $code -eq 0 ] && [ "$(printf '%s\n' "$LAST" | grep EMPREINTE)" != "$EMPREINTE" ]; then code=1; fi
	else
		client "$dir" "$4" "$TMP/m.luau"
		lire m "$TMP/m.luau" muet
		code=$?
	fi
	[ $code -eq 1 ]
	dit $? "mutant $1 : rouge (code $code)"
	echo "  mutant $1 : $([ $code -eq 1 ] && echo rouge || echo "PAS rouge ($code)") $(printf '%s\n' "$LAST" | grep -m1 ÉCHEC)"
}
SRC="$ROOT/src"
EMPREINTE=""
empreinte() {
	[ -n "$EMPREINTE" ] && return
	garde "$SRC" off "$TMP/g.luau"
	lire "garde off" "$TMP/g.luau"
	EMPREINTE=$(printf '%s\n' "$LAST" | grep EMPREINTE)
}
for pass in $PASSES; do
	case "$pass" in
	client*)
		client "$SRC" "$pass" "$TMP/c.luau"
		lire "$pass" "$TMP/c.luau"
		;;
	garde)
		empreinte
		for v in on sans; do
			garde "$SRC" "$v" "$TMP/g.luau"
			lire "garde $v" "$TMP/g.luau"
			[ -n "$EMPREINTE" ] && [ "$(printf '%s\n' "$LAST" | grep EMPREINTE)" = "$EMPREINTE" ]
			dit $? "garde $v : mêmes places, vitesses, attributs et captures que coupé ($EMPREINTE)"
		done
		;;
	cablage)
		FEA="$SRC/shared/Config/Features.luau"
		grep -q "^	GuardLife = true," "$FEA" && grep -q "^	GuardLifeDev = true," "$FEA"
		dit $? "GuardLife allumé en PROD et DEV"
		grep -q "^	GuardWhistleSound = false," "$FEA" && grep -q "^	GuardWhistleSoundDev = false," "$FEA"
		dit $? "GuardWhistleSound éteint partout (écoute de Clément attendue)"
		! grep -qE "9120687323|9120687868|9120686929|116442368337674" -r "$SRC"
		dit $? "aucun ID de la note dans le code"
		grep -q "Speed = 10," "$SRC/shared/Config/Guards.luau"
		dit $? "ronde toujours à 10"
		echo "  cablage : 4 contrôles"
		;;
	mutants)
		L=client/Controllers/GuardLifeController.luau
		empreinte
		mutant "phrase qui déborde la pause" $L 's/phrase\.Beats \* Life\.Beat\) <= left/phrase.Beats * Life.Beat) <= left + 9/' client
		mutant "chaise solide" $L 's/inst\.CanCollide = false/inst.CanCollide = true/' client
		mutant "objets jamais rendus" $L 's/value\n\t\tend\n\tend\nend\n\nlocal function hideLeft/1\n\t\tend\n\tend\nend\n\nlocal function hideLeft/; s/LocalTransparencyModifier = value/LocalTransparencyModifier = 1/' client
		mutant "deux coups de sifflet" client/Controllers/ChaseFeelController.luau 's/and whistled ~= token then/then/' client
		mutant "loupe pendant le sommeil" client/Controllers/WitnessController.luau 's/GetAttribute\("GuardLife"\) == "Sleep"/GetAttribute("GuardLife") == "Non"/' client
		mutant "Guard\/Life qui allonge la pause" server/Services/Guard/Life.luau 's/return "Pause", /guard.pauseUntil += 0.02; return "Pause", /' garde
		;;
	*)
		echo "passe inconnue : $pass"
		fails=$((fails + 1))
		;;
	esac
done
echo "$NAME : $checks vérification(s), $fails échec(s)"
exit $((fails > 0))
