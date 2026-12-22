#!/usr/bin/env bash
# Banc debut2212 (Cantin 22/12, sujets de Clément L-977 points 1 et 3, L-979 point 1) : Features.TutorialGiftEarly, EarlyPrices,
# Zone2Sign, Zone3Sign. Vrai code, attentes en littéraux.
#   valeurs  vrais Config/* : allumé (prix 6b, poids, panneaux 3 000 et 300 000, rampe, cadeau) et coupé (les valeurs d'avant, au nombre près) ;
#            conversion des profils (EconomyProfile) identique ; Open Now de 180 s ;
#   fuite    vrais ChaseLaw et ChaseRamp (tools/ironix/poursuite/rampe-zone2.luau) : au panneau la fuite réussit, dessous non ;
#   fuite3   la même course en zone 3, panneau 300 000 ;
#   tuto     vrai TutorialService (mise en place de tutogift) : don au premier encaissement, une fois, tous les chemins ; coupé :
#            rien avant la fin ;
#   sol      vrai UnboxService (harnais de clicpose) : PlaceLocked, compte à rebours, refus.
#   bash run.sh [racine du dépôt]   PARTIES="valeurs fuite fuite3 tuto sol" ; VERBOSE=1 ; MUTATION=<nom> (mutants.sh)
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc debut2212"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
grep -q "TutorialGiftEarly = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null || { echo "$NAME : arbre sans TutorialGiftEarly : 0 vérification(s), 1 échec(s)"; exit 1; }
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
total_c=0; total_f=0
rate() { echo "$NAME : $1 : 0 vérification(s), 1 échec(s)"; exit 1; }

# Copie du dépôt : les mutations n'y touchent jamais l'original.
mkdir -p "$T/repo/tools/ironix/bancs"
cp -r "$ROOT/src" "$T/repo/src"
cp -r "$ROOT/tools/ironix/commun" "$ROOT/tools/ironix/poursuite" "$T/repo/tools/ironix/"
[ -e "$ROOT/tools/ironix/sortie-v1-candidate.changements.tsv" ] && cp "$ROOT/tools/ironix/sortie-v1-candidate.changements.tsv" "$T/repo/tools/ironix/"
if [ -f "$ROOT/.git" ]; then cp "$ROOT/.git" "$T/repo/.git"; elif [ -d "$ROOT/.git" ]; then echo "gitdir: $(cd "$ROOT/.git" && pwd)" > "$T/repo/.git"; fi
SRC="$T/repo/src"
if [ -n "${MUTATION:-}" ]; then
	case "$MUTATION" in
		prix) f=shared/Config/Economy.luau; a='Crowbar = 600_000'; b='Crowbar = 1_900_000' ;;
		conversion) f=shared/Config/Economy.luau; a='local ACTIVE_WEIGHT_V2: Table = if EARLY then overlay(TABLE_2_WEIGHT_V2, EARLY_PRICES) else TABLE_2_WEIGHT_V2'; b="$a"$'\nTABLE_2_WEIGHT_V2 = ACTIVE_WEIGHT_V2' ;;
		rampe) f=shared/Config/Chase.luau; a='Chase.V3.Ramp.Zones[2] = true'; b='Chase.V3.Ramp.Zones[2] = nil' ;;
		avance) f=shared/Config/Chase.luau; a='AtPanel = 18, Slope = 260'; b='AtPanel = 1, Slope = 260' ;;
		pente) f=shared/Config/Chase.luau; a='AtPanel = 18, Slope = 260'; b='AtPanel = 18, Slope = 20' ;;
		seuil) f=shared/Config/Zones.luau; a='local ZONE2_SIGN_SPEED = 3_000'; b='local ZONE2_SIGN_SPEED = 5_000' ;;
		seuil3) f=shared/Config/Zones.luau; a='local ZONE3_SIGN_SPEED = 300_000'; b='local ZONE3_SIGN_SPEED = 1_600_000' ;;
		double) f=server/Services/TutorialService.luau; a=$'\tif gifted(data, GIFT_END) then\n\t\treturn false\n'; b=$'\tif false then\n\t\treturn false\n' ;;
		attente) f=server/Services/TutorialService.luau; a='session.step >= STEP_TRAIN and not gifted'; b='session.step >= STEP_SHIELD and not gifted' ;;
		bloque) f=server/Services/TutorialService.luau; a='== placed and not lockedGift(entry) then'; b='== placed then' ;;
		heure) f=server/Services/UnboxService.luau; a=$'\tentry.Spot = spotFrom(session.plot, floor :: Vector3)\n'; b=$'\tentry.UnlockAt = serverNow() + 20\n\tentry.Spot = spotFrom(session.plot, floor :: Vector3)\n' ;;
		index) f=shared/Config/AuraMerge.luau; a='type(kept) == "number" then kept'; b='false then kept' ;;
		promesse) f=server/Services/TutorialService.luau; a='if Tutorial.V5.Gift.Promised[itemId] then'; b='if itemId == Tutorial.V5.Gift.ItemId then' ;;
		volable) f=server/Services/TutorialService.luau; a='if not inTutorial and not (safe and protected == true) then'; b='if false then' ;;
		*) rate "mutation inconnue $MUTATION" ;;
	esac
	A="$a" R="$b" perl -0pi -e 's/\r//g; my $n = () = /\Q$ENV{A}\E/g; die "motif trouvé $n fois\n" unless $n == ($ENV{MUTATION} eq "double" ? 1 : 1); s/\Q$ENV{A}\E/$ENV{R}/' "$SRC/$f" || rate "mutation $MUTATION non appliquée"
	NAME_FIN=" (mutation : $MUTATION)"
