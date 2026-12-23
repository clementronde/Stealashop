#!/usr/bin/env bash
# PLACE ouvre le mode pose ; un seul clic pose l'objet depuis AutoFloorPlace (Cantin 18/12). Badge à la face avant de la boîte ; collé aux pièces depuis ProtoFidelityWorld (audit copie conforme, Cantin 15/12). Allumés : bancs poseauto, fidelitemonde.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a118 f101-bancs/a118/run.sh "AutoFloorPlace ProtoFidelityWorld" "$@"
