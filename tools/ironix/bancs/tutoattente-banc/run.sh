#!/usr/bin/env bash
# Banc tutoattente (L-1040, Clément et Cantin 24/12 ; Features.TutoWaitBar / …Dev) : dans le tuto, la barre d'attente de l'antivol et
# son cadenas, « UNLOCKED! », les mots en couleur de la petite ligne, et UI_Explain (la batte, la vitrine). Vrais TutorialV4Controller,
# NotifyController, UI/Explain, UI/HudMask, UI/Motion et UI/PanelFocus dans le faux arbre de tutoreward2212, joués image par image ;
# le serveur (indices, reste arrondi, contrôle toutes les 0,5 s) est joué à la main. Passes, sur des copies de src :
#   on       fichiers tels quels (DEV) ;  court : tuto à 8 consignes ;  off : TutoWaitBar coupé, tout comme avant.
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète ; mutants.sh : un mutant par règle
#   TRACE=1 bash run.sh <racine> off             tout ce qui est montré, à comparer avec un autre arbre
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
shift || true
PASSES="${*:-on court off}"; [ "${MUTANTS:-}" = 1 ] && PASSES=""
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
F=shared/Config/Features.luau
C=client/Controllers/TutorialV4Controller.luau
N=client/Controllers/NotifyController.luau
E=client/Controllers/UI/Explain.luau
R=shared/TutorialV4.luau
K=shared/Config/Tutorial.luau
M=shared/Config/UiMotion.luau
total=0; failed=0; lances=0
tr -d '\r' < "$H/../tutoreward2212-banc/tests.luau" | awk '/^-- UI_TutoReward de Clément, version/ { exit } { print }' > "$TMP/faux.luau"
grep -q "^local DEV_GAME" "$TMP/faux.luau" || { echo "banc tutoattente : faux Roblox de tutoreward2212 changé : 0 vérification(s), 1 échec(s)"; exit 1; }
(cd "$SRC" && find shared client/Controllers/UI "$C" "$N" -name '*.luau' | sort | xargs perl -0777 -ne 's/\r//g; print "SOURCES[\"$ARGV\"] = [==========[\n$_\n]==========]\n"') > "$TMP/sources.luau"
regler() { # <copie de Features> <interrupteur> <valeur>
	perl -pi -e "s/^(\\t$2(?:Dev)? = )(?:true|false),/\${1}$3,/" "$1"
	[ "$(grep -cE "^	$2(Dev)? = $3," "$1")" = 2 ] || [ "${TRACE:-}" = 1 ] || { echo "$2 pas réglé"; failed=$((failed + 1)); }
}
source_de() { printf 'SOURCES["%s"] = [==========[\n' "$1"; tr -d '\r' < "$2"; printf '\n]==========]\n'; } # <chemin> <fichier>
jouer() { # <nom> <passe> [fichier changé] [sa copie]
	local out="$TMP/$1.luau" f="$TMP/$1.features"
	cp "$SRC/$F" "$f"
	regler "$f" TutoWhy true
	case "$2" in court) regler "$f" TutorialShort true ;; off) regler "$f" TutoWaitBar false ;; esac
	{
		printf -- '--!nocheck\nPASS = "%s"\nVERBOSE = %s\nTRACE = %s\nSOURCES = {}\n' "$2" "$([ "${VERBOSE:-}" = 1 ] && echo true || echo false)" "$([ "${TRACE:-}" = 1 ] && echo true || echo false)"
		cat "$TMP/sources.luau"
		source_de "$F" "$f"
		if [ -n "${3:-}" ]; then source_de "$3" "$4"; fi
		echo 'do local vrai, memo = loadstring, {} loadstring = function(s, n) memo[s] = memo[s] or vrai(s, n) return memo[s] end end' # chaque module compilé une fois
		cat "$TMP/faux.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$out"
	"$LUAU" "$(cygpath -w "$out")" > "$TMP/$1.out" 2>&1
	rm -f "$out"
}
compter() { # <nom>
	local line
	line=$(grep -oE "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)" "$TMP/$1.out" | tail -1)
	if [ -z "$line" ]; then tail -15 "$TMP/$1.out" | cut -c1-400 | sed "s/^/[$1] /"; echo "[$1] arrêté avant la fin"; failed=$((failed + 1)); return; fi
	grep -E "$([ "${VERBOSE:-}" = 1 ] && echo . || echo '^ÉCHEC|^TRACE')" "$TMP/$1.out" | sed "s/^/[$1] /"
	echo "[$1] $line"
	total=$((total + ${line%% *})); line="${line#*, }"; failed=$((failed + ${line%% *}))
}
for p in $PASSES; do
	jouer "$p" "$p"; compter "$p"
