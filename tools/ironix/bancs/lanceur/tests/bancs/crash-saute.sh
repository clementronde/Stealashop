#!/usr/bin/env bash
# Forme d'a31 du 09-11/12 : un scénario plante (erreur Luau du faux Roblox) et affiche des ÉCHEC sans ligne de comptes, le
# scénario suivant est SAUTÉ, le banc rend 0 : l'ancien recu.pl y voyait « SUCCES, 0 vérification (banc SAUTÉ) ».
echo "== A. Config/Items : 83 objets"
echo "  ÉCHEC 83 objets (119)"
echo 'C:/x/run.luau:55674: Folder « Icons » : membre inconnu « ICON_Z2_BallonDeFoot »'
echo "stacktrace:"
echo "[C] function error"
echo "a31 reel : SAUTÉ, client/Controllers/Unbox/Reel.luau absent : 0 vérification(s), 0 échec(s)"
exit 0
