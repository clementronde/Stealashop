#!/usr/bin/env bash
# Le code du jeu plante pendant le banc (erreur dans un module de src) : vrai échec du jeu.
echo 'C:/x/run.luau:1071: [string "server/Services/GuardService.luau"]:5380: attempt to index nil with '"'"'Spot'"'"
echo "stacktrace:"
echo "C:/x/run.luau:1071 function requireModule"
exit 1
