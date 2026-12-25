#!/usr/bin/env bash
# Banc finitions2412 (24/12 ; L-1039, L-980, L-1042 point 10 ; Features.PadFixes2412, PressedTabText, CashShortOffer). Attentes en littéraux.
#   on / off        vrais CashShortController, RobuxShopController (écran v38 et monde du banc boutiquev38), GamepadController,
#                   FeedbackController, EventPillsController, Shared/Gamepad, Motion, HudMask, PanelFocus, sur le faux Roblox d'a39 : la
#                   petite boutique UI_CashShop (packs de la boutique v38, prix centrés, ouverture, achat au clic seulement), puis elle, la boîte aux
#                   lettres, la bulle des pastilles et les aides des touches à la souris, au doigt et à la manette ; off : PadFixes2412
#                   coupé, comme avant ;
#   onglets, ongletsoff   vraie vue des chances (RobuxShop/ChanceView, monde du banc oddsfix) et UI/PressedState : le texte de l'onglet
#                   choisi descend avec son bouton ; Feedback et Upgrades : rien ne change ;
#   tele, teleoff   vrais TvPositionController, HudDevice, EventTopController, EventTop/View et Under (monde du banc eventtop) : les cinq
#                   TvPosition du 24/12, UI_EventTop et UI_Announce sous la marge télé ; PC et téléphone : rien.
# Mutants : mutants.sh (MUTANT=<nom>, posé sur une copie de src par mutant.pl).
#   bash run.sh [racine du dépôt] [parties…]   VERBOSE=1 : lignes ok
# Entrées du lanceur :
#   "finitions2412:$REPO/tools/ironix/bancs/finitions2412-banc/run.sh:$REPO"
#   "finitions2412mut:$REPO/tools/ironix/bancs/finitions2412-banc/mutants.sh:$REPO"
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASEDIR="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASEDIR="$(cygpath -u "$BASEDIR")"
	NOTES=""
	for d in "$BASEDIR"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
PARTS="${*:-on off onglets ongletsoff tele teleoff}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc finitions2412 (carte d'argent, manette, marges télé, onglets)"
A39="$NOTES/a164-banc/autres-bancs/a39-banc"; BANCS="$ME/.."
if [ ! -f "$A39/stubs.luau" ]; then echo "$LABEL : faux Roblox introuvable ($NOTES) : 0 vérification(s), 1 échec(s)"; exit 1; fi
if ! grep -q "^	PadFixes2412 = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then echo "$LABEL : SAUTÉ, pas de Features.PadFixes2412 : 0 vérification(s), 0 échec(s)"; exit 0; fi
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total=0; failed=0
SRC="$ROOT/src"
if [ -n "${MUTANT:-}" ]; then
	cp -r "$ROOT/src" "$TMP/src"; SRC="$TMP/src"
	if ! perl "$ME/mutant.pl" "$MUTANT" "$SRC"; then echo "  mutant $MUTANT pas posé"; echo "$LABEL : 0 vérification(s), 1 échec(s)"; exit 1; fi
