#!/usr/bin/env bash
# Passe « colis » du banc scenes2412 (run.sh l'appelle) : vrais StoreHeistService et CarryService, harnais du banc gracefilm, qui
# suppose comme lui les interrupteurs de main d'avant l'alignement (sortie-lot1-banc/coupe.sh, copie de src).
#   bash colis.sh <racine du dépôt> <fichier joué>     MUTANT=<nom> : la même ligne cassée que dans mutants.luau
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="$NOTES"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
set -u
H="$(cd "$(dirname "$0")" && pwd)"
NOTES="$NOTES" bash "$H/../gracefilm-banc/assemble.sh" "${1%/src}/src" "$H/tests.colis.luau" vu > "$2"
if [ -n "${MUTANT:-}" ]; then perl -0pi -e 's/if player:GetAttribute\("CutsceneSafe"\) == true then(\n\t\treturn "dans une sc)/if false then$1/ or die "mutant : ligne introuvable\n"' "$2" || exit 1; fi
"$HOME/.rokit/bin/luau.exe" "$(cygpath -w "$2")"
