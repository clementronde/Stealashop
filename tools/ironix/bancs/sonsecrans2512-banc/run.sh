#!/usr/bin/env bash
# Banc sonsecrans2512 (L-1057, Clément 25/12) : les sons des écrans et des récompenses, par leur nom convenu, sur le faux Roblox d'a60.
# Vrais MomentSounds, MarkerSounds, AlertBadge, UI/Motion, UI/MomentCues, UiFeel, Quest, Rewards, Wheel, Code, Index, Unbox, ShopLock
# et ZoneBanner (…Controller). Passes, mêmes gestes :
#   pose     les sons sont dans Assets/Sounds : chacun joué une fois, à la place de celui d'avant ;
#   absent   aucun n'y est ;   coupe   ils y sont, Features.MomentSounds éteint : dans les deux, les sons d'avant, exactement.
# Puis un mutant par risque : la passe « pose » doit rougir. Attentes en littéraux.
#   bash run.sh [racine du dépôt] [passes…]     VERBOSE=1 : sortie complète ; MUTANTS=0 : sans les mutants
# Entrée du lanceur :  "sonsecrans2512:$REPO/tools/ironix/bancs/sonsecrans2512-banc/run.sh:$REPO"
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(git -C "$H" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
PASSES="${*:-pose absent coupe}"
SRC="$ROOT/src"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
B60="$H/../notes/a62-banc/autres-bancs/a60-banc"
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total=0; failed=0
C=client/Controllers
FILES="shared $C/UI"
for n in Hud Gain UiFeel Quest Rewards Wheel Code Index Unbox ShopLock ZoneBanner; do FILES="$FILES $C/${n}Controller.luau"; done
play() { # play <src> <passe> <sortie>
	{
		cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau"
		# shellcheck disable=SC2086
		(cd "$1" && find $FILES $C/Unbox -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		cat "$B60/setup.luau" "$B60/setup-a60.luau"
		echo "PASS = \"$2\""
		cat "$H/tests.luau"
	} | tr -d '\r' > "$3"
	if [ "$2" = coupe ]; then perl -pi -e 's/^(\tMomentSounds(?:Dev)?) = true,/$1 = false,/' "$3"; fi
	"$LUAU" "$(cygpath -w "$3")" 2>&1
}
bilan() { printf '%s\n' "$1" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1; }
for p in $PASSES; do
	out="$(play "$SRC" "$p" "$TMP/$p.luau")"
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | head -30 || true; fi
	line="$(bilan "$out")"
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -15; echo "  $p : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	echo "  $p : $line"
	total=$((total + ${line%% *})); failed=$((failed + $(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')))
done
# Simples lignes d'appel, pas jouées ici : l'appel est là, à sa place (la ligne d'après ou d'avant).
appel() { # appel <fichier> <motif perl, sur tout le fichier>
	total=$((total + 1))
	perl -0777 -ne 's/\r//g; exit(/'"$2"'/s ? 0 : 1)' "$SRC/$C/$1" || { echo "  ÉCHEC appel : $1"; failed=$((failed + 1)); }
}
appel UnlockBannerController.luau 'tween:Play\(\)\n\tif cues then\n\t\tcues\.Play\("NextPurchase_Pop"\)'
appel TreadmillGoalController.luau 'opened ~= tierSaid and onTreadmill and cues then\n\t\t\tcues\.Play\("Tier_Up"\).{0,80}\n\t\tend\n\t\ttierSaid = opened'
appel UI/TutoReward.luau 'Motion\.Open\(gui, if moments and moments\.Has\("Tuto_Reward"\) then "Tuto_Reward" else nil\)'
appel IndexController.luau 'cues\.Action\("Reward_Claim"\)\n\t\tif not rewarded then\n\t\t\tMotion\.PlaySound\("Index_Reward"\)'
appel HotbarController.luau 'if cues == nil or not cues\.Covers\(heldUid\) then\n\t\t\tMotion\.PlaySound\(EQUIP_SOUND\)'
appel DisplayController.luau 'cues\.ItemRemoved\(uid\)\n\t+end\n\t+net\.Client\.TakeDisplayItem:Fire\(uid\)'
appel InventoryController.luau 'cues\.ItemRemoved\(uid\)\n\t+end\n\t+net\.Client\.UnplaceItem:Fire\(uid\)'
appel DisplayedController.luau 'name == "UnplaceItem" and cues then\n\t+cues\.ItemRemoved\(uid\)\n\t+end\n\t+net\.Client\[name\]:Fire\(uid\)'
mutant() { # mutant <nom> <fichier> <perl> : le fichier est changé dans la passe « pose » déjà assemblée
	local out line
	total=$((total + 1))
	perl -0777 -e 'my ($from, $to, $file, $change) = @ARGV; open(my $h, "<:raw", $from) or die; my $all = <$h>;
		$all =~ /(.*SOURCES\["\Q$file\E"\] = \[==========\[\n)(.*?)(\n\]==========\].*)/s or exit 1;
		my ($a, $code, $z) = ($1, $2, $3); my $before = $code; $_ = $code; eval $change; exit 1 if $@ or $_ eq $before;
		open($h, ">:raw", $to) or die; print $h $a . $_ . $z' "$TMP/pose.luau" "$TMP/mutant.luau" "$2" "$3" || { echo "  ÉCHEC mutant $1 : rien n'a changé"; failed=$((failed + 1)); return; }
	out="$("$LUAU" "$(cygpath -w "$TMP/mutant.luau")" 2>&1)"; line="$(bilan "$out")"
	if [ -n "$line" ] && printf '%s\n' "$out" | grep -q "ÉCHEC"; then echo "  mutant $1 : attrapé ($(printf '%s\n' "$out" | grep -m1 ÉCHEC | cut -c1-120))"
	else echo "  ÉCHEC mutant $1 : pas attrapé (${line:-arrêté avant la fin})"; failed=$((failed + 1)); fi
}
if [ "${MUTANTS:-1}" = 1 ] && [ -f "$TMP/pose.luau" ]; then
	mutant "pastille au chargement" shared/AlertBadge.luau 's/now - ready < SETTLE or //'
	mutant "pastilles en rafale" shared/AlertBadge.luau 's/ or now - poppedAt < POP_GAP//'
	mutant "pastille dans une fenêtre" shared/AlertBadge.luau 's/not SCREENS\[screen\.Name\] or //'
	mutant "réclamation pas confirmée" $C/QuestController.luau 's/cues\.Confirm\(string\.format\(ATTRIBUTES\.Claimed, slot\), "Reward_Claim"\)/cues.Action("Reward_Claim")/'
	mutant "deux sons à la récompense" $C/UI/MomentCues.luau 's/Motion\.TryPlaySound\(name\) == true/(moments.Play(name) ~= nil)/'
	mutant "tic à chaque image" $C/WheelController.luau 's/if now ~= lastCell then/if true then/'
	mutant "verrou prolongé" $C/ShopLockController.luau 's/last <= now and untilAt > now/untilAt > now/'
	mutant "Index du chargement" $C/IndexController.luau 's/if known and cues then/if cues then/'
fi
echo "banc sonsecrans2512 (sons des écrans et des récompenses) : $total vérification(s), $failed échec(s)"
[ "$failed" = 0 ]
