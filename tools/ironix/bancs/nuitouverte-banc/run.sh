#!/usr/bin/env bash
# Banc nuitouverte (Cantin 23/12, L-1024 ; Features.NightStreetOpen / …Dev) : la nuit, la rue reste ouverte, on y braque comme le
# jour, et les magasins PNJ sont remis à neuf aux deux passages.
#   monde.luau     vrais NightCycleService, StoreHeistService, Heist/NightReset, WindowService, CarryService, GuardService,
#                  FeaturedStoreService (mise en place a36z, comme nuitnettoie et vedette) : passes on, vitrine, off ;
#   services.luau  les vraies fonctions de nuit de chaque autre service, prises dans son fichier : camion, fourgon, Fortune
#                  Tower, événements, colline, pluie, potions, passants, témoins, foule, déguisement, admin, tuto ; astuce
#                  de l'écran de chargement ; allumé et coupé ;
#   tuto.luau      vrai TutorialService et joueur automatique du banc dixminutes, qui ne suit que la consigne : la première nuit
#                  tombe à toutes les secondes du premier vol ; il avance comme sans nuit. Passes tuto-on, tuto-off.
# Ne démontre pas : le ressenti d'une nuit à plusieurs, le rendu.
#   bash run.sh [racine] [passes…]   VERBOSE=1 ; MUTATION=<nom> (mutants.sh)
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; ROOT="${ROOT%/src}"; shift || true
PASSES="${*:-on vitrine off services tuto-on tuto-off}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
NAME="banc nuitouverte"
B="${NOTES_BANCS:-}"
if [ -z "$B" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && B="$d"; done
fi
rate() { echo "$NAME : $1 : 0 vérification(s), 1 échec(s)"; exit 1; }
if ! grep -q "NightStreetOpen = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "$NAME : SAUTÉ, Features.NightStreetOpen absent (0 vérification(s), 0 échec(s))"; exit 0
fi
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
cp -r "$ROOT/src" "$T/src"; SRC="$T/src"
[ -n "${MUTATION:-}" ] && { bash "$H/mutants.sh" poser "$MUTATION" "$SRC" || rate "mutation $MUTATION non appliquée"; }
total_c=0; total_f=0
[ "${VERBOSE:-}" = 1 ] && V="VERBOSE = true" || V="VERBOSE = false"
sources() { # <fichiers…>
	(cd "$SRC" && find "$@" -name '*.luau' | sort) | awk -v root="$(cygpath -m "$SRC")" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
bilan() { # <étiquette> <sortie>
	local line c f
	line=$(grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$2" | tail -1)
	if [ -z "$line" ]; then grep -v '^TRAME' "$2" | tail -20 | sed "s/^/[$1] /"; echo "[$1] arrêté avant la fin"; total_f=$((total_f + 1)); return; fi
	if [ "${VERBOSE:-}" = 1 ]; then grep -v '^TRAME' "$2"; else grep -E "ÉCHEC|ERREUR|texte interdit" "$2" | sed "s/^/[$1] /" | head -40; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $1 : $c vérification(s), $f échec(s)"
	total_c=$((total_c + c)); total_f=$((total_f + f))
}
monde() { # <scénario>
	local Z="$B/a426-banc/autres-bancs/a36z" s
	local f=(shared server/Services/Heist)
	for s in AntiCheat Carry Stats StoreHeist Window Tool Bat Guard Plot Training PvP Display NightCycle FeaturedStore; do f+=("server/Services/${s}Service.luau"); done
	{
		echo "$V"
		cat "$Z/stubs.luau" "$Z/ext29.luau" "$Z/ext36.luau"
		sources "${f[@]}"
		[ -f "$B/a147-banc/retour-base-actif.luau" ] && cat "$B/a147-banc/retour-base-actif.luau"
		cat "$B/a134-banc/levier-force.luau" "$B/a134-banc/coups-en-rafale.luau" "$B/a103-banc/ancien-deroule.luau"
		echo "SCENARIO = \"$1\""
		cat "$Z/setup.luau"
		tr -d '\r' < "$H/monde.luau"
	} > "$T/monde.luau"
	timeout 500 "$LUAU" "$(cygpath -w "$T/monde.luau")" > "$T/$1.out" 2>&1
}
services() {
	{
		echo "$V"; echo "SOURCES = {}"
		sources server/Services/{TruckEvent,ArmoredVan,FortuneTower,EventActions,Hill,ItemRain,Potion,Passerby,Witness,Disguise,Admin,Tutorial}Service.luau client/Controllers/WitnessCrowdController.luau first
		tr -d '\r' < "$H/services.luau"
	} > "$T/services.luau"
	"$LUAU" "$(cygpath -w "$T/services.luau")" > "$T/services.out" 2>&1
}
tuto() { # <on|off> : assemblage de dixminutes-banc/run.sh (serveur), passe « on » (TutoAfterGuide, TutoFixes2212)
	local A28="$B/a169-banc/autres-bancs/a28" R="$ROOT/tools/ironix/bancs" e=() i
	[ -f "$A28/tests.luau" ] || rate "mise en place a28 introuvable"
	{
		echo "$V"
		cat "$A28/stubs.luau" "$A28/ext.luau" "$A28/ext28.luau"
		sources shared server/Services/TutorialService.luau client/Controllers/TutorialController.luau
		awk -v bot="$B/a121-banc/bot.luau" -v extra="$B/a124-banc/bot-extra.luau" -v pre="$R/tutov5-banc/pre.luau" '/^print\("== A\. Config\/Tutorial"\)/ { exit } /^-+ démarrage/ { while ((getline line < bot) > 0) print line; while ((getline line < extra) > 0) print line; while ((getline line < pre) > 0) print line } { print }' "$A28/tests.luau"
		echo 'PASSE = "on"'; echo 'ECRIRE = {}'; echo "OUVERTE = $([ "$1" = on ] && echo true || echo false)"
		# Le joueur automatique, sans ses parties ; rue ouverte : ni renvoi chez lui, ni remise à neuf sous ses pieds.
		tr -d '\r' < "$R/dixminutes-banc/serveur.luau" | awk '/^print\(`== A\. compte neuf/ { exit } { print }' \
			| perl -0777 -pe 's/if j\.absent == nil then\n(\t+)if CARRY\[j\.p\] then range\(\) end/if j.absent == nil and not OUVERTE then\n$1if CARRY[j.p] then range() end/ or die "renvoi introuvable"; s/for _, name in \{ SUP, KIO \} do closeStore\(name\)(.*?) end\n(\t+)setPhase\("Night"\)/for _, name in { SUP, KIO } do if not (OUVERTE and occupe(j, name)) then closeStore(name)$1 end end\n$2setPhase("Night")/ or die "remplissage introuvable"; s/local function partie\(/local function occupe(j, name) return j.absent == nil and (j.p:GetAttribute("StealthStore") == name or CARRY[j.p] ~= nil or j.boite ~= nil or FERME[name] ~= nil) end\nlocal function partie(/ or die "partie introuvable"'
		tr -d '\r' < "$H/tuto.luau"
	} > "$T/tuto.luau"
	r() { e+=(-e "s/^\t$1 = [a-z]*,/\t$1 = $2,/" -e "s/^\t$1Dev = [a-z]*,/\t$1Dev = $2,/"); }
	for i in TutorialSkipInStudio BotShop TutoRewardScreen TutorialShort; do r $i false; done
	for i in TutorialV3 WeaponsV2 AurasRemoved TutorialV4 TutorialTrain5 TutorialBatLater TutorialSpawnSafe ItemsV3 TutorialSecondBoxLuck TutorialV5 TutorialV5Fix TutorialV7 TutorialGiftMessage TutorialGiftEarly TutoHotbarOnSafe TutoJumpHint TutoAfterGuide TutoFixes2212 TutoGiftMeasures; do r $i true; done
	sed -i "${e[@]}" "$T/tuto.luau"
	timeout 500 "$LUAU" "$(cygpath -w "$T/tuto.luau")" > "$T/tuto-$1.out" 2>&1
}
for nom in $PASSES; do
	case "$nom" in
		on|off|vitrine) monde "$nom" ;;
		services) services ;;
		tuto-*) tuto "${nom#tuto-}" ;;
		*) rate "passe inconnue $nom" ;;
	esac
	bilan "$nom" "$T/$nom.out"
done
echo "$NAME : $total_c vérification(s), $total_f échec(s)${MUTATION:+ (mutation : $MUTATION)}"
exit $((total_f > 0 || total_c == 0))
