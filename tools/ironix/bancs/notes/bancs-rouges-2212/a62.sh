#!/usr/bin/env bash
# K4 : gain de cash au ramassage, retiré par CollectCashFlyOff (L-816, Clément 12/12, Cantin 14/12). Allumé : banc l816.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a62 pc3-lot98-bancs/a62/run.sh "CollectCashFlyOff" "$@"
