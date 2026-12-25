#!/usr/bin/env bash
# Banc ultraperf2512 (Cantin 25/12 : « un mode performance et un mode ultra performance, c'est soit l'un, soit l'autre » ;
# Features.UltraPerf). Vrais fichiers de src :
#   effets    UltraPerfController et Config/Settings (faux.luau) : ce qui est coupé, ce qui reste (vigiles, tuto, pièges, témoins,
#             textes), ce qui arrive ensuite, retour exact, étalement par image, proposition, interrupteur coupé ;
#   reglages  SettingsController, SettingsService, Net, DataService (harnais du banc « reglages ») : rangée, exclusivité au
#             client et au serveur, sauvegarde, anciens profils ; passes on, off, clement et cachee (rangée posée par Clément) ;
#   lecteurs  les contrôleurs qui lisent Settings.UltraPerf (lecteurs.luau).
# Puis un mutant par règle, sur une copie : la partie doit rougir.
#   bash run.sh [racine du dépôt] [parties…]     VERBOSE=1 : sortie complète ; MUTANTS=0 : sans les mutants
# Entrée du lanceur :  "ultraperf2512:$REPO/tools/ironix/bancs/ultraperf2512-banc/run.sh:$REPO"
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; ROOT="${ROOT%/src}"; shift || true
PARTS="${*:-effets reglages lecteurs}"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
NOTES="${NOTES:-$H/../notes}"
R67="$NOTES/a117-banc/autres-bancs/a40-v3"
LABEL="banc ultraperf2512 (ULTRA PERFORMANCE)"
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total=0; failed=0
quote() { printf 'local %s = [==========[\n' "$1"; tr -d '\r' < "$2"; printf '\n]==========]\n'; }
sources() { local root="$1"; shift; (cd "$root" && find "$@" -name '*.luau' | sort) | awk -v root="$root" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'; }
play() { # play <partie> <mode> <src> : sortie
	local s="$3" out="$TMP/$1-$2.luau"
	case "$1" in
	effets)
		{ quote SETTINGS "$s/shared/Config/Settings.luau"; quote CONTROLLER "$s/client/Controllers/UltraPerfController.luau"; tr -d '\r' < "$H/faux.luau"; tr -d '\r' < "$H/tests.effets.luau"; } > "$out"
		"$LUAU" "$(cygpath -w "$out")" 2>&1 ;;
	lecteurs)
		{ tr -d '\r' < "$H/lecteurs.luau" | sed '/^--@@SOURCES/,$d'; sources "$s" client shared/Config/Settings.luau; tr -d '\r' < "$H/lecteurs.luau" | sed '1,/^--@@SOURCES/d'; } > "$out"
		"$LUAU" "$(cygpath -w "$out")" 2>&1 ;;
	reglages)
		{
			cat "$R67/stubs.luau" "$R67/ext29.luau" "$R67/ext38.luau" "$R67/stub-anticheat.luau" "$NOTES/a53-banc/ext51.luau" "$R67/ext67.luau"
			# shellcheck disable=SC2046
			sources "$s" $(grep -E '^FILES=' "$NOTES/reglages-banc/scenarios.sh" | head -1 | sed -E 's/^FILES="(.*)"$/\1/')
			cat "$R67/features.luau" "$R67/pre.on.luau" "$R67/setup.luau" "$NOTES/a53-banc/autres-bancs/compat51.luau" "$R67/lib67.luau" "$NOTES/reglages-banc/lib.reglages.luau"
			echo "MODE = \"$2\"; ON = $(case "$2" in on | clement) echo true ;; *) echo false ;; esac)"
			cat "$H/tests.reglages.luau"
		} | tr -d '\r' > "$out"
		bash "$NOTES/f101-bancs/corrige.sh" reglages bash -c '"$HOME/.rokit/bin/luau.exe" "$1"' _ "$(cygpath -w "$out")" 2>&1 ;;
	esac
}
bilan() { printf '%s\n' "$1" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1; }
echecs() { printf '%s' "$1" | sed -E 's/.*, ([0-9]+) échec.*/\1/'; }
if ! grep -q "^	UltraPerf = true,\|^	UltraPerf = false," <(tr -d '\r' < "$ROOT/src/shared/Config/Features.luau"); then echo "$LABEL : ÉCHEC, interrupteur UltraPerf absent : 1 vérification(s), 1 échec(s)"; exit 1; fi
cp -r "$ROOT/src" "$TMP/on"; cp -r "$ROOT/src" "$TMP/off"
perl -pi -e 's/^(\tUltraPerf(Dev)? = )(true|false),/${1}true,/' "$TMP/on/shared/Config/Features.luau"
perl -pi -e 's/^(\tUltraPerf(Dev)? = )(true|false),/${1}false,/' "$TMP/off/shared/Config/Features.luau"
for p in $PARTS; do
	for mode in $([ "$p" = reglages ] && echo on off clement cachee || echo on); do
		out="$(play "$p" "$mode" "$TMP/$(case "$mode" in off | cachee) echo off ;; *) echo on ;; esac)")"
		if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | head -30 || true; fi
		line="$(bilan "$out")"
		if [ -z "$line" ]; then printf '%s\n' "$out" | tail -15 | cut -c1-400; echo "  $p-$mode : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
		echo "  $p-$mode : $line"
		total=$((total + ${line%% *})); failed=$((failed + $(echecs "$line")))
	done
