#!/usr/bin/env bash
# Jeu démarré tel qu'en PROD : faux Roblox complété (UserService, réglage des écrans de Roblox gardé) et panneau de la zone 4 (Cantin 22/12). Voir prodmode.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" prodmode prodmode-banc/run.sh "" "$@"
