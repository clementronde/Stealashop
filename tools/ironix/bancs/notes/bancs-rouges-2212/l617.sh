#!/usr/bin/env bash
# Effet d'un palier payé coupé avec sa vente, avant PaidEffectKept (Cantin 13/12) ; caisse exclusive éteinte (rallumée par Cantin 18/12 : son prix se lit même boutique coupée). Allumés : bancs pc1712donneesachats, caisse5.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" l617 l617-banc/run.sh "PaidEffectKept RobuxCrate" "$@"