fi
sources() { # <chemins sous src>
	(cd "$SRC" && find $1 -name '*.luau' 2>/dev/null | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
boutique() { # <passe>
	printf -- '--!nocheck\nBV38_PASS = "v38"\nBV38_MUTANT = 0\nSS_TEXT_SERVICE = {}\nFIN_PASS = "%s"\n' "$1"
	[ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
	cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 TextService = SS_TEXT_SERVICE,/'
	sources "shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/HudMenuController.luau client/Controllers/RobuxShop client/Controllers/RobuxShopController.luau client/Controllers/CashShortController.luau client/Controllers/GamepadController.luau client/Controllers/FeedbackController.luau client/Controllers/EventPillsController.luau"
	cat "$NOTES/a208-banc/common.luau"
	tr -d '\r' < "$BANCS/boutiquev38-banc/pre.luau"
	tr -d '\r' < "$BANCS/argentmanque-banc/boutiques.luau"
	tr -d '\r' < "$ME/pre.luau"
	cat "$A39/setup.luau"
	tr -d '\r' < "$BANCS/boutiquev38-banc/tests.luau" | sed '/aucune fenêtre sans clic/q' | sed 's/^startClient()$/FIN_AVANT()\nstartClient()/'
	tr -d '\r' < "$ME/tests.luau"
}
onglets() { # <passe>
	printf -- '--!nocheck\nFIN_PASS = "%s"\n' "$1"
	[ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
	cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau"
	sources "shared client/Controllers/UI client/Controllers/RobuxShop client/Controllers/HudController.luau client/Controllers/RobuxShopController.luau"
	cat "$NOTES/a208-banc/common.luau"
	echo 'VARIANTE = "l970"'
	tr -d '\r' < "$BANCS/oddsfix-banc/pre.luau"
	printf 'if FIN_PASS == "on" then turnOn("PressedTabText") else turnOff("PressedTabText") end\nturnOff("PressedTabTextDev")\n'
	cat "$A39/setup.luau"
	tr -d '\r' < "$ME/faces.luau"
	tr -d '\r' < "$BANCS/oddsfix-banc/tests.luau" | sed '/^-* A interrupteurs/,$d' | sed 's/^startClient()$/FIN_FACES()\nstartClient()/'
	tr -d '\r' < "$ME/onglets.luau"
}
tele() { # <passe>
	printf 'FIN_PASS = "%s"\nVERBOSE = %s\nSOURCES = {}\n' "$1" "$([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"
	sources "shared client/Controllers/UI/HudMask.luau client/Controllers/UI/TopSlot.luau client/Controllers/UI/TopSpace.luau client/Controllers/UI/HudDevice.luau client/Controllers/EventTop client/Controllers/EventTopController.luau client/Controllers/EventPillsController.luau client/Controllers/TvPositionController.luau server/Services/EventTopService.luau"
	tr -d '\r' < "$BANCS/eventtop-banc/monde.luau" | perl -pe 's/^\tlocal bar = if opts\.console then 0 else 58$/\tlocal bar = opts.bar or (if opts.console then 0 else 58)/; s/GetInsetArea = function\(\) return \{ Min = Vector2\.new\(0, -bar\), Max = Vector2\.new\(W\.w, W\.h - bar\), Width = W\.w, Height = W\.h \} end/GetInsetArea = function(_, insets) return ZONE_SURE(W, bar, insets) end/; s/^U2\.__index = U2$/U2.__index = U2\nU2.__add = function(a, b) return UDim2.new(a.X.Scale + b.X.Scale, a.X.Offset + b.X.Offset, a.Y.Scale + b.Y.Scale, a.Y.Offset + b.Y.Offset) end/; s/banc eventtop : /banc tele : /; s/^\tif opts\.start then opts\.start\(W\) end$/\tW.tvModule = controllers.TvPositionController\n\tif opts.start then opts.start(W) end/'
	tr -d '\r' < "$BANCS/eventtop-banc/ecran.luau"
	tr -d '\r' < "$ME/tele.luau"
}
joue() { # <étiquette> <fichier>
	local out line c f
	out=$(timeout 300 "$LUAU" "$(cygpath -w "$2")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "  $1 : arrêté avant la fin"; failed=$((failed + 1)); return; fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | head -60; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $1 : $c contrôles, $f raté(s)"; total=$((total + c)); failed=$((failed + f))
}
for part in $PARTS; do
	F="$TMP/$part.luau"
	case "$part" in
	on | off) boutique "$part" > "$F" ;;
	onglets) onglets on > "$F" ;;
	ongletsoff) onglets off > "$F" ;;
	tele) tele on > "$F" ;;
	teleoff) tele off > "$F" ;;
	*) echo "  partie inconnue : $part"; failed=$((failed + 1)); continue ;;
	esac
	case "$part" in tele*) ;; *) perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$F" || { echo "  $part : uis.pl en échec"; failed=$((failed + 1)); continue; } ;; esac
	joue "$part" "$F"
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
