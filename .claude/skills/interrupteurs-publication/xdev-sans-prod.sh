#!/usr/bin/env bash
# Liste les fonctions allumées dans le DEV seulement (XDev = true et X = false dans Config/Features).
# Règle DEV = PROD (Cantin, 11/12) : avant de dire « tu peux publier », chacune est soit validée (X = true),
# soit rangée dans la Réserve (XDev = false). Sortie 1 si la liste n'est pas vide.
# Usage : bash .claude/skills/interrupteurs-publication/xdev-sans-prod.sh [racine du dépôt]
set -euo pipefail
racine="${1:-$(git rev-parse --show-toplevel)}"
perl -ne '
	if (/^\t(\w+?)(Dev)? = (true|false),/) { if ($2) { $d{$1} = $3 } else { $x{$1} = $3 } }
	END {
		my @l = grep { $d{$_} eq "true" && ($x{$_} // "") eq "false" } sort keys %d;
		print "$_\n" for @l;
		printf "%d fonction(s) allumée(s) dans le DEV seulement\n", scalar @l;
		exit(@l ? 1 : 0);
	}
' "$racine/src/shared/Config/Features.luau"