done
mutant() { # <nom> <fichier> <perl> [passe] : quatre à la fois, verdict dans $TMP/<nom>.verdict
	case " ${SEULS:-$1} " in *" $1 "*) ;; *) return ;; esac
	lances=$((lances + 1))
	while [ "$(jobs -rp | wc -l)" -ge 4 ]; do wait -n || true; done
	(
		perl -0777 -pe "$3" "$SRC/$2" > "$TMP/$1.copie"
		if cmp -s "$SRC/$2" "$TMP/$1.copie"; then echo "mutant $1 : ÉCHEC, rien changé" > "$TMP/$1.verdict"; exit; fi
		jouer "$1" "${4:-on}" "$2" "$TMP/$1.copie"
		if grep -q "^ÉCHEC" "$TMP/$1.out" && grep -qE "^[0-9]+ vérification" "$TMP/$1.out"; then
			echo "mutant $1 : rouge ($(grep -c '^ÉCHEC' "$TMP/$1.out")) : $(grep -m1 '^ÉCHEC' "$TMP/$1.out" | cut -c1-150)"
		else
			echo "mutant $1 : ÉCHEC, reste vert (ou arrêté) : $(tail -2 "$TMP/$1.out" | cut -c1-300)"
		fi > "$TMP/$1.verdict"
	) &
}
if [ "${MUTANTS:-}" = 1 ]; then
	mutant remplissage-par-bonds $C 's/\tV7S\.FillWait\(\)\r?\n//'
	mutant reste-arrondi $C 's/ctx\.waitLeft, ctx\.waitTotal = left,/ctx.waitLeft, ctx.waitTotal = ctx.have,/; s/\tV7S\.FillWait\(\)\r?\n//'
	mutant duree-du-serveur $C 's/math\.max\(V7S\.WaitTotal, left, ctx\.need or 0\)/ctx.need or 0/'
	mutant duree-oubliee $C 's/math\.max\(V7S\.WaitTotal, left, ctx\.need or 0\)/math.max(V7S.WaitTotal, left)/'
	mutant objet-des-autres $C 's/ and item:GetAttribute\("OwnerUserId"\) == localPlayer\.UserId//'
	mutant objet-plus-loin $C 's/then \(center - target\)\.Magnitude else 0\r?\n\t\t\tif distance < best/then -(center - target).Magnitude else 0\n\t\t\tif distance < best/'
	mutant cadenas-partout $C 's/setVisible\(objective\.lock, padlock == "Closed"\)/setVisible(objective.lock, padlock ~= "Open")/'
	mutant cadenas-ferme-reste $C 's/setVisible\(objective\.lock, padlock == "Closed"\)/setVisible(objective.lock, padlock ~= nil)/'
	mutant cadenas-ouvert-absent $C 's/\tsetVisible\(objective\.lockOpen, [^\n]*//'
	mutant pop-repete $C 's/V7S\.WaitPopped = true/local _ = true/'
	mutant pop-absent $C 's/pcall\(api\.Pop, objective\.progress/pcall(function() end, objective.progress/'
	mutant pop-force $C 's/if not reducedMotion\(\) and api and type\(api\.Pop\) == "function" then\r?\n\t\tlocal pop = Tutorial\.WaitBar/if api then\n\t\tlocal pop = Tutorial.WaitBar/'
	mutant sans-unlocked $C 's/ctx\.waitDone = waiting or clock/ctx.waitDone = false and clock/'
	mutant unlocked-trop-long $K 's/DoneTime = 0\.5/DoneTime = 2/'
	mutant unlocked-decide-seul $C 's/ctx\.waitDone = waiting or clock/ctx.waitDone = clock/'
	mutant coche-au-passage $C 's/ and not V7S\.WaitOpen then/ then/'
	mutant clic-en-trop $C 's/(\t\tV7S\.HoldUntil, checkUntil = 0, 0[^\n]*\n)/$1\t\tV7S.Tick()\n/'
	mutant attente-pas-oubliee $C 's/V7S\.WaitAt, V7S\.WaitTotal, V7S\.WaitDoneAt, V7S\.WaitPopped = nil, 0, nil, false\r?\n/local _ = 0\n/'
	mutant huit-consignes $R 's/if g\.Padlock == "Open" then/if false then/' court
	mutant huit-consignes-texte $R 's/Unlocking = "DisplayItem", TakeUnlocked/TakeUnlocked/' court
	mutant balises-visibles $C 's/ctx\.rich = sub ~= nil and sub\.RichText and/ctx.rich = sub ~= nil and/'
	mutant sans-couleur $R 's/elseif ctx\.rich then/elseif false then/'
	mutant cadeau-deux-lignes $C 's/shownSub = \(string\.gsub\(shownSub, "\\n", " · "\)\)/local _ = 0/'
	mutant batte-deux-fois $C 's/result\.Text = if V7S\.BatExplained\(\) then "" else/result.Text = if V7S.BatExplained() and false then "" else/'
	mutant regle-perdue $C 's/shownText == "" and shownSub == nil and/shownText == "" and/'
	mutant batte-muette $C 's/pcall\(api\.Explain, Tutorial\.Explain\.Bat\)/pcall(function() end)/'
	mutant carte-et-message $N 's/if text and NotifyController\.Explain\(text\) then\r?\n\t\t\treturn/if text and NotifyController.Explain(text) then\n\t\t\tlocal _ = 0/'
	mutant messages-dessous $N 's/wait = explaining\(\)/wait = false/'
	mutant message-reste-dessous $N 's/\tputBack\(\)\r?\n\treturn true/\treturn true/'
	mutant messages-trop-tot $N 's/ or sceneHold\(\) or explaining\(\)\)/ or sceneHold())/'
	mutant carte-eternelle $K 's/Hold = 3, Bat/Hold = 30, Bat/'
	mutant carte-breve $K 's/Hold = 3, Bat/Hold = 1, Bat/'
	mutant carte-saute $E 's/if not again then/if true then/'
	mutant carte-balises $E 's/if message\.RichText then text/if true then text/'
	mutant carte-perdue-en-poursuite $E 's/ or HudMask\.IsMasked\(screen\) then/ then/'
	mutant carte-revient $E 's/HudMask\.SetShown\(screen, false\)/screen.Enabled = false/'
	mutant cachee-par-une-fenetre $M 's/\t\t\t"UI_Explain", [^\n]*\n//'
	mutant interrupteur-ecran $C 's/ctx\.v7 == true and TutorialV4\.On\(Features, isDev, "TutoWaitBar"\)/ctx.v7 == true/' off
	mutant interrupteur-carte $E 's/if not LiveFeatures\.On\("TutoWaitBar"\) then/if false then/' off
	wait
	cat "$TMP"/*.verdict
	total=$((total + lances))
	failed=$((failed + lances - $(cat "$TMP"/*.verdict | grep -c " : rouge (")))
fi
echo "banc tutoattente (attente de l'antivol et explications du tuto) : $total vérification(s), $failed échec(s)"
exit $((failed > 0 || total == 0))
