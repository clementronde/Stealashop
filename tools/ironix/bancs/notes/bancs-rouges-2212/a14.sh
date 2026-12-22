#!/usr/bin/env bash
# La caisse d'avant RegisterAttributeOff (N3, Cantin 21/12) : l'attribut CashRegister de la parcelle n'est plus écrit (personne ne le lit).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a14 f107-bancs/a14/run.sh "RegisterAttributeOff" "$@"
