#!/usr/bin/env bash
# Un son par marqueur du joueur, sauf 14 animations nommées une par une, dont le son vient d'ailleurs ou n'est pas choisi (a09.pl).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a09 c0612-bancs/a09/run.sh "" "$@"
