#!/usr/bin/env bash
# Banc poseauto, passe « dedans » (Cantin 18/12, correctif d'AutoFloorPlace : la pose automatique seulement DANS sa
# boutique, décidée par le serveur d'après le HumanoidRootPart) : vrais InventoryController et UnboxService sur le harnais
# de clicpose (son run.sh copié tel quel dans un dossier passager, avec dedans/pre.luau et dedans/tests.luau à la place des
# siens), AutoFloorPlace allumé. MUTANT=garde : garde « joueur dans sa boutique » retirée d'une copie de src (doit rougir).
# Entrée du lanceur :  "poseautodedans:$REPO/tools/ironix/bancs/poseauto-banc/dedans.sh:$REPO"
#   bash dedans.sh [racine du dépôt]   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
REPO="${1:-/c/StealAShop}"; REPO="${REPO%/src}"
LABEL="banc poseauto dedans (pose automatique seulement dans sa boutique)"
grep -q "AutoFloorPlace = " "$REPO/src/shared/Config/Features.luau" 2>/dev/null || { echo "$LABEL : SAUTÉ, AutoFloorPlace absent : 0 vérification(s), 0 échec(s)"; exit 0; }
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/banc"
cp "$H/../clicpose-banc/run.sh" "$T/banc/run.sh"
cp "$H/dedans/pre.luau" "$T/banc/pre.luau"
cp "$H/dedans/tests.luau" "$T/banc/tests.luau"
ROOT="$REPO"
case "${MUTANT:-}" in
	"") ;;
	garde)
		mkdir -p "$T/repo"
		cp -r "$REPO/src" "$T/repo/src"
		if [ -f "$REPO/.git" ]; then cp "$REPO/.git" "$T/repo/.git"; elif [ -d "$REPO/.git" ]; then echo "gitdir: $(cd "$REPO/.git" && pwd)" > "$T/repo/.git"; fi
		for p in tools/ironix/commun tools/ironix/sortie-v1-candidate.changements.tsv; do
			if [ -e "$REPO/$p" ]; then mkdir -p "$T/repo/$(dirname "$p")" && cp -r "$REPO/$p" "$T/repo/$p"; fi
		done
		perl -0pi -e 's/if root == nil or not insideFootprint\(bounds, root\.Position, 0\) then/if false then/' "$T/repo/src/server/Services/UnboxService.luau"
		grep -qF "if false then" "$T/repo/src/server/Services/UnboxService.luau" || { echo "$LABEL : mutant non appliqué : 0 vérification(s), 1 échec(s)"; exit 1; }
		ROOT="$T/repo"; LABEL="$LABEL [MUTANT : garde retirée]" ;;
	*) echo "$LABEL : MUTANT inconnu (garde) : 0 vérification(s), 1 échec(s)"; exit 1 ;;
esac
out=$(CLICPOSE_PASSES=on bash "$T/banc/run.sh" "$ROOT" 2>&1)
printf '%s\n' "$out" | grep -v "^banc clicpose" | grep -v "^  on :" || true
line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
[ -z "$line" ] && { echo "$LABEL : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; }
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
echo "$LABEL : $line"
exit $((f > 0))
