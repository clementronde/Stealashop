#!/usr/bin/env bash
# Banc scenes2412 (24/12, L-982 : scènes « home run » et « police », Features.HomeRunScene et PoliceScene). Vrais BatService,
# PvPService, LockTrapService, GlassThrowService, GuardService, NightCycleService, PlotService, CarryService, DisplayService,
# CutsceneService, et chez le joueur : CutsceneController, Controllers/Cutscene, HudMask, LocalHide, GlassThrow/Hole ; faux Roblox d'a32
# (stubs, ext29, ext32, setup) complété par ext.luau, les six boutiques posées aux places de la place DEV. Un seul client par passe.
#   donnees        Shared/Cutscene/Data identique au fichier de Clément, sauf sa première ligne (--!strict → --!nocheck)
#   homerun-H-k    la scène entière, boutique k (1 à 6), vue par le frappeur ; homerun-V-k : par la personne frappée (boutique k+1) ;
#   homerun-O-4    vue par un autre joueur, les deux clients muets : le serveur finit seul
#   <arrêt>-H, -V  nuit, mort, mortfrappeur, depart, camera, caisse, erreur, muet, reduits (réglage du jeu, puis de l'appareil), lent
#   refus          absents, sansanimation, renfort, ouvert, deverrouille, autrescene, duel, tuto, portee, nuitavant ; vide : intrus sans objet
#   police-a, -b   la scène dans les zones 1 à 12 ; police* : refus, rue pas chargée, arrêts
#   ramasse, ramassetard, colis   client modifié : objet au sol, colis de rayon ; fenetre* : anti-triche ; arretabime : erreur chez l'un
#   reel*          L-1050 point 3 (Features.HomeRunLastThief) : la scène à l'endroit réel du coup, dernier voleur seulement, dehors
#                  aussi, sans verrou ; reeldedans-H-k : boutique k. Joués par le banc braquee2512 (REEL_SEUL=1), pas ici ; les autres
#                  scénarios tournent avec cet interrupteur coupé
#   reelverrou*, reelmenteur*   boutique verrouillée, la scène du dernier enfermé s'arrête avant la fin : le coup le fait sortir quand même
#   coupe          interrupteurs coupés, et le même arbre sans CutsceneService : même trace, ligne à ligne (coup, puis arrestation)
#   mut-<nom>      une règle cassée dans le vrai code : au moins un échec attendu (mutants.sh les joue tous)
#   bash run.sh [racine du dépôt] [scénarios…]      VERBOSE=1 : sortie complète ; SORTIE=<dossier> : fichiers joués et sorties gardés
set -u
H="$(cd "$(dirname "$0")" && pwd)"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
O="$NOTES/a37-banc/autres-bancs/a32-banc"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc scenes2412 (scènes home run et police, L-982)"
ALL="donnees homerun-H-1 homerun-H-2 homerun-H-3 homerun-H-4 homerun-H-5 homerun-H-6 homerun-V-1 homerun-V-2 homerun-V-3 homerun-V-4 homerun-V-5 homerun-V-6 homerun-O-4
nuit-H nuit-V mort-H mort-V mortfrappeur-H mortfrappeur-V depart-H depart-V camera-H camera-V caisse-V erreur-H erreur-V muet-H muet-V reduits-H reduits-V reduits-Hc reduits-Vc lent-H lent-V
absents-H sansanimation-H renfort-O ouvert-H deverrouille-H autrescene-H duel-H tuto-H portee-H nuitavant-H vide-V
police-a police-b policeabsente-P policenuit-P policereduite-P policemouvement-P policetuto-P policerue-P policestopnuit-P policemort-P policeerreur-P policedouble-P policedepart-P ramasse-P ramassetard-O fenetre-O fenetreerreur-O fenetrecoupee-O arretabime-O colis coupe"
REEL_MUTANTS="^mut-(reel|verrou[a-z]|menteur)" # mut-verrou, sans suite : la règle d'avant
REEL="reeldedans-H-4 reeldedans-V-4 reeldedans-H-2 reeldedans-V-5 reelporte-H reelmeuble-H reelplein-H reeldehors-H reeldehors-V reelmur-H reelcoince-H reelfuyard-H reelrenfort-H reelattente-H reeldeuxcoups-H reelpassant-H reelpoursuivi-H reelrefuse-V reelreduit-V reelnuit-H
reelverroutard-V reelverroucamera-V reelverroucaisse-V reelverrouerreur-V reelmenteurplaying-O reelmenteurmissing-O reelmenteurloading-O reelmenteurdead-O reelmenteurinvente-O reelmenteurfin-O
reelverroufrappeur-O reelverroudepart-O reelverroumort-O reelverrouretour-O reelverroureduit-V"
if [ "${MUTANTS:-}" = "1" ]; then
	ALL="$(tr -d '\r' < "$H/mutants.luau" | sed -nE 's/^[[:space:]]*\["(mut-[a-z0-9-]+)"\] = .*/\1/p' | grep -vE "$REEL_MUTANTS" | tr '\n' ' ')"
	LABEL="banc scenes2412, mutants (scènes home run et police, L-982)"
