#!/usr/bin/env bash
# Barre du bas gardée sous la fenêtre Display ; cachée depuis DisplayHidesHotbar (L-404, Clément 25/11 ; 23/12).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" f70c1 f101-bancs/f70c1/run.sh "DisplayHidesHotbar" "$@"
