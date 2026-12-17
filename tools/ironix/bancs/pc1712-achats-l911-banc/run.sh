#!/usr/bin/env bash
# Banc pc1712-achats-l911 (17/12 tard, parcours T-868 vérifié par Claude) : le banc l911 (pub du tapis, pub de chargement)
# tel quel, sauf UN contrôle de préparation : depuis d6d8c02d (Id PROD d'AdSpeedX2 créé par Open Cloud), la ligne
# « Id = ProductIds.Pick("AdSpeedX2", …), -- 17/12 tard … » porte un commentaire ; l911 remplace bien l'Id par celui du
# banc mais son contrôle `grep -qE "^		Id = $ID,$"` refuse le commentaire et arrête chaque passe (0 vérification).
# Ici, ce contrôle accepte un commentaire après la virgule ; tests.luau et le reste du banc sont ceux de l911 (lus sur
# place, jamais copiés ni modifiés sur le disque).
#   bash run.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
L911="$ME/../l911-banc"
[ -f "$L911/run.sh" ] && [ -f "$L911/tests.luau" ] || { echo "banc pc1712-achats-l911 : l911-banc introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
cp "$L911/tests.luau" "$TMP/tests.luau"
perl -pe 's/grep -qE "\^\t\tId = \$ID,\$"/grep -qE "^\t\tId = \$ID,(\\s*--.*)?\\r?\$"/' "$L911/run.sh" > "$TMP/run.sh"
if cmp -s "$L911/run.sh" "$TMP/run.sh" || [ "$(diff "$L911/run.sh" "$TMP/run.sh" | grep -c '^[<>]')" != "2" ]; then
	echo "banc pc1712-achats-l911 : contrôle de l'Id de l911 introuvable ou changé (une seule ligne attendue) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
bash "$TMP/run.sh" "$@" | sed 's/^banc l911 /banc pc1712-achats-l911 (l911 corrigé : Id commenté) /'
exit "${PIPESTATUS[0]}"
