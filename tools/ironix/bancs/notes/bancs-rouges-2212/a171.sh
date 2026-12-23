#!/usr/bin/env bash
# a38/off : boutique coupée, plus aucun effet ; un gamepass payé garde le sien depuis PaidEffectKept (Cantin 13/12), et l'attribut CashRegister n'est plus écrit depuis RegisterAttributeOff (Cantin 21/12). a38/client : boosts d'avant VipAndX2Boosts (L-886) et LockOffersL901 (L-901, Clément 14/12). Le reste : a171.pl. Allumés : bancs achatsdecisions, boutique1412.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a171 f107-bancs/a171/run.sh "PaidEffectKept VipAndX2Boosts LockOffersL901 RegisterAttributeOff" "$@"
