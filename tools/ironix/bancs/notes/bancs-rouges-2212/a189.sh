#!/usr/bin/env bash
# N3 : son de réussite au clic ; il attend la réponse du serveur depuis SuccessOnConfirm (L-532, L-464, Clément, 23/12). Allumé : banc petitssons.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a189 a256-banc/autres-bancs/a189/run.sh "SuccessOnConfirm" "$@"
