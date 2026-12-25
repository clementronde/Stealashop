#!/usr/bin/env bash
# Banc momentsons2512 (L-1057, Clément 25/12 ; Features.MomentSounds) : la base des sons des moments muets. Vrais Shared/MomentSounds et
# MarkerSoundController ; vrais passages d'AnimationController (marqueur Impact) et d'UiFeelController (arrivée en zone safe), extraits.
#   son absent : rien, sans avertissement ; posé : joué ; interrupteur coupé : comme avant ; Weapons/<Id>_Hit avant le son commun ;
#   Heist_Escape seul ; attrapé, Catch_Slam seul (le choc du vigile reste pour les autres joueurs).
# Mutants : une ligne du vrai code cassée, le banc doit rougir.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(git -C "$H" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total=0; failed=0
embed() { printf 'SOURCES["%s"] = [==========[\n' "$1"; tr -d '\r'; printf '\n]==========]\n'; }
extrait() { tr -d '\r' < "$1" | perl -0ne "print \$1 if /$2/s"; }
C="$ROOT/src/client/Controllers"
for nom in vrai seul couvert arme silence arret; do
	OUT="$TMP/$nom.luau"
	{
		echo "VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"; echo "SOURCES = {}"
		embed moments < "$ROOT/src/shared/MomentSounds.luau"
		embed relais < "$C/MarkerSoundController.luau"
		extrait "$C/UiFeelController.luau" '(\tlocal alone = moments.*?\n\tend\n)\tescapeFov\(\)' | embed arrivee
		extrait "$C/AnimationController.luau" '(\t\t\tlocal name = entry\.Sound\n.*?MarkerSounds\.play\(name, rootPart\(\)\)\n)' | embed coup
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	case "$nom" in
	vrai) m='' ;;
	seul) m='s/if alone and rank < #SAFE\.Sounds then/if false then/' ;;
	couvert) m='s/if moments\.Covered\(name\) then/if false then/' ;;
	arme) m='s/sound\.Parent\.Name == WEAPONS/true/' ;;
	silence) m='s/return if MomentSounds\.On\(\) then MarkerSounds\.find\(name\) else nil/return MarkerSounds.find(name)/' ;;
	arret) m='s/\t\t\t\tsound:Destroy\(\)\n//' ;;
	esac
	if [ -n "$m" ]; then
		cp "$OUT" "$OUT.0"; perl -0pi -e "$m" "$OUT"
		if cmp -s "$OUT" "$OUT.0"; then echo "  ÉCHEC mutant $nom : pas posé"; total=$((total + 1)); failed=$((failed + 1)); continue; fi
	fi
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE '[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$' | tail -1)
	if [ -n "$m" ]; then
		total=$((total + 1))
		if printf '%s\n' "$out" | grep -q '^ÉCHEC '; then echo "  mutant $nom : attrapé"; else echo "  ÉCHEC mutant $nom : pas attrapé (${line:-arrêté})"; failed=$((failed + 1)); fi
		continue
	fi
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "  arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	printf '%s\n' "$out" | grep -E '^(ÉCHEC|ok)' ; n=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) .*/\1/')
	total=$((total + n)); failed=$((failed + f))
done
echo "banc momentsons2512 (sons des moments, base) : $total vérification(s), $failed échec(s)"
[ "$failed" = 0 ]
