#!/usr/bin/env bash
# Le banc lit l'attribut CashRegister, que plus aucun écran ne lit et que le serveur n'écrit plus depuis RegisterAttributeOff (Cantin 21/12) ; l'argent des plaques ne change pas.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a129 f107-bancs/a129/run.sh "RegisterAttributeOff" "$@"
