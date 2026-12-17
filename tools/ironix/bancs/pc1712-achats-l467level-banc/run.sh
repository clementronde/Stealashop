#!/usr/bin/env bash
# Banc pc1712-achats-l467level (17/12 tard, parcours T-884 vérifié par Claude) : le banc l467level (+1 LEVEL du tapis en
# Robux) tel quel, passes on, off, shopoff et test, sauf la pose des Ids de banc 9701 à 9705 : l467level ne remplaçait que
# des Ids à 0 (« { Id = 0, Price = 19 … ») ; depuis d6d8c02d (17/12 tard) les 5 paliers ont leurs Ids PROD créés par Open
# Cloud, la pose échoue et chaque passe s'arrête (« Ids de banc pas posés »). Ici, la pose remplace l'Id quel qu'il soit.
# Passes écartées, devenues sans objet : noid (Ids à 0, produits pas créés : ils le sont) et prod (« TreadmillLevelRobux
# coupé dans le fichier » : il est allumé depuis le 17/12 tard ; un jeu non DEV avec le fichier tel quel = la passe on).
# tests.luau et le reste du banc : ceux de l467level (lus sur place, jamais modifiés sur le disque).
#   bash run.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
LV="$ME/../l467level-banc"
[ -f "$LV/run.sh" ] || { echo "banc pc1712-achats-l467level : l467level-banc introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
cp "$LV"/*.luau "$TMP/" 2>/dev/null
perl -pe 's/\{ Id = \)0\(, Price = \)/{ Id = )\\d+(, Price = )/' "$LV/run.sh" > "$TMP/run.sh"
if [ "$(diff "$LV/run.sh" "$TMP/run.sh" | grep -c '^[<>]')" != "2" ]; then
	echo "banc pc1712-achats-l467level : pose des Ids de l467level introuvable ou changée : 0 vérification(s), 1 échec(s)"
	exit 1
fi
L467_PASSES="on off shopoff test" bash "$TMP/run.sh" "$@" | sed 's/^banc l467level /banc pc1712-achats-l467level (l467level, Ids PROD remplacés) /'
exit "${PIPESTATUS[0]}"
