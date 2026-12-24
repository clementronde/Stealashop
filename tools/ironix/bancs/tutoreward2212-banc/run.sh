#!/usr/bin/env bash
# Banc tutoreward2212 (L-1003, Clément et Cantin 22/12 ; Features.TutoRewardScreen / …Dev) : l'écran UI_TutoReward à la place du
# message du cadeau du tuto. Vrais TutorialV4Controller, UI/TutoReward, UI/HudMask, UI/Motion, UI/PanelFocus et NotifyController
# dans un faux arbre, joués image par image avec les indices de TutorialService. Attendus écrits à la main d'après
# docs/claude/notes/2026-12-22_ecran_cadeau_tuto.md. Passes, sur des copies de src :
#   tot       TutorialGiftEarly allumé : cadeau tôt, Hoverboard, +$6.2K/s, 3:00
#   fin       TutorialGiftEarly coupé : cadeau de la fin, Galaxy Projector, +$91.5K/s, 15:00
#   finhover  TutoHoverboardEnd (24/12, Cantin ; DEV) : cadeau de la fin, Hoverboard, +$6.2K/s, 3:00, TUTORIAL COMPLETE!
#   totcourt, fincourt, finhovercourt   les mêmes avec TutorialShort allumé (tuto à 8 consignes)
#   off       TutoRewardScreen coupé : le message d'avant
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète ; MUTANTS=1 : chaque mutant doit être rouge (SEULS="a b" : ceux-là)
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
shift || true
PASSES="${*:-tot fin finhover totcourt fincourt finhovercourt off}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
F=shared/Config/Features.luau
C=client/Controllers/TutorialV4Controller.luau
W=client/Controllers/UI/TutoReward.luau
N=client/Controllers/NotifyController.luau
K=shared/Config/Tutorial.luau
total=0; failed=0
cp -r "$SRC" "$TMP/depart"; SRC="$TMP/depart"; perl -pi -e 's/^(\tTutoFixes2212(?:Dev)? = )true,/${1}false,/' "$SRC/$F" # lot dix-minutes : le texte d'avant ; le nouveau : banc dixminutes
regler() { # <copie> <interrupteur> <valeur>
	perl -pi -e "s/^(\\t$2(?:Dev)? = )(?:true|false),/\${1}$3,/" "$1/$F"
	[ "$(grep -cE "^	$2(Dev)? = $3," "$1/$F")" = 2 ] || { echo "$2 pas réglé"; failed=$((failed + 1)); }
}
preparer() { # <copie> <passe>
	case "$2" in fin*) regler "$1" TutorialGiftEarly false ;; *) regler "$1" TutorialGiftEarly true ;; esac
	case "$2" in finhover*) regler "$1" TutoHoverboardEnd true ;; *) regler "$1" TutoHoverboardEnd false ;; esac
	case "$2" in *court) regler "$1" TutorialShort true ;; esac
	if [ "$2" = off ]; then regler "$1" TutoRewardScreen false; fi
}
jouer() { # <nom> <passe>
	local copy="$TMP/src-$1" out="$TMP/$1.luau"
	{
		printf -- '--!nocheck\nPASS = "%s"\nVERBOSE = %s\nSOURCES = {}\n' "${2%court}" "$([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"
		(cd "$copy" && find shared client/Controllers/UI "$C" "$N" -name '*.luau' | sort | xargs perl -0777 -ne 's/\r//g; print "SOURCES[\"$ARGV\"] = [==========[\n$_\n]==========]\n"')
		tr -d '\r' < "$H/tests.luau"
	} > "$out"
	"$LUAU" "$(cygpath -w "$out")" > "$TMP/$1.out" 2>&1
}
compter() { # <nom>
	local line
	line=$(grep -oE "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)" "$TMP/$1.out" | tail -1)
	if [ -z "$line" ]; then tail -15 "$TMP/$1.out" | cut -c1-400 | sed "s/^/[$1] /"; echo "[$1] arrêté avant la fin"; failed=$((failed + 1)); return; fi
	grep -E "$([ "${VERBOSE:-}" = 1 ] && echo . || echo '^ÉCHEC')" "$TMP/$1.out" | sed "s/^/[$1] /"
	echo "[$1] $line"
	total=$((total + ${line%% *})); line="${line#*, }"; failed=$((failed + ${line%% *}))
}
for p in $PASSES; do
	cp -r "$SRC" "$TMP/src-$p"
	preparer "$TMP/src-$p" "$p"
	jouer "$p" "$p"; compter "$p"
	rm -rf "$TMP/src-$p"
