#!/usr/bin/env bash
# Simule une fusion pendant le lancement : src du dépôt testé change pendant que les bancs tournent.
echo "-- changé pendant le lancement" >> "$1/src/x.luau"
echo "banc changesrc : 1 vérification(s), 0 échec(s)"
