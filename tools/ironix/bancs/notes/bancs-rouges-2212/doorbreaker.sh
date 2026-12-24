#!/usr/bin/env bash
# Faux arbre sans Shared/CashShort (« pas assez d'argent », CashShortOffer, Cantin 24/12) : doorbreaker.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" doorbreaker doorbreaker-banc/run.sh "" "$@"