done
mutant() { # mutant <nom> <partie> <fichier> <perl> <vérification qui doit rougir>
	case " $PARTS " in *" $2 "*) ;; *) return ;; esac
	rm -rf "$TMP/m"; cp -r "$TMP/on" "$TMP/m"; perl -pi -e 's/\r$//' "$TMP/m/$3"; cp "$TMP/m/$3" "$TMP/avant"
	perl -0pi -e "$4" "$TMP/m/$3"
	total=$((total + 1))
	if cmp -s "$TMP/avant" "$TMP/m/$3"; then echo "  ÉCHEC mutant $1 : texte introuvable, rien n'a changé"; failed=$((failed + 1)); return; fi
	local out; out="$(play "$2" on "$TMP/m")"
	if printf '%s\n' "$out" | grep ÉCHEC | grep -qF -- "$5"; then echo "  mutant $1 : attrapé"; else echo "  ÉCHEC mutant $1 : « $5 » n'a pas rougi ($(bilan "$out"))"; failed=$((failed + 1)); fi
}
if [ "${MUTANTS:-1}" = 1 ]; then
	U=client/Controllers/UltraPerfController.luau; S=shared/Config/Settings.luau; V=server/Services/SettingsService.luau; G=client/Controllers/SettingsController.luau
	mutant "valeurs pas rendues" effets $U 's/\(inst :: any\)\[kind\.property\] = was/local _ = was/' "chaque propriété et chaque attribut comme avant"
	mutant "décor pas rendu" effets $U 's/for inst in hidden do\n\t\tpush\(inst\)/for inst in {} :: any do\n\t\tpush(inst)/' "chaque propriété et chaque attribut comme avant"
	mutant "arrivées pas suivies" effets $U 's/table\.insert\(links, Workspace\.DescendantAdded:Connect\(onAdded\)\)//' "objet arrivé après"
	mutant "départs pas rendus" effets $U 's/table\.insert\(links, Workspace\.DescendantRemoving:Connect\(onRemoving\)\)//' "parti de la place"
	mutant "outil rangé pendant la remise" effets $U 's/local leaving = Workspace\.DescendantRemoving:Connect\(onRemoving\)/local leaving = Workspace.DescendantRemoving:Connect(function() end)/' "rangé pendant la remise"
	mutant "cône des vigiles coupé" effets $S 's/ActiveGuards = true/Autre = true/' "vigile, cône et lampe intacts"
	mutant "flèche du tuto coupée" effets $S 's/TutorialArrow = true/Autre = true/' "flèche du tuto visible"
	mutant "piège éteint" effets $U 's/ or CollectionService:HasTag\(node, ULTRA\.KeepTag\)//' "piège armé"
	mutant "pièces solides cachées" effets $U 's/inst\.CanCollide and not solidToo/false/' "pièce solide du décor visible"
	mutant "contour rallumé laissé" effets $U 's/effect\.Enabled = false\n\t\t\tend/end/' "contour rallumé pendant le mode"
	mutant "tout d'un coup" effets $U 's/done < ULTRA\.PerFrame/true/; s/os\.clock\(\) - started < ULTRA\.FrameBudget/true/' "écritures dans une image"
	mutant "budget de temps oublié" effets $U 's/ and os\.clock\(\) - started < ULTRA\.FrameBudget//' "écritures lentes : "
	mutant "proposé sans fin" effets $U 's/(notify\.Show\(OFFER\.Text\)\n\t\t\t)return/$1total, count = 0, 0/' "proposé une seule fois"
	mutant "proposé pendant le tuto" effets $U 's/and not \(type\(step\) == "number" and step > 0\)//' "pendant le tuto : rien"
	mutant "interrupteur ignoré" effets $U 's/if not LiveFeatures\.On\("UltraPerf"\) or not/if not/' "coupé : rien ne change"
	mutant "ULTRA sans PERFORMANCE" effets $S 's/Forced = \{ Perf = true, /Forced = { /' "ULTRA : vaut PERFORMANCE MODE"
	mutant "exclusivité oubliée à l'écran" reglages $G 's/if on and rival and Settings\.Own/if false and rival and Settings.Own/' "PERFORMANCE MODE éteint"
	mutant "exclusivité oubliée au serveur" reglages $V 's/\texclusive\(values, wantedUltra\)\n//' "ULTRA éteint"
	mutant "profil avec les deux accepté" reglages $S 's/if ultra == true and source\.Perf == true then false else flag\(source\.Perf\)/flag(source.Perf)/' "profil avec les deux"
	mutant "pas sauvegardé" reglages $V 's/Ultra = pick\(wantedUltra, old\.Ultra\)/Ultra = old.Ultra/' "sauvegardé : ULTRA seul"
	C=client/Controllers
	mutant "objets toujours animés" lecteurs $C/ItemIdleController.luau 's/ and not Settings\.UltraPerf\(Players\.LocalPlayer\)//' "objet exposé au repos en ULTRA"
	mutant "boucles toujours jouées" lecteurs $C/ItemLoopController.luau 's/ and not Settings\.UltraPerf\(Players\.LocalPlayer\)//' "boucles des objets arrêtées"
	mutant "mutation toujours animée" lecteurs $C/MutationFxController.luau 's/local still = Players[^\n]*/local still = false/' "posée une fois"
	mutant "mutation jamais posée" lecteurs $C/MutationFxController.luau 's/not \(still and not fx\.bursting and fx\.lastAnchor == fx\.anchor\.CFrame\)/not still/' "posée une fois"
	mutant "geste de l'invite" lecteurs $C/PromptDynamicController.luau 's/ or PlayerSettings\.UltraPerf\(localPlayer\)//' "à sa taille tout de suite"
	mutant "contours gardés" lecteurs $C/OutlineController.luau 's/if not ultra and /if /' "contour d'un élément : éteint"
	mutant "foule quand même" lecteurs $C/WitnessCrowdController.luau 's/GetAttribute\("UltraPerfMode"\) == true/GetAttribute("Autre") == true/' "foule : refusée"
	mutant "auras sourdes" lecteurs $C/CosmeticController.luau 's/ or toggle\.Key == "Ultra"//' "n'écoute que VISUAL EFFECTS"
	mutant "vitre creusée" lecteurs $C/ShatterController.luau 's/ or Settings\.UltraPerf\(player\) then/ then/' "jamais en ULTRA"
	mutant "secousses gardées" lecteurs $C/UI/CameraShake.luau 's/Settings\.UltraPerf\(Players\.LocalPlayer\) or //' "secousses : aucune"
	mutant "un lecteur sourd" lecteurs $C/PotionController.luau 's/Settings\.OnVfxChanged\(localPlayer, function/localPlayer:GetAttributeChangedSignal(Settings.VfxAttribute):Connect(function/' "n'écoute que VISUAL EFFECTS"
fi
echo "$LABEL : $total vérification(s), $failed échec(s)"
[ "$failed" = 0 ]
