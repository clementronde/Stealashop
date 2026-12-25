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
#   court*         film court du home run (Features.HomeRunShort), dans court.luau ; joués par le banc homerun2512 (COURT_SEUL=1), pas ici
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
COURT_MUTANTS="^mut-court"
COURT="plan courtdedans-H-4 courtdedans-V-4 courtdedans-H-2 courtdedans-V-5 courtdehors-H courtdehors-V courtmur-H courttranslucide-H courtchamp-H courtchampcaisse-H courttrop-H courttrop-V courtcharge-H courtcharge-V courtlimite-H courtlimite-V courtlimitemessage-V courttard-H courtlent-H courtlent-V courtsansobjet-H courtunefois-H courtvue-H
courtmort-H courtmort-V courtnuit-H courtnuit-V courtcamera-H courtcamera-V courtcaisse-V courterreur-H courterreur-V courtdepart-H courtdepart-V courtmuet-H courtmuet-V courtreduits-H courtreduits-V courtreduits-Hc courtreduits-Vc
courtporte-H courtporteautre-H courtvitrine-H courtfuyard-H courtrenfort-H courtpassant-H courtpoursuivi-H courtavantnuit-H courtclicfaux-H
courtverroutard-V courtverroucamera-V courtverroucaisse-V courtverrouerreur-V courtmenteurplaying-O courtmenteurmissing-O courtmenteurloading-O courtmenteurdead-O courtmenteurinvente-O courtmenteurfin-O
courtverroufrappeur-O courtverroudepart-O courtverroumort-O courtverrouretour-O courtverroureduit-V courttrace-H courttrace-V"
if [ "${MUTANTS:-}" = "1" ]; then
	ALL="$(tr -d '\r' < "$H/mutants.luau" | sed -nE 's/^[[:space:]]*\["(mut-[a-z0-9-]+)"\] = .*/\1/p' | grep -vE "$REEL_MUTANTS|$COURT_MUTANTS" | tr '\n' ' ')"
	LABEL="banc scenes2412, mutants (scènes home run et police, L-982)"
fi
if [ "${REEL_SEUL:-}" = 1 ]; then # banc braquee2512 : L-1050 point 3 et ses mutants, joués là seulement (délai du lanceur)
	ALL="$REEL $(tr -d '\r' < "$H/mutants.luau" | sed -nE 's/^[[:space:]]*\["(mut-[a-z0-9-]+)"\] = .*/\1/p' | grep -E "$REEL_MUTANTS" | tr '\n' ' ')"
