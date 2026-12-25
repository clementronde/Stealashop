#!/usr/bin/env bash
# Banc revengeliste2512 (L-1052, Clément 25/12 ; Features.RevengeList) : UI_Revenge avec jusqu'à trois voleurs. Vrais
# TheftScreensController, Motion, HudMask, TopSlot, OfferGate, Net (faux Roblox d'ecransvol) ; bande refaite d'après la note
# docs/claude/notes/2026-12-25_revenge_plusieurs_voleurs.md, posée AVANT les autres éléments du panneau (mêmes noms). Attentes
# écrites à la main d'après cette note : 12 s, 18 s, 1 s sans toucher, prix 19 / 49 / 99.
#   liste   trois vols, chaque bouton et son vol, un achat à la fois, réponses du serveur, même voleur, quatrième offre, croix ;
#   coupe   interrupteur coupé, bande posée : une offre après l'autre, la bande jamais touchée ;
#   sans    interrupteur allumé, bande absente, puis incomplète : une offre après l'autre.
#   chaine  le vrai RevengeService derrière le vrai Net (1 demande par seconde) : bonne fenêtre, bon produit, bonne copie.
#   bash run.sh [racine du dépôt] [parties…]   VERBOSE=1 ; MUTANT=<nom> (mutants.sh)
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASEDIR="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASEDIR="$(cygpath -u "$BASEDIR")"
	for d in "$BASEDIR"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && { NOTES="$d"; break; }; done
fi
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
PARTS="${*:-liste coupe sans chaine}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc revengeliste2512 (UI_Revenge, trois voleurs)"
B60="${NOTES:-}/a62-banc/autres-bancs/a60-banc"; A75="${NOTES:-}/a85-banc/autres-bancs/a75-banc"
if [ ! -f "$B60/stubs.luau" ]; then echo "$LABEL : faux Roblox introuvable : 0 vérification(s), 1 échec(s)"; exit 1; fi
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total=0; failed=0
CLIENT="shared client/Controllers/UI client/Controllers/Escape client/Controllers/HudController.luau client/Controllers/GainController.luau client/Controllers/UiFeelController.luau client/Controllers/NotifyController.luau client/Controllers/WantedController.luau client/Controllers/TheftScreensController.luau server/Services/RevengeService.luau"
sources() {
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
copie() { # <partie> : src, jeu DEV, mutant ; pose COPY
	COPY="$TMP/src-$1"; cp -r "$ROOT/src" "$COPY"
	local F="$COPY/shared/Config/Features.luau"
	perl -pi -e 's/^local ENVIRONMENT: Environment = "Auto"/local ENVIRONMENT: Environment = "Dev"/' "$COPY/shared/Config/ProductIds.luau"
	grep -q '^local ENVIRONMENT: Environment = "Dev"' "$COPY/shared/Config/ProductIds.luau" || { echo "  $1 : environnement pas posé"; return 1; }
	perl -pi -e 's/^(\tRobuxShop = )false,/${1}true,/' "$F"
	[ "$(grep -cE '^	RevengeList(Dev = true| = false),' "$F")" = 2 ] || { echo "  $1 : RevengeList pas à false / true"; return 1; }
	[ "$1" = coupe ] && perl -pi -e 's/^(\tRevengeListDev = )true,/${1}false,/' "$F"
	if [ -n "${MUTANT:-}" ]; then perl "$ME/mutant.pl" "$MUTANT" "$COPY" || { echo "  $1 : mutant $MUTANT pas posé"; return 1; }; fi
	return 0
}
for part in $PARTS; do
	if ! copie "$part"; then failed=$((failed + 1)); continue; fi
	OUT="$TMP/$part.luau"
	{
		echo "MODE = \"$part\""; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
		cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau" "$A75/ext-a75.luau"
		tr -d '\r' < "$ME/../bandeau2212-banc/pre.luau"; tr -d '\r' < "$ME/../ecransvol-banc/pre.luau"
		sources "$COPY" "$CLIENT"
		cat "$B60/setup.luau" "$B60/setup-a60.luau" "$A75/setup-a75.luau"; tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	out=$(timeout 300 "$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "  $part : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | head -40; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $part : $c contrôles, $f raté(s)"; total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
