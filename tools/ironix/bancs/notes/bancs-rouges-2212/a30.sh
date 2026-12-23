#!/usr/bin/env bash
# T26 : vitrine de zone 1 à 15 PV ; 5 PV depuis Zone1WindowHP5 (Clément 14/12). Allumé : banc zone2easy.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a30 a426-banc/autres-bancs/a30/run.sh "Zone1WindowHP5" "$@"
