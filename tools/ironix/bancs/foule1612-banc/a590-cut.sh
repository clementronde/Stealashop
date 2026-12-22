#!/usr/bin/env bash
# Le banc a590 (passants du marché, 02/12) attend la balade d'avant : vitesse WalkSpeed partout, passant immobile pendant
# Look. Avec Features.CrowdVarietyDev allumé (L-935 point 21, 16/12) la balade est variée dans le jeu DEV : ce
# banc tourne donc avec CrowdVarietyDev coupé (comme a705 coupe PassersbyZ2Dev pour sa partie « cut »). La copie de a590 vit dans un
# dossier temporaire ; rien n'est modifié dans le dossier des notes.
#   bash a590-cut.sh [racine du dépôt]
set -u
N="${A590_DIR:-C:/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3/a590-banc}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cp -r "$N/." "$TMP/"
# après la ligne qui écrit les sources, avant celle qui recopie le harnais : une ligne Lua qui coupe CrowdVariety et
# CrowdVarietyDev (22/12 : X vaut true partout depuis l'alignement PROD = DEV, Cantin 17/12, f0cd3ef2)
printf '%s\n' "		if [ \"\$part\" != off ]; then echo 'SOURCES[\"shared/Config/Features.luau\"] = (string.gsub(SOURCES[\"shared/Config/Features.luau\"], \"(\\n%s+CrowdVariety%w*) = true\", \"%1 = false\"))'; fi" > "$TMP/inject.txt"
sed '/FILES | awk/r '"$TMP/inject.txt" "$N/run.sh" > "$TMP/run.sh"
exec bash "$TMP/run.sh" "$@"