fi

joue() { # $1 étiquette, $2 fichier
	local out line c f
	out=$("$LUAU" "$(cygpath -w "$2")" 2>&1)
	bilan "$1" "$out"
}
bilan() { # $1 étiquette, $2 sortie
	local line c f
	line=$(printf '%s\n' "$2" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$2" | tail -20 | sed "s/^/[$1] /"; echo "[$1] arrêté avant la fin"; total_f=$((total_f + 1)); return; fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$2"; else printf '%s\n' "$2" | grep -E "ÉCHEC|ERREUR" | sed "s/^/[$1] /" | head -30 || true; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $1 : $c vérification(s), $f échec(s)"
	total_c=$((total_c + c)); total_f=$((total_f + f))
}
sources() { # $@ = chemins sous src
	(cd "$SRC" && find "$@" -name '*.luau' | sort) | while read -r f; do printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'; done
}
regle() { sed -i "s/^\t$2 = [a-z]*,/\t$2 = $3,/; s/^\t$2Dev = [a-z]*,/\t$2Dev = $3,/" "$1"; grep -qE "^\s$2 = $3," "$1" || rate "$2 pas mis à $3"; }
[ "${VERBOSE:-}" = "1" ] && V="VERBOSE = true" || V="VERBOSE = false"

for partie in ${PARTIES:-valeurs fuite fuite3 tuto sol}; do case "$partie" in
valeurs)
	{ echo "--!nocheck"; echo "$V"; echo "SOURCES = {}"; sources shared; tr -d '\r' < "$H/valeurs.luau"; } > "$T/valeurs.luau"
	joue valeurs "$T/valeurs.luau" ;;
fuite|fuite3)
	LUAU_REEL="$LUAU"
	# rampe-zone2.sh assemble et lance ; ici un faux luau garde le fichier assemblé.
	printf '#!/usr/bin/env bash\ncp "$(cygpath -u "$1")" "%s"\n' "$T/fuite.assemble" > "$T/garde.sh"; chmod +x "$T/garde.sh"
	ZONE=$([ $partie = fuite3 ] && echo 3 || echo 2) LUAU="$T/garde.sh" bash "$T/repo/tools/ironix/poursuite/rampe-zone2.sh"
	[ -s "$T/fuite.assemble" ] || rate "rampe-zone2.sh sans sortie"
	{ sed 's/^if TESTS then$/if true then/; s/^OPTIONS = {/'"$V"'\nOPTIONS = {/' "$T/fuite.assemble" | awk '/^if true then$/ { exit } { print }'; tr -d '\r' < "$H/$partie.luau"; } > "$T/fuite.luau"
	LUAU="$LUAU_REEL"; joue $partie "$T/fuite.luau" ;;
tuto)
	A28="$NOTES/a169-banc/autres-bancs/a28"; A121="$NOTES/a121-banc"; A124="$NOTES/a124-banc"; PRE="$ROOT/tools/ironix/bancs/tutov5-banc/pre.luau"
	for f in "$A28/stubs.luau" "$A28/ext.luau" "$A28/ext28.luau" "$A28/tests.luau" "$A121/bot.luau" "$A124/bot-extra.luau" "$PRE"; do [ -f "$f" ] || rate "mise en place introuvable ($f)"; done
	for passe in on off; do
		O="$T/tuto.$passe.luau"
		{
			[ "${VERBOSE:-}" = "1" ] && echo "VERBOSE = true"
			cat "$A28/stubs.luau" "$A28/ext.luau" "$A28/ext28.luau"
			sources shared server/Services/TutorialService.luau client/Controllers/TutorialController.luau
			awk -v bot="$A121/bot.luau" -v extra="$A124/bot-extra.luau" -v pre="$PRE" '/^print\("== A\. Config\/Tutorial"\)/ { exit } /^-+ démarrage/ { while ((getline line < bot) > 0) print line; while ((getline line < extra) > 0) print line; while ((getline line < pre) > 0) print line } { print }' "$A28/tests.luau"
			echo "PASSE = \"$passe\""
			tr -d '\r' < "$H/tuto.luau"
		} > "$O"
		for i in TutorialSkipInStudio BotShop; do sed -i "s/^\t$i = true,/\t$i = false,/" "$O"; done
		for i in TutorialV3 WeaponsV2 AurasRemoved TutorialV4 TutorialTrain5 TutorialBatLater TutorialSpawnSafe ItemsV3 TutorialSecondBoxLuck TutorialV5 TutorialV7 TutorialGiftMessage; do
			sed -i "s/^\t$i = false,/\t$i = true,/" "$O"; done
		[ $passe = on ] && regle "$O" TutorialGiftEarly true || regle "$O" TutorialGiftEarly false
		joue "tuto $passe" "$O"
	done ;;
sol)
	mkdir -p "$T/sol"; cp "$ROOT/tools/ironix/bancs/clicpose-banc/run.sh" "$T/sol/run.sh"
	cp "$ROOT/tools/ironix/bancs/poseauto-banc/dedans/pre.luau" "$T/sol/pre.luau"; cp "$H/sol/tests.luau" "$T/sol/tests.luau"
	out=$(CLICPOSE_PASSES=on bash "$T/sol/run.sh" "$T/repo" 2>&1)
	bilan sol "$(printf '%s\n' "$out" | grep -v '^  on :')" ;;
esac; done
echo "$NAME : $total_c vérification(s), $total_f échec(s)${NAME_FIN:-}"
exit $((total_f > 0 || total_c == 0))
