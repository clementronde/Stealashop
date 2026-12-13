#!/usr/bin/env bash
# Banc decorcollide (Cantin, 14/12 : petit décor cosmétique traversé en poursuite ; Features.DecorNoCollide / …Dev).
# Vrais Server/Services/DecorCollideService, Config/DecorCollide, Config/DeepFreeze et Contract/Tags sur un faux Workspace
# (décor retenu, pièces « jamais », modèles et map ajoutés après le démarrage) ; passes :
#   on   jeu DEV, valeurs du fichier : seul le décor retenu passe dans le groupe DecorPass (joueurs et vigiles le traversent, la vue du vigile reste arrêtée) ;
#   off  jeu PROD, valeurs du fichier : rien ne change, ni groupe ni connexion (comme avant).
# Hors dépôt : rien. « SAUTÉ » sans DecorCollideService (avant ce lot).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : chaque contrôle
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc decorcollide (décor cosmétique sans collision)"
if [ ! -f "$SRC/server/Services/DecorCollideService.luau" ] || [ ! -f "$SRC/shared/Config/DecorCollide.luau" ]; then
	echo "$LABEL : SAUTÉ, pas de DecorCollideService : 0 vérification(s), 0 échec(s)"
	exit 0
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
src() { printf 'local %s = [==========[\n' "$1"; tr -d '\r' < "$SRC/$2"; printf '\n]==========]\n'; }
total=0
failed=0
for PASS in on off; do
	OUT="$TMP/decorcollide.$PASS.luau"
	{
		printf -- 'BANC_PASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		src SERVICE_SOURCE server/Services/DecorCollideService.luau
		src DECOR_SOURCE shared/Config/DecorCollide.luau
		src DEEPFREEZE_SOURCE shared/Config/DeepFreeze.luau
		src FEATURES_SOURCE shared/Config/Features.luau
		src TAGS_SOURCE shared/Contract/Tags.luau
		tr -d '\r' < "$ME/tests.luau" | sed '1{/^--!nocheck$/d}'
	} > "$OUT"
	out="$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)"
	line=$(printf '%s\n' "$out" | grep -oE "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out" | sed "s/^/[$PASS] /"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$PASS] /" || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
