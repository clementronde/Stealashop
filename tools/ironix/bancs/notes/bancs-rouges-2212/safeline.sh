#!/usr/bin/env bash
# Distance de croisière de la map courte (L-873, Clément 13/12) : safeline.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" safeline safeline-banc/run.sh "" "$@"
