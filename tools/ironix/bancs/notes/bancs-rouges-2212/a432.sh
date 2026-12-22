#!/usr/bin/env bash
# Pose au point visé : un clic pose aux pieds depuis ClickToPlace (Cantin 14/12), et tout seul depuis AutoFloorPlace (Cantin 18/12). Allumés : bancs clicpose, poseauto.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a432 poseauto-bancs/a432.sh "ClickToPlace AutoFloorPlace" "$@"
