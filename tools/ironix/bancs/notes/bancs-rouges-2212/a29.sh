#!/usr/bin/env bash
# L'objet porté d'avant CarryVisualOutside (Cantin 18/12, 9ed9cd06) : il est rangé dans Workspace/CarryVisuals, le banc le cherche dans le personnage.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a29 a493-bancs/a29/run.sh "CarryVisualOutside" "$@"
