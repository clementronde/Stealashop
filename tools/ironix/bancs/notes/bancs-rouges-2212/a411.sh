#!/usr/bin/env bash
# A7 : place des remotes dans la liste, sans effet en jeu ; attente à jour dans a411.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a411 a522-bancs/a411/run.sh "" "$@"
