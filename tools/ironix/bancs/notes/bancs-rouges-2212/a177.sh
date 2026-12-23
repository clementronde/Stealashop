#!/usr/bin/env bash
# PV de la vitre posés sur la vitre (WindowHPOnGlass, L-889, Clément 13/12) : le faux billboard du banc n'a pas de SizeOffset. Allumé : banc vitres889.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a177 a194-banc/autres-bancs/a177/run.sh "WindowHPOnGlass" "$@"
