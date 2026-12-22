#!/usr/bin/env bash
# Le banc lit l'onglet dans l'instant du clic ; depuis ProtoFidelityUi (audit copie conforme, Cantin 15/12), les onglets sortent puis rentrent (Motion.Swap). Allumé : banc fideliteui.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a61 l741-bancs/a61/run.sh "ProtoFidelityUi" "$@"
