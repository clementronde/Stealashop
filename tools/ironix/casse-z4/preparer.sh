#!/usr/bin/env bash
# L-953, raccord Z4 : écrit sur la sortie le code Luau à passer à execute_luau (MCP Studio, Edit) pour préparer SurfacesZ4.
#   bash preparer.sh              place DEV ouverte en Edit (la vraie Zone_4)
#   bash preparer.sh dev-tailles  autre place en Edit (même maillages), découpés aux tailles du DEV (tailles-dev.txt)
set -eu
H="$(cd "$(dirname "$0")" && pwd)"
cd "$H"
cat <<'EOF'
-- L-953, raccord Z4 : préparation des données SurfacesZ4 (outil rejouable, LECTURE SEULE ; rien n'est écrit dans la place).
-- Contenu à passer à execute_luau (MCP Studio, datamodel Edit). Généré par tools/ironix/casse-z4/preparer.sh.
-- Le PreparerZ4 de Clément (tools/clement/ouverture-v29-f27/F27-Z4/PreparerZ4.luau) est recopié ci-dessous TEL QUEL et
-- appelé sur Zone_4 ; il renvoie un dossier SANS parent (aucune écriture, aucune sauvegarde, aucune publication).
--   - DEV ouvert en Edit : TAILLES vide (preparer.sh sans argument) : la vraie workspace.Map.Zone_4.
--   - Autre place (ex. PROD en Edit quand le DEV est en Play) : TAILLES = tailles des pièces du DEV (tailles-dev.txt) ;
--     chaque maillage de la place est lu (même identifiant d'asset) et découpé à la taille qu'il a dans le DEV, par une
--     copie de la zone en tables (aucune instance touchée). Le contrôle 30 entrées / 1 984 cellules de Clément le vérifie.
-- Sortie : _G.SAS_SurfacesZ4 = { [identifiant] = données } (mémoire de Studio) ; lire ensuite avec lire-mcp.luau.
local TAILLES={
EOF
if [ "${1:-}" = "dev-tailles" ]; then
	tr -d '\r' < tailles-dev.txt | awk '{printf " [\"%s\"]={%s,%s,%s,%s,%s,%s},\n",$1,$2,$3,$4,$5,$6,$7}'
fi
echo "}"
echo "local preparer=(function()"
tr -d '\r' < ../../clement/ouverture-v29-f27/F27-Z4/PreparerZ4.luau
sed -n '/^end)()$/,$p' fin-preparer.luau
