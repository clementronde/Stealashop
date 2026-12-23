#!/usr/bin/env bash
# G3 : « +$X » du ramassage, retiré par CollectCashFlyOff (L-816, Clément 12/12, Cantin 14/12). Allumé : banc l816.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a71 a71-banc/run.sh "CollectCashFlyOff" "$@"
