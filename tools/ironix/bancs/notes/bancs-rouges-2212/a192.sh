#!/usr/bin/env bash
# Objet lâché à la capture : 90 s au sol au lieu de 15, Cantin 18/12 (Bat.DroppedLifetime) (a192.pl).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a192 a453-banc/s/a192.sh "" "$@"
