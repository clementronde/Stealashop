#!/usr/bin/env bash
# Banc petitssons (22/12) : quatre demandes de Clément sur les sons et le HUD, chacune derrière son interrupteur.
#   musique   L-953 OpeningHeistMusic : vrai MusicController et vrai HeistController ; vraies musicDuck, handOverPick et finish de
#             RevealController (extraites) : MUS_Heist tient du crochetage à la fuite, sans repartir du début ;
#   succes    L-532, L-464 SuccessOnConfirm : vrais UiFeelController et Motion : clic, réponse du serveur, refus, achat Robux ;
#   barre     L-404 DisplayHidesHotbar : vrais Config/UiMotion et UI/PanelFocus : UI_Displayed ne garde plus UI_Hotbar ;
#   reglages  L-432 SettingsScrollTick : vrais SettingsController et SettingsService : un tic doux par rangée qui défile.
# Passes : on (src tel quel) et off (l'interrupteur et son …Dev à false : comme avant). Puis un mutant par correctif, sur une
# copie : la partie « on » doit rougir. Sur un arbre d'avant le correctif, les passes « on » rougissent, les « off » passent.
# Attentes en littéraux (textes de L-953, L-532, L-464, L-404, L-432 ; patch L953-Heist.patch).
#   bash run.sh [racine du dépôt] [parties…]     VERBOSE=1 : sortie complète ; MUTANTS=0 : sans les mutants
# Entrée du lanceur :  "petitssons:$REPO/tools/ironix/bancs/petitssons-banc/run.sh:$REPO"
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-}"
[ -z "$ROOT" ] && ROOT="$(cd "$H/../../../.." && pwd)"
ROOT="${ROOT%/src}"
shift || true
PARTS="${*:-musique succes barre reglages}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
NOTES="${NOTES:-$H/../notes}"
LABEL="banc petitssons (musique d'ouverture, réussite confirmée, barre sous Display, tic des réglages)"
A42="$NOTES/a71-banc/autres-bancs/a42-banc"
B60="$H/../notes/a62-banc/autres-bancs/a60-banc"
R67="$NOTES/a117-banc/autres-bancs/a40-v3"
TMP="$(mktemp -d)"
trap 'rm -rf "${TMP:?}"' EXIT
total=0
failed=0
sources() { # sources <dossier src> <fichiers ou dossiers…>
	local root="$1"; shift
	(cd "$root" && find "$@" -name '*.luau' | sort) | awk -v root="$root" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
flag() { case "$1" in musique) echo OpeningHeistMusic ;; succes) echo SuccessOnConfirm ;; barre) echo DisplayHidesHotbar ;; reglages) echo SettingsScrollTick ;; esac; }
build() { # build <partie> <on|off> <src> <fichier>
	local s="$3"
	{
		case "$1" in
		musique)
			cat "$A42/stubs.luau"
			sources "$s" shared client/Controllers/UI client/Controllers/MusicController.luau client/Controllers/HeistController.luau \
				client/Controllers/ChaseController.luau client/Controllers/RevealController.luau client/Controllers/NotifyController.luau \
				client/Controllers/ZoneGateController.luau client/Controllers/StoreInfoController.luau client/Controllers/TruckController.luau \
				client/Controllers/TheftAlertController.luau server/Services/WindowService.luau server/Services/CarryService.luau \
				server/Services/TruckEventService.luau server/Services/PvPService.luau server/Services/ContractChecker.luau
			cat "$H/pre.musique.luau" "$A42/setup.luau"
			;;
		succes | barre)
			cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau"
			echo 'EVENTS.AttributeChanged = true'
			echo 'do local set = Methods.SetAttribute; function Methods.SetAttribute(self, name, value) local before = Methods.GetAttribute(self, name); set(self, name, value); if before ~= value then self.AttributeChanged:Fire(name) end end end'
			sources "$s" shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/GainController.luau client/Controllers/UiFeelController.luau
			cat "$B60/setup.luau" "$B60/setup-a60.luau"
			;;
		reglages)
			cat "$R67/stubs.luau" "$R67/ext29.luau" "$R67/ext38.luau" "$R67/stub-anticheat.luau" "$NOTES/a53-banc/ext51.luau" "$R67/ext67.luau"
			local files
			files="$(grep -E '^FILES=' "$NOTES/reglages-banc/scenarios.sh" | head -1 | sed -E 's/^FILES="(.*)"$/\1/')"
			# shellcheck disable=SC2086
			sources "$s" $files
			cat "$R67/features.luau" "$R67/pre.on.luau" "$R67/setup.luau" "$NOTES/a53-banc/autres-bancs/compat51.luau" "$R67/lib67.luau"
			;;
		esac
		echo "ON = $([ "$2" = on ] && echo true || echo false)"
		cat "$H/tests.$1.luau"
	} | tr -d '\r' > "$4"
	if [ "$1" = succes ]; then
		perl -pi -e 's/^\t\tSoundService = SoundService, -- ajouts a23/$&\n\t\tMarketplaceService = MARKET,/; s/^local function makeGame\(side\)/MARKET = { PromptProductPurchaseFinished = newSignal(), PromptGamePassPurchaseFinished = newSignal() }\n$&/' "$4"
	elif [ "$1" = reglages ]; then
		perl -pi -e 's/volume = self\.Volume \}\)/volume = self.Volume, sound = self })/' "$4"
	fi
}
play() { # play <partie> <fichier> : sortie du banc
	if [ "$1" = reglages ]; then bash "$NOTES/f101-bancs/corrige.sh" petitssons bash -c '"$HOME/.rokit/bin/luau.exe" "$1"' _ "$(cygpath -w "$2")" 2>&1; else "$LUAU" "$(cygpath -w "$2")" 2>&1; fi
}
bilan() { printf '%s\n' "$1" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1; }
for p in $PARTS; do
	F="$(flag "$p")"
	for mode in on off; do
		COPY="$TMP/src"
		rm -rf "$COPY"; cp -r "$SRC" "$COPY"
		if [ "$mode" = off ]; then
			perl -pi -e "s/^(\\t)($F|${F}Dev) = true,/\${1}\${2} = false,/" "$COPY/shared/Config/Features.luau"
			if grep -qE "^	($F|${F}Dev) = true," "$COPY/shared/Config/Features.luau"; then echo "  $p-off : interrupteurs pas coupés"; failed=$((failed + 1)); continue; fi
		fi
		build "$p" "$mode" "$COPY" "$TMP/$p-$mode.luau"
		out="$(play "$p" "$TMP/$p-$mode.luau")"
		if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | head -30 || true; fi
		line="$(bilan "$out")"
		if [ -z "$line" ]; then printf '%s\n' "$out" | tail -15; echo "  $p-$mode : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
		echo "  $p-$mode : $line"
		total=$((total + ${line%% *})); failed=$((failed + $(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')))
	done
done
# Mutants : nom, partie, fichier, remplacement perl (le correctif défait) ; la partie « on » doit rougir ou s'arrêter.
mutant() {
	local name="$1" part="$2" file="$3" change="$4" out line bad
	case " $PARTS " in *" $part "*) ;; *) return ;; esac
	rm -rf "$TMP/src"; cp -r "$SRC" "$TMP/src"
	perl -0pi -e "$change" "$TMP/src/$file"
	total=$((total + 1))
	if cmp -s "$SRC/$file" "$TMP/src/$file"; then echo "  ÉCHEC mutant $name : texte introuvable, rien n'a changé"; failed=$((failed + 1)); return; fi
	build "$part" on "$TMP/src" "$TMP/mutant.luau"
	out="$(play "$part" "$TMP/mutant.luau")"
	line="$(bilan "$out")"
	bad="$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')"
	if [ -n "$line" ] && [ "$bad" != 0 ]; then echo "  mutant $name : attrapé ($bad échec(s))"; else echo "  ÉCHEC mutant $name : pas attrapé (${line:-arrêté avant la fin})"; failed=$((failed + 1)); fi
}
if [ "${MUTANTS:-1}" = 1 ] && grep -q "OpeningHeistMusic" "$SRC/shared/Config/Features.luau"; then
	C=client/Controllers
	mutant "fin de scène sans attendre le serveur" musique $C/MusicController.luau 's/openingTail = true/openingTail = false/'
	mutant "RevealController ne prévient pas" musique $C/RevealController.luau 's/\(on or ended\)/false/'
	mutant "respiration gardée pendant l'ouverture" musique $C/MusicController.luau 's/openingOnly = not robbing/openingOnly = false/'
	mutant "réussite au clic" succes $C/UI/Motion.luau 's/return ok and value == true(\r?\nend\r?\n\r?\nlocal function insideOne)/return false$1/'
	mutant "réussite d'un achat annulé" succes $C/UiFeelController.luau 's/if purchased then/if true then/'
	mutant "refus ignoré" succes $C/UiFeelController.luau 's/onDenied\(\) --/local _ = onDenied --/'
	mutant "deux sons à la confirmation" succes $C/UI/Motion.luau 's/if lastActionSound < at - UiMotion\.ClickGuard then/if true then/'
	mutant "barre gardée" barre shared/Config/UiMotion.luau 's/if DISPLAY_HIDES_HOTBAR then/if false then/'
	mutant "tics en rafale" reglages $C/SettingsController.luau 's/now - scrollTickAt < 1 \/ SCROLL_TICK\.MaxPerSecond or //'
	mutant "tic au volume plein" reglages $C/SettingsController.luau 's/ \* SCROLL_TICK\.VolumeFactor//'
fi
echo "$LABEL : $total vérification(s), $failed échec(s)"
[ "$failed" = 0 ]
