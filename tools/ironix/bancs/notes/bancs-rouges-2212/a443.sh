#!/usr/bin/env bash
# Poursuite V3 sur la map courte : attentes à jour dans a443.pl (ShortCorridor, L-873, 13/12).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a443 a443-banc/run.sh "" "$@"
