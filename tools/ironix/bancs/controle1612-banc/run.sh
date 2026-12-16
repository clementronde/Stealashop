#!/usr/bin/env bash
# Banc controle1612 (Cantin 16/12, protocole « Du visuel au jeu ») : Contract/Controle, contrôle commun en lecture seule, sur de
# faux arbres (faux.luau), avec les vraies fiches de Contract/UI et un mini contrat écrit à la main. Cas positifs et négatifs
# (défauts réels du 16/12 : boutons d'achat en Frame, READY! au repos, doublon d'écran actif, élément absent), cas INCOMPLET,
# contrôle indépendant des faux arbres. Attentes en littéraux (tests.luau).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
# Base sans Contract/Controle : ERREUR (fichier absent), le banc ne passe jamais au vert.
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
C="$ROOT/src/shared/Contract"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc controle1612 (contrôle commun en lecture seule, faux arbres)"
for f in Find UI Controle; do
	[ -f "$C/$f.luau" ] || { echo "$LABEL : Contract/$f.luau absent : 0 vérification(s), 1 échec(s)"; exit 1; }
done
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
GEN="$ROOT/tools/ironix/contrat/controle-studio.sh"
gen_ok=0
if [ -f "$GEN" ] && bash "$GEN" > "$TMP/commande.luau"; then gen_ok=1; fi
{
	echo "--!nocheck"
	# Extrait de Contract/UI embarqué par le lanceur Studio (comparé au contrat complet dans tests.luau).
	if [ "$gen_ok" = 1 ]; then
		printf 'EXTRAIT_SRC = [==========[\n%s\nreturn UI\n]==========]\n' "$(grep "^local UI = {" "$TMP/commande.luau")"
	fi
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
	for f in Find UI Controle; do
		printf 'local %s_SRC_ = [==========[\n%s\n]==========]\n' "$(echo $f | tr a-z A-Z)" "$(tr -d '\r' < "$C/$f.luau")"
	done
	echo 'FIND_SRC, UI_SRC, CONTROLE_SRC = FIND_SRC_, UI_SRC_, CONTROLE_SRC_'
	tr -d '\r' < "$ME/faux.luau"
	tr -d '\r' < "$ME/tests.luau"
} > "$TMP/run.luau"
out=$("$LUAU" "$(cygpath -w "$TMP/run.luau")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|attempt" | head -40; fi
line=$(printf '%s\n' "$out" | grep -E "^banc controle1612 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -20
	echo "$LABEL : arrêté avant la fin : 0 vérification(s), 1 échec(s)"
	exit 1
fi
c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
echo "  faux arbres : $c vérification(s), $f échec(s)"

# Lanceur Studio (tools/ironix/contrat/controle-studio.sh) : la commande générée se compile et s'exécute hors Studio sur un faux
# `game` ; Play en cours, mauvaise place et StarterGui vide donnent INCOMPLET, jamais un succès.
if [ "$gen_ok" != 1 ]; then
	echo "  lanceur : $GEN absent ou génération en échec"; f=$((f + 1))
else
	for mode in play place vide; do
		{
			echo "--!nocheck"
			tr -d '\r' < "$ME/faux.luau"
			cat <<EOF
local STARTER = new("Folder", "StarterGui")
local RS = new("Folder", "ReplicatedStorage")
game = { PlaceId = if "$mode" == "place" then 1 else 131580149465482, PlaceVersion = 2700, GetService = function(_, name)
	if name == "RunService" then return { IsRunning = function() return "$mode" == "play" end } end
	if name == "StarterGui" then return STARTER end
	if name == "ReplicatedStorage" then return RS end
	return new("Folder", name)
end }
local result = (function()
EOF
			cat "$TMP/commande.luau"
			echo "end)()"
			echo 'print("RETOUR " .. tostring(type(result) == "string" and #result > 0))'
		} > "$TMP/lanceur.$mode.luau"
		lout=$("$LUAU" "$(cygpath -w "$TMP/lanceur.$mode.luau")" 2>&1)
		case "$mode" in play) want="INCOMPLET MODE" ;; place) want="INCOMPLET PLACE" ;; vide) want="INCOMPLET ZERO_CIBLE" ;; esac
		c=$((c + 1))
		if printf '%s\n' "$lout" | grep -q "^\[Contrôle\] $want" && printf '%s\n' "$lout" | grep -q "^\[Contrôle\] FIN INCOMPLET" && printf '%s\n' "$lout" | grep -q "^RETOUR true"; then
			[ "${VERBOSE:-}" = "1" ] && echo "  ok  lanceur $mode : $want, FIN INCOMPLET"
		else
			printf '%s\n' "$lout" | tail -8
			echo "  ÉCHEC  lanceur $mode : « $want » et « FIN INCOMPLET » attendus"
			f=$((f + 1))
		fi
	done
fi
echo "$LABEL : $c vérification(s), $f échec(s)"
[ "$f" = "0" ] && [ "$c" != "0" ]
