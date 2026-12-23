#!/usr/bin/env bash
# Objet tombé gardé 90 s au lieu de 15 (Cantin 18/12) : a114.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a114 a453-banc/s/a114.sh "" "$@"