fi
if [ "${REEL_SEUL:-}" = 1 ]; then # banc braquee2512 : L-1050 point 3 et ses mutants, joués là seulement (délai du lanceur)
	ALL="$REEL $(tr -d '\r' < "$H/mutants.luau" | sed -nE 's/^[[:space:]]*\["(mut-[a-z0-9-]+)"\] = .*/\1/p' | grep -E "$REEL_MUTANTS" | tr '\n' ' ')"
fi
SCENARIOS="${*:-$ALL}"
[ -f "$O/setup.luau" ] || { echo "$LABEL : mise en place d'a32 introuvable ($O) : 0 vérification(s), 1 échec(s)"; exit 1; }
if [ ! -f "$SRC/server/Services/CutsceneService.luau" ]; then
	echo "$LABEL : SAUTÉ, pas de CutsceneService : 0 vérification(s), 0 échec(s)"
	exit 0
fi
if [ -n "${SORTIE:-}" ]; then
	OUTDIR="$SORTIE"; mkdir -p "$OUTDIR"
else
	OUTDIR="$(mktemp -d)"
	trap 'rm -rf "$OUTDIR"' EXIT
fi
S=server/Services C=client/Controllers
FILES="shared $S/TheftAlertService.luau $S/PvPService.luau $S/BatService.luau $S/StatsService.luau $S/DisplayService.luau $S/PlotService.luau $S/WindowService.luau $S/CarryService.luau $S/SkillTreeService.luau $S/GlassThrowService.luau $S/LockTrapService.luau $S/NightCycleService.luau $S/GuardService.luau $S/CutsceneService.luau $C/UI $C/GlassThrow $C/Cutscene $C/CutsceneController.luau $C/TheftAlertController.luau $C/BatController.luau $C/ShelfBoxController.luau"
(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }' > "$OUTDIR/sources.luau"
# Les six boutiques, aux pivots relevés dans la place DEV le 24/12 (lecture seule).
tr -d '\r' < "$O/setup.luau" | sed -E \
	-e 's/^makeShop\(1, .*/makeShop(1, CFrame.new(-42, 0, 217))/' \
	-e 's/^makeShop\(2, .*/makeShop(2, CFrame.new(-143.099, 0, 147.785) * CFrame.Angles(0, math.rad(-45), 0))/' \
	-e 's/^makeShop\(3, .*/makeShop(3, CFrame.new(-201, 0, 40) * CFrame.Angles(0, math.rad(-90), 0))/' \
	-e 's/^makeShop\(4, .*/makeShop(4, CFrame.new(-201, 0, -40) * CFrame.Angles(0, math.rad(-90), 0))/' \
	-e 's/^makeShop\(5, .*/makeShop(5, CFrame.new(-143.099, 0, -147.785) * CFrame.Angles(0, math.rad(-135), 0)) makeShop(6, CFrame.new(-42, 0, -217) * CFrame.Angles(0, math.pi, 0))/' \
	> "$OUTDIR/setup.luau"

