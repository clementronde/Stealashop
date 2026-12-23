#!/usr/bin/env bash
# Objet tombé gardé 90 s au lieu de 15 (Cantin 18/12) : a127.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a127 a453-banc/s/a127.sh "" "$@"
