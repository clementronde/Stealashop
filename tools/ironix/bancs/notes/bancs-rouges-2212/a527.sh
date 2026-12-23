#!/usr/bin/env bash
# Faux Humanoid sans hauteur de saut : a527.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a527 a527-banc/run.sh "" "$@"
