#!/usr/bin/env bash
# Un son par marqueur du joueur, sauf 7 marqueurs dont le son vient d'ailleurs, nommés un par un (a09.pl).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a09 c0612-bancs/a09/run.sh "" "$@"
