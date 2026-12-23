#!/usr/bin/env bash
# Bouton rond × 1,18 pendant le glisser : la taille du prototype depuis ProtoFidelityUi (audit copie conforme, Cantin 15/12). Allumé : banc fideliteui.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a67 f101-bancs/a67/run.sh "ProtoFidelityUi" "$@"
