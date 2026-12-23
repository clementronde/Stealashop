#!/usr/bin/env bash
# C, E, F : « +$X » du ramassage, retiré par CollectCashFlyOff (L-816, Clément 12/12, Cantin 14/12) ; C3 : son de l'encaissement automatique, retiré par PassiveIncomeSilent (L-887, Clément 13/12). Allumé : banc l816.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" autopop autopop-banc/run.sh "CollectCashFlyOff PassiveIncomeSilent" "$@"