fi
if [ "${COURT_SEUL:-}" = 1 ]; then # banc homerun2512 : le film court et ses mutants, joués là seulement
	ALL="$COURT"
	LABEL="banc homerun2512 (film court du home run, L-1050)"
	if [ "${MUTANTS:-}" = 1 ]; then
		ALL="$(tr -d '\r' < "$H/mutants.luau" | sed -nE 's/^[[:space:]]*\["(mut-[a-z0-9-]+)"\] = .*/\1/p' | grep -E "$COURT_MUTANTS" | tr '\n' ' ')"
		LABEL="banc homerun2512, mutants (film court du home run, L-1050)"
	fi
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
lit() { # <src> : les fichiers de FILES, en tables SOURCES
	(cd "$1" && find $FILES -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
lit "$SRC" > "$OUTDIR/sources.luau"
AVANT=c0f0f2d6d # le code d'avant le film court, pour courttrace
# Les six boutiques, aux pivots relevés dans la place DEV le 24/12 (lecture seule).
tr -d '\r' < "$O/setup.luau" | sed -E \
	-e 's/^makeShop\(1, .*/makeShop(1, CFrame.new(-42, 0, 217))/' \
	-e 's/^makeShop\(2, .*/makeShop(2, CFrame.new(-143.099, 0, 147.785) * CFrame.Angles(0, math.rad(-45), 0))/' \
	-e 's/^makeShop\(3, .*/makeShop(3, CFrame.new(-201, 0, 40) * CFrame.Angles(0, math.rad(-90), 0))/' \
	-e 's/^makeShop\(4, .*/makeShop(4, CFrame.new(-201, 0, -40) * CFrame.Angles(0, math.rad(-90), 0))/' \
	-e 's/^makeShop\(5, .*/makeShop(5, CFrame.new(-143.099, 0, -147.785) * CFrame.Angles(0, math.rad(-135), 0)) makeShop(6, CFrame.new(-42, 0, -217) * CFrame.Angles(0, math.pi, 0))/' \
	> "$OUTDIR/setup.luau"

# assemble <nom> <scénario> <vue> <boutique> <interrupteurs> [lignes en plus] [fichier SOURCES] : un fichier, joué ; la sortie dans $OUTDIR/<nom>.out
joue() {
	local name="$1" out="$OUTDIR/run.$1.luau"
	{
		[ "${VERBOSE:-}" = "1" ] && echo "VERBOSE = true"
		echo "SCENARIO = \"$2\" VIEW = \"$3\" SHOP = $4 SWITCHES = \"$5\" LABEL = \"$1\" ${6:-}"
		cat "$O/stubs.luau" "$O/ext29.luau" "$O/ext32.luau" | tr -d '\r'
		tr -d '\r' < "$H/ext.luau"
		tr -d '\r' < "$O/../stub-anticheat.luau"
		cat "${7:-$OUTDIR/sources.luau}" "$OUTDIR/setup.luau"
		tr -d '\r' < "$H/monde.luau"
		[ -f "$H/mutants.luau" ] && tr -d '\r' < "$H/mutants.luau"
		tr -d '\r' < "$H/tests.luau"
		tr -d '\r' < "$H/court.luau"
		printf 'RUN[SCENARIO]()\nsummary(`scénario {LABEL}`)\n'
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
		plan) # Shared/Cutscene/Plan : le module de Clément, à trois blocs « ADAPT L-1050 » près (types seulement, relus ligne à ligne)
			checks=$((checks + 2))
			ORIGINE="$H/../../../../tools/clement/video/homerun_plan.luau"
			[ "$(tr -d '\r' < "$ORIGINE" | sha256sum | cut -d' ' -f1)" = 48da4b3a61963611d8c9d105858d0cf76b0e7e1f4db8defa1394dd255c6597cd ] || { echo "  ÉCHEC homerun_plan.luau n'est plus le fichier accepté le 25/12"; fails=$((fails + 1)); }
			tr -d '\r' < "$SRC/shared/Cutscene/Plan.luau" | diff <(tr -d '\r' < "$ORIGINE") - > "$OUTDIR/plan.diff" || true
			if ! diff "$OUTDIR/plan.diff" <(tr -d '\r' < "$H/plan.attendu.diff") > /dev/null; then
				echo "  ÉCHEC Shared/Cutscene/Plan : autre chose que ses trois blocs ADAPT a changé"; diff "$OUTDIR/plan.diff" <(tr -d '\r' < "$H/plan.attendu.diff") | cut -c1-200 | head -8; fails=$((fails + 1))
			fi ;;
		courttrace-*) # interrupteur coupé : le film long, image par image, identique à celui du code d'avant
			v="$(vue "${name##*-}")"
			if [ ! -d "$OUTDIR/avant" ]; then
				mkdir "$OUTDIR/avant" && cp -r "$SRC" "$OUTDIR/avant/src"
				rm -f "$OUTDIR/avant/src/shared/Cutscene/Plan.luau" "$OUTDIR/avant/src/client/Controllers/Cutscene/Effects.luau"
				for f in shared/Cutscene/Stage.luau shared/Config/Cutscene.luau shared/Net/Definitions.luau $S/CutsceneService.luau $C/Cutscene/Scene.luau $C/CutsceneController.luau $C/BatController.luau; do
					git -C "$H" show "$AVANT:src/$f" > "$OUTDIR/avant/src/$f" || echo "  ÉCHEC $f introuvable dans $AVANT"
				done
				lit "$OUTDIR/avant/src" > "$OUTDIR/sources.avant.luau"
			fi
			compte "$name" "$(joue "$name" courttrace "$v" 4 on)"
			compte "avant-$name" "$(joue "avant-$name" courttrace "$v" 4 on "" "$OUTDIR/sources.avant.luau")"
			checks=$((checks + 1))
			if ! diff <(grep "^TRACE" "$OUTDIR/$name.out") <(grep "^TRACE" "$OUTDIR/avant-$name.out") > "$OUTDIR/diff.txt"; then
				echo "  ÉCHEC coupé : le film long n'est plus celui d'avant"; head -5 "$OUTDIR/diff.txt" | cut -c1-300; fails=$((fails + 1))
			else echo "  $name : $(grep -c "^TRACE" "$OUTDIR/$name.out") lignes de trace identiques à $AVANT"; fi ;;
		courtdedans-*) k="${name##*-}"; v="${name#courtdedans-}"; compte "$name" "$(joue "$name" courtdedans "$(vue "${v%-*}")" "$k" on)" ;;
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