# assemble <nom> <scénario> <vue> <boutique> <interrupteurs> [lignes en plus] : un fichier, joué ; la sortie dans $OUTDIR/<nom>.out
joue() {
	local name="$1" out="$OUTDIR/run.$1.luau"
	{
		[ "${VERBOSE:-}" = "1" ] && echo "VERBOSE = true"
		echo "SCENARIO = \"$2\" VIEW = \"$3\" SHOP = $4 SWITCHES = \"$5\" LABEL = \"$1\" ${6:-}"
		cat "$O/stubs.luau" "$O/ext29.luau" "$O/ext32.luau" | tr -d '\r'
		tr -d '\r' < "$H/ext.luau"
		tr -d '\r' < "$O/../stub-anticheat.luau"
		cat "$OUTDIR/sources.luau" "$OUTDIR/setup.luau"
		tr -d '\r' < "$H/monde.luau"
		[ -f "$H/mutants.luau" ] && tr -d '\r' < "$H/mutants.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$out"
	"$LUAU" "$(cygpath -w "$out")" > "$OUTDIR/$name.out" 2>&1
	grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$OUTDIR/$name.out" | tail -1
}
vue() { case "$1" in H) echo Hitter ;; V) echo Victim ;; O) echo Other ;; P) echo Police ;; esac; }
checks=0 fails=0
compte() { # <nom> <ligne de résumé>
	if [ -z "$2" ]; then
		grep -vE "^    \[|^TRACE|^  ok " "$OUTDIR/$1.out" | tail -20
		echo "scénario $1 : arrêté avant la fin (erreur ci-dessus)"
		fails=$((fails + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then cat "$OUTDIR/$1.out"; else grep -E "ÉCHEC|ERREUR" "$OUTDIR/$1.out" || true; fi
	local c f
	c=$(printf '%s' "$2" | sed -E 's/^(.* : )?([0-9]+) vérification.*/\2/') f=$(printf '%s' "$2" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $1 : $c contrôles, $f raté(s)"
	checks=$((checks + c)) fails=$((fails + f))
}
for name in $SCENARIOS; do
	case "$name" in
		donnees)
			checks=$((checks + 1))
			if [ "$(tr -d '\r' < "$H/../../../../docs/claude/cutscenes/cutscenes_donnees.luau" | tail -n +2 | sha256sum)" != "$(tr -d '\r' < "$SRC/shared/Cutscene/Data.luau" | tail -n +2 | sha256sum)" ] ||
				[ "$(head -1 "$SRC/shared/Cutscene/Data.luau" | tr -d '\r')" != "--!nocheck" ]; then
				echo "  ÉCHEC Shared/Cutscene/Data différent du fichier de Clément"; fails=$((fails + 1))
			fi ;;
		coupe)
			compte coupe "$(joue coupe trace Victim 4 off)"
			compte sans "$(joue sans trace Victim 4 without)"
			checks=$((checks + 1))
			if ! diff <(grep "^TRACE" "$OUTDIR/coupe.out") <(grep "^TRACE" "$OUTDIR/sans.out") > "$OUTDIR/diff.txt"; then
				echo "  ÉCHEC coupé : la trace diffère de celle sans CutsceneService"; head -5 "$OUTDIR/diff.txt"; fails=$((fails + 1))
			fi ;;
		mut-*)
			def="$(tr -d '\r' < "$H/mutants.luau" | sed -nE "s/^[[:space:]]*\[\"$name\"\] = \{ \"([a-z]+)\", \"([A-Za-z]+)\".*/\1 \2/p")"
			set -- $def
			on=on; [ "$1" = trace ] && on=off
			if [ "$1" = colis ]; then
				MUTANT="$name" NOTES="$NOTES" bash "$H/colis.sh" "$ROOT" "$OUTDIR/run.$name.luau" > "$OUTDIR/$name.out" 2>&1
				line="$(grep -E "vérification\(s\), [0-9]+ échec\(s\)$" "$OUTDIR/$name.out" | tail -1)"
			else line="$(joue "$name" "$1" "$2" 4 $on "MUTANT = \"$name\" ZONES = \",2,\"")"; fi
			checks=$((checks + 1))
			if [ -n "$line" ] && printf '%s' "$line" | grep -q ", 0 échec(s)$"; then
				echo "  ÉCHEC mutant $name : resté vert"; fails=$((fails + 1))
			elif ! grep -qE "ÉCHEC" "$OUTDIR/$name.out"; then
				tail -4 "$OUTDIR/$name.out"; echo "  ÉCHEC mutant $name : arrêté sans contrôle rouge"; fails=$((fails + 1))
			else
				echo "  mutant $name : rouge comme attendu ($(grep "ÉCHEC" "$OUTDIR/$name.out" | head -1 | sed 's/.*ÉCHEC */casse vue : /' | cut -c1-150))"
			fi ;;
		reeldedans-*) k="${name##*-}"; v="${name#reeldedans-}"; compte "$name" "$(joue "$name" reeldedans "$(vue "${v%-*}")" "$k" on)" ;;
		homerun-*) k="${name##*-}"; v="${name#homerun-}"; compte "$name" "$(joue "$name" homerun "$(vue "${v%-*}")" "$k" on)" ;;
		police-a) compte "$name" "$(joue "$name" police Police 4 on 'ZONES = ",1,2,3,4,5,6,"')" ;;
		police-b) compte "$name" "$(joue "$name" police Police 6 on 'ZONES = ",7,8,9,10,11,12,"')" ;;
		colis)
			NOTES="$NOTES" bash "$H/colis.sh" "$ROOT" "$OUTDIR/run.colis.luau" > "$OUTDIR/colis.out" 2>&1
			compte colis "$(grep -E "^(scénario .* : )?.*[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$OUTDIR/colis.out" | tail -1)" ;;
		*c) v="${name##*-}"; compte "$name" "$(joue "$name" "${name%-*}" "$(vue "${v%c}")" 4 on 'REDUCED = "client"')" ;;
		*) compte "$name" "$(joue "$name" "${name%-*}" "$(vue "${name##*-}")" 4 on)" ;;
	esac
done
echo "$LABEL : $checks vérification(s), $fails échec(s)"
exit $((fails > 0))
