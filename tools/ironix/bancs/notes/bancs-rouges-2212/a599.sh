#!/usr/bin/env bash
# Le rideau d'avant NpcWindowRegen (Cantin et Clément 14/12, c70d061a) : la vitrine des magasins PNJ passe aussi dans le groupe GuardShutter. Allumé : bancs vitrepnj et vigilevitre.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a599 a599-banc/run.sh "NpcWindowRegen" "$@"
