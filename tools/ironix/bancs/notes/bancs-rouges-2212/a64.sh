#!/usr/bin/env bash
# C5 : argent qui vole du centre à l'encaissement des gains hors ligne, retiré par HudFixes1612 (L-935 point 10, Clément 16/12). Allumé : banc hud1612.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a64 f101-bancs/a64/run.sh "HudFixes1612" "$@"
