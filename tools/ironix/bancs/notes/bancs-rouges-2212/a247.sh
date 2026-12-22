#!/usr/bin/env bash
# Nombre de produits en vente au démarrage de la boutique : 40 (cadeaux, +1 LEVEL et ×2 hors ligne ajoutés depuis). Voir a247.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a247 a584-bancs/a247.sh "" "$@"
