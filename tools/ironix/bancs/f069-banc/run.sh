#!/usr/bin/env bash
# Banc f069 (chantier de fidélité, lot J, F-069) : l'ancien encaissement CollectFeelController n'est plus câblé.
# Lecture des sources (pas de Roblox), deux passes :
#   coupe    config du jeu (UiMotion.CollectFeel.Enabled et Text.Enabled = false) ;
#   allume   les deux allumés sur une copie : même résultat, rien dans GainController ni dans un autre module de src
#            (hors CollectFeelController lui-même, laissé en place pour les bancs a401/a422) ne le lit ou le requiert.
# Rouge sur la base 56870949 / 1cacb34e : GainController contenait sibling("CollectFeelController"), collectFeel et COLLECT_TEXT.
#   bash run.sh [racine du dépôt]
set -u
ROOT="${1:-$(git rev-parse --show-toplevel)}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0; failed=0
check() { total=$((total + 1)); if [ "$2" = "0" ]; then echo "  ok   $1"; else echo "  ECHEC $1"; failed=$((failed + 1)); fi; }
for PASS in coupe allume; do
	COPY="$TMP/$PASS"; cp -r "$SRC" "$COPY"
	if [ "$PASS" = allume ]; then
		perl -0pi -e 's/(CollectFeel = \{\s*\n\s*Enabled = )false/${1}true/; s/(Text = \{\s*\n\s*Enabled = )false/${1}true/' "$COPY/shared/Config/UiMotion.luau"
		n=$(grep -cE "^\s+Enabled = true, -- a401" "$COPY/shared/Config/UiMotion.luau")
		check "$PASS : interrupteurs CollectFeel posés ($n)" "$([ "$n" = 2 ] && echo 0 || echo 1)"
	fi
	G="$COPY/client/Controllers/GainController.luau"
	# Lignes de code seulement (commentaires retirés).
	CODE="$(tr -d '\r' < "$G" | sed -E 's/^\s*--.*$//; s/\s--[^"]*$//')"
	for tok in 'CollectFeelController' 'collectFeel' 'COLLECT_TEXT' 'CollectFeel'; do
		echo "$CODE" | grep -q "$tok"; check "$PASS : GainController ne lit pas $tok" "$([ $? = 0 ] && echo 1 || echo 0)"
	done
	# Un require ou un sibling( du nom, dans une ligne qui n'est pas un commentaire, ailleurs que dans le contrôleur lui-même.
	others="$(cd "$COPY" && grep -rnE '(require|sibling|FindFirstChild|WaitForChild)[^-]*CollectFeelController' --include='*.luau' . | grep -v 'client/Controllers/CollectFeelController.luau' || true)"
	check "$PASS : aucun autre module de src ne le requiert" "$([ -z "$others" ] && echo 0 || echo 1)"
done
echo "banc f069 (CollectFeelController retiré du câblage) : $((total - failed)) vérification(s), $failed échec(s)"
[ "$failed" = 0 ]
