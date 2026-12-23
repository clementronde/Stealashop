#!/usr/bin/env bash
# Banc ref1712-v22 (lot REF-1712, 17/12 soir ; décision D4 de Cantin : ouverture v22b et crochetage dans la version de
# référence « si elle passe les vérifications »). Configuration : profil du DEV actuel avec UnboxCamera / UnboxCameraDev à false
# (repli de la clé Configs de la PROD), anciennes ouvertures E2 et offres D2 coupées (ref1712-commun/config.sh).
#   config         les deux copies (vue dev, vue prod) : Réserve coupée, interrupteurs D4 allumés ;
#   lecture        tests.lecture.luau sur la copie dev : qui lit UnboxCamera et les anciennes ouvertures, ordre de
#                  RevealController.begin (film avant tout le reste), chaîne v22b sans ces interrupteurs, renvoi de nuit ;
#   zones          tests.luau du banc cinemav22 (passe on) puis tests.zones.luau, faux Roblox d'a53, copie dev, jeu DEV : films
#                  joués, plafond du serveur ≥ 38,7 s sans les anciennes ouvertures, film dans chaque zone 1 à 6 ;
#   interruptions  tests.interruptions.luau, un lancement par scénario, harnais gelé d'a453 (vrais StoreHeistService,
#                  Reveal/OpenPick, CarryService, GuardService), copie vue prod, jeu hors DEV : départ, mort, nuit, capture,
#                  inventaire plein, plafond, reconnexion, double RevealDone, remplissage : un seul objet, jamais perdu ni doublé.
# MUTANT=<nom> (mutants.sh) : défaut injecté dans les deux copies. Attentes en littéraux.
#   bash run.sh [racine du dépôt] [parties…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
shift || true
PARTS="${*:-config lecture zones interruptions}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc ref1712-v22 (ouverture v22b et crochetage dans le DEV de référence, UnboxCamera coupé)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="${NOTES_BANCS:-$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
A453="$NOTES/a453-banc"
CV="$H/../cinemav22-banc/tests.luau"
for f in "$B53/stubs.luau" "$A453/harnais/avant.luau" "$A453/harnais/apres.luau" "$A453/harnais/head453.luau" "$CV" "$H/../ref1712-commun/config.sh"; do
	[ -f "$f" ] || { echo "$LABEL : mise en place introuvable ($f) : 0 vérification(s), 1 échec(s)"; exit 1; }
done
TMP="${KEEP_TMP:-$(mktemp -d)}"; mkdir -p "$TMP"; [ -z "${KEEP_TMP:-}" ] && trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
ok() { total=$((total + 1)); [ "${VERBOSE:-}" = "1" ] && echo "  ok   $1"; return 0; }
ko() { total=$((total + 1)); failed=$((failed + 1)); echo "  ÉCHEC $1"; }
run() { # $1 étiquette, $2 fichier assemblé, $3 motif de la ligne de bilan
	local out line c f w
	w="$2"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$2")"
	out=$("$LUAU" "$w" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$1] /" | head -30 || true; fi
	line=$(printf '%s\n' "$out" | grep -E "$3" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -12 | sed "s/^/[$1] /"
		echo "  $1 : arrêté avant la fin : 0 vérification(s), 1 échec(s)"
		failed=$((failed + 1))
		return
	fi
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	echo "  $1 : $c vérification(s), $f échec(s)"
	[ "$c" -gt 0 ] || failed=$((failed + 1))
	total=$((total + c))
	failed=$((failed + f))
}
sources() { # $1 racine src, $2 liste de fichiers et de dossiers
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sed 's|^\./||' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
# Mutants (mutants.sh) : remplacement littéral dans une copie ; introuvable = mutant pas posé (code 3).
mutate() { # $1 copie de src
	[ -n "${MUTANT:-}" ] || return 0
	local file from to
	case "$MUTANT" in
	camera) # la v22b dépendrait d'UnboxCamera
		file="client/Controllers/ShelfOpen/CinemaV22Scene.luau"
		from='return features.UnboxCinemaV22 == true or (features.UnboxCinemaV22Dev == true and isDev)'
		to='return (features.UnboxCinemaV22 == true or (features.UnboxCinemaV22Dev == true and isDev)) and (features.UnboxCamera == true or (features.UnboxCameraDev == true and isDev))' ;;
	ordre) # la mise en scène L-768 passerait avant le film
		file="client/Controllers/RevealController.luau"
		from='	beginV22(scene, slotFrame or CFrame.new(at), aisleDir) -- L-912'
		to='	if UnboxCinema and UnboxCinema.Enabled() then beginV22(scene, slotFrame or CFrame.new(at), aisleDir) end -- L-912' ;;
	perte) # objet jamais reposé sur le rayon quand il n'est pas porté
		file="server/Services/StoreHeistService.luau"
		from='	if not carried then
		local reserve = if present then ShelfOpen.ReserveTime else 0'
		to='	if false then
		local reserve = if present then ShelfOpen.ReserveTime else 0' ;;
	double) # objet porté ET reposé sur le rayon
		file="server/Services/StoreHeistService.luau"
		from='		if ok and started == true then
			carried = true'
		to='		if ok and started == true then
			carried = true
			info.ReservedUntil = 0
			info.ReservedUntilServer = 0
			placeItem(slot, info, nil)' ;;
	reserve) # objet d'un joueur parti réservé pour toujours à son compte
		file="server/Services/StoreHeistService.luau"
		from='local reserve = if present then ShelfOpen.ReserveTime else 0'
		to='local reserve = if present then ShelfOpen.ReserveTime else 1e9' ;;
	*) echo "mutant inconnu : $MUTANT"; exit 3 ;;
	esac
	perl -pi -e 's/\r$//' "$1/$file"
	FROM="$from" TO="$to" perl -e 'my $p = shift; open(my $h, "<:raw", $p) or exit 9; local $/; my $s = <$h>; close $h; my $n = ($s =~ s/\Q$ENV{FROM}\E/$ENV{TO}/); exit 7 unless $n; open($h, ">:raw", $p) or exit 9; print $h $s; close $h; exit 0' "$1/$file" || { echo "mutant $MUTANT pas posé dans $file"; exit 3; }
}
DEV="$TMP/src-dev"
PROD="$TMP/src-prod"
bash "$H/../ref1712-commun/config.sh" "$ROOT/src" "$DEV" dev || { echo "$LABEL : copie dev impossible : 0 vérification(s), 1 échec(s)"; exit 1; }
bash "$H/../ref1712-commun/config.sh" "$ROOT/src" "$PROD" prod || { echo "$LABEL : copie prod impossible : 0 vérification(s), 1 échec(s)"; exit 1; }
mutate "$DEV"
mutate "$PROD"

