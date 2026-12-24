#!/usr/bin/env bash
# Banc dixminutes (lot dix-minutes, 22/12 ; Features.TutoAfterGuide, TutoFixes2212, TutoGiftMeasures) : les 10 premières minutes.
#   serveur.luau  vrai TutorialService (mise en place d'a28, comme debut2212) : un joueur qui ne suit QUE la consigne, 12 minutes ;
#                 nuit à chaque quart de minute, départ et mort à chaque étape, magasins vidés, anciens joueurs ;
#   ecran.luau    vrais TutorialV4Controller et TreadmillGoalController rejouant ces parties : ce qui est écrit à l'écran, seconde
#                 par seconde, sans trou de plus de 10 s ni aller-retour, une seule consigne à la fois.
#   starter.luau  vrai MonetizationService (mise en place de retour2212) : le Starter Pack ne s'ouvre seul qu'une fois le Hoverboard
#                 exposé (StarterPackAfterGift) ; passes starter, starteroff (coupé), startertard (TutorialGiftEarly éteint).
# Passes : on (les trois), court (les trois et TutorialShort), guide, fixes (seuls), off (les trois coupés).
#   bash run.sh [racine] [passes…]   VERBOSE=1 ; LISTE=1 : la consigne seconde par seconde (VOIR=<partie> : une autre aussi) ;
#   MUTATION=<nom> (mutants.sh) ; BASE=<racine d'un autre arbre> : passe off identique, serveur et écran, trame par trame.
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; shift || true
PASSES="${*:-on court guide fixes off starter starteroff startertard}"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc dixminutes"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
rate() { echo "$NAME : $1 : 0 vérification(s), 1 échec(s)"; exit 1; }
grep -q "TutoAfterGuide = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null || rate "arbre sans TutoAfterGuide"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
cp -r "$ROOT/src" "$T/src"; SRC="$T/src"
[ -n "${MUTATION:-}" ] && { bash "$H/mutants.sh" poser "$MUTATION" "$SRC" || rate "mutation $MUTATION non appliquée"; }
A28="$NOTES/a169-banc/autres-bancs/a28"; A121="$NOTES/a121-banc"; A124="$NOTES/a124-banc"; PRE="$ROOT/tools/ironix/bancs/tutov5-banc/pre.luau"
COURT_TESTS="$ROOT/tools/ironix/bancs/tutocourt2212-banc/tests.luau"
for f in "$A28/stubs.luau" "$A28/ext.luau" "$A28/ext28.luau" "$A28/tests.luau" "$A121/bot.luau" "$A124/bot-extra.luau" "$PRE" "$COURT_TESTS"; do [ -f "$f" ] || rate "mise en place introuvable ($f)"; done
total_c=0; total_f=0
[ "${VERBOSE:-}" = 1 ] && V="VERBOSE = true" || V="VERBOSE = false"
sources() { # <src> <fichiers…>
	local s="$1"; shift
	(cd "$s" && find "$@" -name '*.luau' | sort) | awk -v root="$(cygpath -m "$s")" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
regler() { # <fichier> <passe>
	local i e=()
	r() { e+=(-e "s/^\t$1 = [a-z]*,/\t$1 = $2,/" -e "s/^\t$1Dev = [a-z]*,/\t$1Dev = $2,/"); }
	for i in TutorialSkipInStudio BotShop TutoRewardScreen TutoNoJump; do r $i false; done # TutoNoJump allumé (L-1037) : banc tutosaut
	for i in TutorialV3 WeaponsV2 AurasRemoved TutorialV4 TutorialTrain5 TutorialBatLater TutorialSpawnSafe ItemsV3 TutorialSecondBoxLuck TutorialV5 TutorialV5Fix TutorialV7 TutorialGiftMessage TutorialGiftEarly TutoHotbarOnSafe TutoJumpHint; do r $i true; done
	r TutorialShort "$([ "$COURT" = 1 ] && echo true || echo false)"
	r TutoAfterGuide "$([ "$2" = on ] || [ "$2" = guide ] && echo true || echo false)"
	r TutoFixes2212 "$([ "$2" = on ] || [ "$2" = fixes ] && echo true || echo false)"
	r TutoGiftMeasures "$([ "$2" = off ] && echo false || echo true)"
	sed -i "${e[@]}" "$1"
}
bilan() { # <étiquette> <fichier de sortie>
	local line c f
	line=$(grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$2" | tail -1)
	if [ -z "$line" ]; then grep -vE '^TRAME|^VU' "$2" | tail -20 | sed "s/^/[$1] /"; echo "[$1] arrêté avant la fin"; total_f=$((total_f + 1)); return; fi
	if [ "${VERBOSE:-}" = 1 ]; then grep -vE '^TRAME|^LISTE|^VU' "$2"; else grep -E "ÉCHEC|ERREUR" "$2" | sed "s/^/[$1] /" | head -30; fi
	[ "${LISTE:-}" = 1 ] && grep '^LISTE' "$2"
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $1 : $c vérification(s), $f échec(s)"
	total_c=$((total_c + c)); total_f=$((total_f + f))
}
serveur() { # <src> <passe> <sortie>
	{
		echo "$V"
		cat "$A28/stubs.luau" "$A28/ext.luau" "$A28/ext28.luau"
		sources "$1" shared server/Services/TutorialService.luau client/Controllers/TutorialController.luau
		awk -v bot="$A121/bot.luau" -v extra="$A124/bot-extra.luau" -v pre="$PRE" '/^print\("== A\. Config\/Tutorial"\)/ { exit } /^-+ démarrage/ { while ((getline line < bot) > 0) print line; while ((getline line < extra) > 0) print line; while ((getline line < pre) > 0) print line } { print }' "$A28/tests.luau"
		echo "PASSE = \"$2\""
		echo "ECRIRE = { \"trajet\", \"sac\", \"nuit5\", \"nuit35\", \"nuit65\", \"nuit155\", \"nuit200\", \"nuit260\", \"nuit320\", \"nuit380\", \"part TakeGift\", \"mort TakeGift\", \"part étape 10\", \"mort Train\", \"vide2\", \"vide3\" }"
		tr -d '\r' < "$H/serveur.luau"
	} > "$T/serveur.luau"
	regler "$T/serveur.luau" "$2"
	"$LUAU" "$(cygpath -w "$T/serveur.luau")" > "$3" 2>&1
}
ecran() { # <src> <passe> <sortie du serveur> <sortie>
	{
		printf -- '--!nocheck\n%s\nPASS = "off"\nTRACE = false\nPASSE = "%s"\nCOURT = %s\nSOURCES = {}\nVOIR = "%s"\n' "$V" "$2" "$([ "$COURT" = 1 ] && echo true || echo false)" "${VOIR:-}"
		sources "$1" shared client/Controllers/TutorialV4Controller.luau client/Controllers/TreadmillGoalController.luau
		awk '/^local HOME, STREET/ { exit } { print }' "$COURT_TESTS" | tr -d '\r'
		echo "V, SCENES = vec, {}"
		grep '^TRAME|' "$3" | sed 's/^TRAME|//'
		tr -d '\r' < "$H/ecran.luau"
	} > "$T/ecran.luau"
	regler "$T/ecran.luau" "$2"
	"$LUAU" "$(cygpath -w "$T/ecran.luau")" > "$4" 2>&1
}
starter() { # <src> <scénario> <sortie> : assemblage de retour2212-banc/run.sh (scenario)
	local R="$ROOT/tools/ironix/bancs" B="$NOTES/a150-banc/autres-bancs/a53-banc" x f=()
	for x in RewardService GroupGiftService InventoryService IndexService MonetizationService DataService DisplayService PlotService TrainingService UnboxService StatsService ToolService ShopService NotificationService FunnelService; do f+=("server/Services/$x.luau"); done
	for x in RewardsController.luau StarterPackOfferController.luau NotificationController.luau HelpInviteController.luau UnlockBannerController.luau TreadmillAdController.luau UI UnboxController.luau InventoryController.luau Unbox; do [ -e "$1/client/Controllers/$x" ] && f+=("client/Controllers/$x"); done
	{
		printf 'SCENARIO = "%s"\n%s\n' "$2" "$V"
		tr -d '\r' < "$R/l884-banc/stub.luau"; tr -d '\r' < "$R/retour2212-banc/stub.luau"
		cat "$B/stubs.luau" "$B/ext29.luau" "$B/ext38.luau" "$B/ext46.luau" "$B/stub-anticheat.luau" "$B/ext51.luau" "$B/ext53.luau"
		sources "$1" shared "${f[@]}"
		cat "$B/features.luau" "$B/setup51.luau" "$B/setup53.luau" "$NOTES/a166-banc/setup166.luau"
		tr -d '\r' < "$R/retour2212-banc/tests.luau" | awk '/^if SCENARIO == "vides" then/ { exit } { print }'
		tr -d '\r' < "$H/starter.luau"
	} > "$T/starter.luau"
	local e=()
	r() { e+=(-e "s/^\t$1 = [a-z]*,/\t$1 = $2,/" -e "s/^\t$1Dev = [a-z]*,/\t$1Dev = false,/"); }
	for x in Traps Bodyguards DoorGuard CameraRadar Cameras StarterPackAuto StarterPackAfterCash AutoOfferQueue OneOfferAtATime RobuxShop Analytics; do r $x true; done
	r StarterPackAfterGift "$([ "$2" = off ] && echo false || echo true)"
	r TutorialGiftEarly "$([ "$2" = tard ] && echo false || echo true)"
	sed -i -E -e "s/^(\t\tContentProvider = ContentProvider,)\r?$/\1 GroupService = GroupServiceStub, AvatarEditorService = AvatarEditorStub, MemoryStoreService = MemoryStoreStub, ExperienceNotificationService = OptInStub, AnalyticsService = AnalyticsStub,/" -e "s/^(\t)GroupId = 0,/\1GroupId = 777,/" "$T/starter.luau"
	sed -i "${e[@]}" "$T/starter.luau"
	"$LUAU" "$(cygpath -w "$T/starter.luau")" > "$3" 2>&1
}
for nom in $PASSES; do
	case "$nom" in starter*)
		x="${nom#starter}"; starter "$SRC" "${x:-on}" "$T/$nom.out"; bilan "$nom" "$T/$nom.out"; continue ;;
	esac
	passe=$nom; COURT=0; [ "$nom" = court ] && { passe=on; COURT=1; }
	serveur "$SRC" "$passe" "$T/serveur.$passe.out"
	bilan "serveur $nom" "$T/serveur.$passe.out"
	[ "${SANS_ECRAN:-}" = 1 ] || { ecran "$SRC" "$passe" "$T/serveur.$passe.out" "$T/ecran.$passe.out"; bilan "écran $nom" "$T/ecran.$passe.out"; }
	if [ "$passe" = off ] && [ -n "${BASE:-}" ]; then
		pareil() { # <quoi> <motif> <avant> <maintenant>
			local a; a=$(grep -c "^$2" "$3")
			if [ "$a" -gt 1000 ] && cmp -s <(grep "^$2" "$3") <(grep "^$2" "$4"); then echo "  coupé = avant, $1 : $a trames identiques"; total_c=$((total_c + 1)); else echo "ÉCHEC : coupé, $1 : trames différentes de l'arbre de départ ($a)"; total_f=$((total_f + 1)); fi
		}
		serveur "${BASE%/src}/src" off "$T/base.out"; pareil serveur 'TRAME|' "$T/base.out" "$T/serveur.off.out"
		ecran "${BASE%/src}/src" off "$T/base.out" "$T/ebase.out"; pareil écran 'VU|' "$T/ebase.out" "$T/ecran.off.out"
	fi
done
echo "$NAME : $total_c vérification(s), $total_f échec(s)${MUTATION:+ (mutation : $MUTATION)}"
exit $((total_f > 0 || total_c == 0))
