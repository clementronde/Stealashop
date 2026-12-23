#!/usr/bin/env bash
# 26 commandes d'admin au lieu de 22 : attente de a98.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" adminonglets admin-onglets-banc/run.sh "" "$@"
