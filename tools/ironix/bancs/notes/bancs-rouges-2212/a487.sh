#!/usr/bin/env bash
# Distance de croisière de la poursuite V3 : 13 studs depuis la map courte (L-873, Cantin et Clément 13/12). Voir a487.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a487 a487-banc/run.sh "" "$@"
