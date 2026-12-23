#!/usr/bin/env bash
# Banc correctifsecrans (22/12 ; Features.ScreenFixes2212 / …Dev) : un écran fermé par son code pendant qu'un masque du HUD le
# cache ne revient pas à la fin du masque (UI_HelpInvite, UI_Feedback, UI_TutorialFocus, UI_StarterPack, UI_Poll), sa place dans
# la file des offres est gardée tant qu'il va revenir (OfferGate.HideWhenClosed), et SEND du feedback se rend sans réponse.
# Modules RÉELS : HudMask, OfferGate, Motion, AutoOffer, FreeGiftAutoOpen, Net, Config et les cinq contrôleurs.
#   on   interrupteur allumé : les défauts n'existent plus ;
#   off  coupé : chaque défaut est encore là (comme avant, exactement).
# Sur une base d'avant le correctif (interrupteur absent), la passe « on » l'ajoute à la copie : elle rougit.
# Mutants (un correctif retiré dans une copie de src, passe « on ») : CE_MUTANTS=1 bash run.sh ; un seul : CE_MUTANT=<nom>.
# Harnais des notes partagées (a50, a186, a189), comme hudmaskintent.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc correctifsecrans (écrans fermés sous un masque)"
B="$NOTES/a50-banc"
X="$NOTES/a186-banc"
Y="$NOTES/a189-banc"
C=client/Controllers
FILES="shared $C/UI $C/HelpInviteController.luau $C/FeedbackController.luau $C/StarterPackOfferController.luau $C/PollController.luau $C/TutorialController.luau server/Services/DataService.luau server/Services/ToolService.luau server/Services/ShopService.luau $C/WeaponShopController.luau $C/UpgradeController.luau $C/RobuxShop/ChanceView.luau $C/RobuxShop/TrainingTiers.luau $C/GiftController.luau $C/AdminAnnouncementController.luau"
MUTANTS="aide sendmort dejarouvert feedbackferme packboucle packferme pollferme pollfini file focus motion chances paliers cadeau annonce"
if [ "${CE_MUTANTS:-}" = "1" ]; then
	bad=0
	for m in ${CE_LISTE:-$MUTANTS}; do
		r=$(CE_MUTANTS= CE_MUTANT=$m bash "$0" "$ROOT" 2>&1)
		n=$(printf '%s\n' "$r" | tail -1 | sed -nE 's/.*, ([0-9]+) échec.*/\1/p')
		first=$(printf '%s\n' "$r" | grep -m1 "ÉCHEC" | cut -c1-170)
		if [ "${n:-0}" -gt 0 ] && [ -n "$first" ]; then echo "mutant $m : ROUGE ($n) $first"; else echo "mutant $m : PAS VU ; $(printf '%s\n' "$r" | tail -2 | tr '\n' ' ')"; bad=1; fi
	done
	exit $bad
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
mutate() { # mutate <racine src> : retire un correctif
	local F E
	case "$CE_MUTANT" in
		aide) F=$C/HelpInviteController.luau; E='s/not \(if api then api\.IsShown\(gui\) else gui\.Enabled\)/not gui.Enabled/' ;;
		sendmort) F=$C/FeedbackController.luau; E='s/if waiting and sendToken == mine then/if false then/' ;;
		dejarouvert) F=$C/FeedbackController.luau; E='s/if openToken == mine then/if true then/' ;;
		feedbackferme) F=$C/FeedbackController.luau; E='s/api\.SetShown\(screen, on\)/screen.Enabled = on/' ;;
		packboucle) F=$C/StarterPackOfferController.luau; E='s/while isShown\(gui\) and/while gui.Enabled and/' ;;
		packferme) F=$C/StarterPackOfferController.luau; E='s/and isShown\(screen\) then/and screen.Enabled then/' ;;
		pollferme) F=$C/PollController.luau; E='s/if gui and isShown\(gui\) then/if gui and gui.Enabled then/' ;;
		pollfini) F=$C/PollController.luau; E='s/api\.SetShown\(gui, on\)/gui.Enabled = on/' ;;
		file) F=$C/UI/OfferGate.luau; E='s/while OfferGate\.Mine\(key\) and gui\.Parent ~= nil and isShown\(gui\) do/while OfferGate.Mine(key) and gui.Parent ~= nil and gui.Enabled do/' ;;
		focus) F=$C/TutorialController.luau; E='s/api\.SetShown\(screen, on\)/if screen.Enabled ~= on then screen.Enabled = on end/' ;;
		motion) F=$C/UI/Motion.luau; E='s/if api\.FixesOn\(\) then/if false then/' ;;
		chances) F=$C/RobuxShop/ChanceView.luau; E='s/api\.SetShown\(screen, false\)/screen.Enabled = false/' ;;
		paliers) F=$C/RobuxShop/TrainingTiers.luau; E='s/api\.SetShown\(screen, false\)/screen.Enabled = false/' ;;
		cadeau) F=$C/GiftController.luau; E='s/api\.SetShown\(screen, false\)/screen.Enabled = false/' ;;
		annonce) F=$C/AdminAnnouncementController.luau; E='s/api\.SetShown\(screen, false\)/screen.Enabled = false/' ;;
		*) echo "mutant $CE_MUTANT inconnu"; exit 2 ;;
	esac
	cp "$1/$F" "$TMP/avant"
	perl -0pi -e "s/\\r//g; $E" "$1/$F"
	if diff -q <(tr -d '\r' < "$TMP/avant") "$1/$F" >/dev/null; then echo "mutant $CE_MUTANT : rien de changé dans $F"; exit 2; fi
}
total=0
failed=0
PASSES="on off"; [ -n "${CE_MUTANT:-}" ] && PASSES=on
for PASS in ${CE_PASSES:-$PASSES}; do
	COPY="$TMP/src-$PASS"
	cp -r "$SRC" "$COPY"
	[ -n "${CE_MUTANT:-}" ] && mutate "$COPY"
	F="$COPY/shared/Config/Features.luau"
	if [ "$PASS" = "on" ]; then V=true; else V=false; fi
	grep -q "^	ScreenFixes2212 = " "$F" || perl -0pi -e 's/^(local Features = \{\r?\n)/$1\tScreenFixes2212 = false,\n\tScreenFixes2212Dev = false,\n/m' "$F"
	perl -pi -e "s/^(\\t)ScreenFixes2212 = (true|false),/\${1}ScreenFixes2212 = $V,/; s/^(\\t)ScreenFixes2212Dev = (true|false),/\${1}ScreenFixes2212Dev = $V,/" "$F"
	# Le reste comme aujourd'hui en PROD ; écrits ici pour que le banc ne dépende pas d'un réglage changé plus tard.
	for S in OneOfferAtATime StarterPackAuto FeedbackBox FeedbackKind FeedbackWaitScreen TutorialV4 PanelFocus; do perl -pi -e "s/^(\\t)$S = (true|false),/\${1}$S = true,/" "$F"; done
	perl -pi -e 's/^(\t)(TutorialV4Marks|SpeedOfferOnCatch)(Dev)? = (true|false),/$1$2$3 = false,/' "$F"
	if ! grep -q "^	ScreenFixes2212 = $V," "$F"; then echo "  $PASS : interrupteur pas posé"; failed=$((failed + 1)); continue; fi
	OUT="$TMP/run.$PASS.luau"
	{
		printf 'CE_PASS = "%s"\n' "$PASS"
		echo "WITH_COSMETIC = true"
		cat "$B/stubs.luau" "$B/ext-motion.luau" "$B/ext-a50.luau" "$X/ext-a186.luau" "$Y/ext-a189.luau"
		tr -d '\r' < "$ME/stub.luau"
		(cd "$COPY" && find $FILES -name '*.luau' | sort) | awk -v root="$COPY" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		cat "$B/setup.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$PASS] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
