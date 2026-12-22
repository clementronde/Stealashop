#!/usr/bin/env bash
# Les chances d'avant LuckP3 (Cantin 18/12 : ×2 + ×3 = ×5, plus ×6 ; rayons par cran). Allumé : banc luckp3 (tirage et vue des chances).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a584 a584-banc/run.sh "LuckP3" "$@"