for part in $PARTS; do
	case "$part" in
	config)
		for v in dev prod; do
			F="$TMP/src-$v/shared/Config/Features.luau"
			for x in UnboxCamera RevealOnCrate UnboxChestV5 UnboxCinemaV2 StarterPackAuto AutoOfferQueue; do
				if grep -qE "^	$x = false," "$F" && grep -qE "^	${x}Dev = false," "$F"; then ok "config $v : $x et ${x}Dev à false"; else ko "config $v : $x et ${x}Dev à false"; fi
			done
			for x in UnboxCinemaV22 UnboxCinemaEverywhere CinemaV22AisleFix CinemaV22PlayerSettings UnboxV22Answers1612 UnboxV22Fixes RevealHostFix1612 LockpickOnOpen LockpickSkill PreRollWait RtbfKeysFix; do
				if [ "$v" = dev ]; then want="^	${x}Dev = true,"; else want="^	$x = true,"; fi
				if grep -qE "$want" "$F"; then ok "config $v : $x allumé"; else ko "config $v : $x allumé"; fi
			done
		done
		echo "  config : $total vérification(s), $failed échec(s) (cumul)"
		;;
	lecture)
		OUT="$TMP/lecture.luau"
		{
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
			echo "SOURCES = {}"
			sources "$DEV" "."
			tr -d '\r' < "$H/tests.lecture.luau"
		} > "$OUT"
		run lecture "$OUT" "^banc ref1712-v22 lecture : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
		;;
	zones)
		OUT="$TMP/zones.luau"
		{
			printf -- '--!nocheck\nCV_PASS = "on"\n'
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
			tr -d '\r' < "$B53/stubs.luau"
			sources "$DEV" "shared client/Controllers/ShelfOpen client/Controllers/RevealController.luau"
			echo 'SOURCES["shared/Config/ProductIds.luau"] = "return { IsDev = true, IsTest = false, PurchasesDisabled = true }"'
			tr -d '\r' < "$CV" | grep -v '^summary("banc cinemav22 on")$'
			tr -d '\r' < "$H/tests.zones.luau"
		} > "$OUT"
		run zones "$OUT" "^banc ref1712-v22 zones : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
		;;
	interruptions)
		SERVER_FILES="shared server/Services/BatService.luau server/Services/CarryService.luau server/Services/GuardService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/StatsService.luau server/Services/TruckEventService.luau server/Services/Reveal/OpenPick.luau client/Controllers/BatController.luau client/Controllers/HitController.luau client/Controllers/TruckController.luau"
		BASEF="$TMP/interruptions-base.luau"
		{
			# Faux Humanoid complété : JumpHeight et JumpPower (7,2 et 50, défauts de Roblox), lus à la prise par CarryWeightPhysics (Cantin 21/12).
			perl -0pe 's/(return \{ Health = 100, HipHeight = 2, RigType = "Enum\.HumanoidRigType\.R15", WalkSpeed = 16) \}/$1, JumpHeight = 7.2, JumpPower = 50 }/ or die "ref1712-v22 : faux Humanoid introuvable\n"' "$A453/harnais/avant.luau"
			sources "$PROD" "$SERVER_FILES"
			cat "$A453/harnais/apres.luau" "$A453/harnais/head453.luau"
		} > "$BASEF"
		for sc in ${SCENARIOS:-serie-depart film-depart serie-mort film-mort serie-nuit film-nuit serie-capture film-capture film-plein debut-plein film-plafond film-reconnexion film-double nuit-remplissage}; do
			OUT="$TMP/interruptions-$sc.luau"
			{
				if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
				cat "$BASEF"
				echo "REF_SCENARIO = \"$sc\""
				tr -d '\r' < "$H/tests.interruptions.luau"
			} > "$OUT"
			run "interruptions $sc" "$OUT" "^scénario $sc : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
		done
		;;
	*) echo "partie inconnue : $part"; failed=$((failed + 1)) ;;
	esac
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
