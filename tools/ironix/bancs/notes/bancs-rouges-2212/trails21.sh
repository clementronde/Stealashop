#!/usr/bin/env bash
# Passe coupée : trail d'un profil gardé équipé tel quel ; le plus rapide s'équipe seul au chargement depuis AutoEquipFastestTrail (L-935 point 27, Cantin 17/12). Allumé : banc trailrapide. Zone 7 ouverte au DEV le 23/12 (L-1019) : coupée ici, prouvée par zone7, zone7prep et zone7dev.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" trails21 trails21-banc/run.sh "AutoEquipFastestTrail Zone7" "$@"
