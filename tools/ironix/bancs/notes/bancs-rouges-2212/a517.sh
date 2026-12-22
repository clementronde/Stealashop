#!/usr/bin/env bash
# VehicleBoxZoneRarity (Cantin 13/12, décision n° 5) allumé en PROD aussi depuis le 17/12 (« plus aucune différence entre dev et prod »). Voir a517.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a517 a584-bancs/a517.sh "" "$@"