done
if [ "${MUTANTS:-}" = 1 ]; then
	mutant() { # <nom> <fichier> <perl> [passe]
		case " ${SEULS:-$1} " in *" $1 "*) ;; *) return ;; esac
		cp -r "$SRC" "$TMP/src-$1"
		perl -0pi -e "$3" "$TMP/src-$1/$2"
		cmp -s "$SRC/$2" "$TMP/src-$1/$2" && { echo "mutant $1 : rien changé"; failed=$((failed + 1)); return; }
		preparer "$TMP/src-$1" "${4:-tot}"
		jouer "$1" "${4:-tot}"
		if grep -q "^ÉCHEC" "$TMP/$1.out" && grep -qE "^[0-9]+ vérification" "$TMP/$1.out"; then
			echo "mutant $1 : rouge ($(grep -c '^ÉCHEC' "$TMP/$1.out")) : $(grep -m1 '^ÉCHEC' "$TMP/$1.out" | cut -c1-150)"
		else
			echo "mutant $1 : ÉCHEC, reste vert (ou arrêté)"; tail -3 "$TMP/$1.out" | cut -c1-300; failed=$((failed + 1))
		fi
		total=$((total + 1))
		rm -rf "$TMP/src-$1"
	}
	mutant titre $W 's/if GIFT\.Early then REWARD\.Titles\.Early/if not GIFT.Early then REWARD.Titles.Early/'
	mutant titre-fin $W 's/if GIFT\.Early then REWARD\.Titles\.Early/if true then REWARD.Titles.Early/' fin
	mutant nom $W 's/string\.upper\(Items\.ById\[GIFT\.ItemId\]\.DisplayName\)/Items.ById[GIFT.ItemId].DisplayName/'
	mutant gain $W 's/Formulas\.RoundIncome\(Formulas\.ItemIncome\(GIFT\.ItemId\)\)/2 * Formulas.ItemIncome(GIFT.ItemId)/'
	mutant verrou $K 's/LockSeconds = if GIFT_HOVERBOARD then 180/LockSeconds = if GIFT_HOVERBOARD then 300/'
	mutant verrou-fin $K 's/then 180 else 900/then 180 else 600/' fin
	mutant pastilles $K 's/"CashPill", "SpeedPill" \}/"CashPill" }/'
	mutant ok-sourd $W 's/Motion\.Activated\(ok\):Connect\(TutoReward\.Close\)/local _ = ok/'
	mutant dix-secondes $K 's/Seconds = 8,\r?\n\t\t\tOkAt/Seconds = 10,\n\t\t\tOkAt/'
	mutant ok-tout-de-suite $K 's/OkAt = 2,/OkAt = 1,/'
	mutant suite-bavarde $C 's/if rewarded then\r?\n\t\tshownText, shownSub = "", nil/if false then\n\t\tshownText, shownSub = "", nil/'
	mutant consigne-devant $C 's/if V7S\.Reward and V7S\.Reward\.IsOpen\(\) then/if false then/'
	mutant hud-tarde $C 's/want = want and not V7S\.RewardDone/want = want/' fin
	mutant repli-image $W 's/return nil, nil/return "", 1/'
	mutant repli-echelle $W 's/ or type\(scale\) ~= "number" or scale <= 0 then/ then/'
	mutant sans-objet $W 's/due = state ~= "Idle" or owned\(\)/due = true/' fin
	mutant masque-reste $W 's/\tHudMask\.Pop\(REWARD\.MaskKey\)/\tlocal _ = 0/'
	mutant sans-masque $W 's/\tHudMask\.Push\(REWARD\.MaskKey, [^\n]*/\tlocal _ = 0/'
	mutant mort $W 's/humanoid\.Health <= 0/false/'
	mutant nuit $W 's/ or lastHint == "Night" then/ then/'
	mutant porte $W 's/localPlayer:GetAttribute\("Carrying"\) ~= nil or //'
	mutant braquage $W 's/ or localPlayer:GetAttribute\("StealthStore"\) ~= nil//'
	mutant poursuite $W 's/IsChased\(\) == true/IsChased() == 1/'
	mutant messages $W 's/pcall\(notify\.SetHold, on\)/local _ = on/'
	mutant message-perdu $N 's/table\.insert\(pending, place, \{ Message = entry\.Message[^\n]*/local _ = 0/'
	mutant bandeau $K 's/WaitScreens = \{ "UI_Escape", /WaitScreens = { /'
	mutant bandeau-trop-tot $K 's/Settle = 0\.25,/Settle = 0,/'
	mutant fenetre-avant $W 's/if isWindow\(child\) or \(table/if (table/'
	mutant fenetre-pendant $W 's/if not current\.others\[window\] then/if false then/'
	mutant scene $K 's/WaitMasks = \{ "Reveal", /WaitMasks = { /'
	mutant attente-sans-fin $K 's/WaitMax = 60,/WaitMax = 600,/'
	mutant bonus-coupe $C 's/V7S\.Reward\.Update, hint, V7S\.BonusUntil/V7S.Reward.Update, hint, 0/'
	mutant pas-remis $W 's/entry\.object\[entry\.property\] = entry\.value/local _ = entry/'
	mutant bande $W 's/size\.Y\.Scale \* k, /size.Y.Scale, /'
	mutant flotte $K 's/Pixels = 7,/Pixels = 5,/'
	mutant film $K 's/FilmTop = -1/FilmTop = 1/'
	mutant deux-fois $W 's/now - closedAt >= REWARD\.Seconds then/true then/; s/state == "Done" and not due and/state == "Done" and/'
	mutant interrupteur $C 's/TutorialV4\.On\(Features, isDev, "TutoRewardScreen"\)/true/' off
fi
echo "banc tutoreward2212 (écran du cadeau du tuto) : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
