#!/usr/bin/env bash
# Banc fidelitelotH (chantier de fidélité, lot H, 16/12 : F-084, F-088, F-020). Vrais VfxController, CelebrationService,
# Config/Vfx, Rarities, Items, Features, LiveFeatures et Net/Definitions dans un faux Roblox minimal (arbre d'Instance,
# horloge simulée) ; sources de TruckController, ArmoredVanController et ShelfOpenController lues pour les branchements.
# Quatre passes sur une copie de src où les interrupteurs du lot sont posés :
#   on    TruckExplosionFx, FireworksRarity, EventShelfSounds à true (PROD allumée)
#   dev   X à false, XDev à true, jeu DEV (ProductIds.IsDev = true)
#   prod  X à false, XDev à true, hors DEV (IsDev = false) : comme éteint
#   off   X et XDev à false : exactement comme avant
# Attentes en littéraux (couleurs de Config/Rarities lues dans le fichier, 16/12). Rouge sur la base du chantier.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-.}"; ROOT="${ROOT%/src}"; ROOT="$(cd "$ROOT" && pwd)"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0; failed=0
for PASS in on dev prod off; do
	COPY="$TMP/src-$PASS"
	cp -r "$SRC" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	case "$PASS" in on) X=true; XD=true ;; dev | prod) X=false; XD=true ;; off) X=false; XD=false ;; esac
	perl -pi -e "s/^(\\t)(TruckExplosionFx|FireworksRarity|EventShelfSounds) = (true|false),/\${1}\${2} = $X,/; s/^(\\t)(TruckExplosionFxDev|FireworksRarityDev|EventShelfSoundsDev) = (true|false),/\${1}\${2} = $XD,/; s/^(\\t)SecuredFireworks = (true|false),/\${1}SecuredFireworks = true,/" "$F"
	OUT="$TMP/lotH.$PASS.luau"
	{
		printf 'PASS = "%s"\n' "$PASS"
		echo "SOURCES = {}"
		for f in shared/Config/DeepFreeze.luau shared/Config/Vfx.luau shared/Config/Rarities.luau shared/Config/Items.luau shared/Config/Features.luau \
			shared/Config/LiveFeatures.luau shared/LiveFeatures.luau shared/Net/Definitions.luau client/Controllers/VfxController.luau \
			server/Services/CelebrationService.luau client/Controllers/TruckController.luau client/Controllers/ArmoredVanController.luau \
			client/Controllers/ShelfOpenController.luau; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"
			tr -d '\r' < "$COPY/$f"
			printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|rror" | sed "s/^/[$PASS] /" || true; fi
	line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "  $PASS : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c)); failed=$((failed + f))
done
echo "banc fidelitelotH (explosion du camion, feux d'artifice par rareté, sons des rayons d'événement) : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
