#!/usr/bin/env bash
# CarryController lit Shared/CarryVisualFind depuis le 18/12 (9ed9cd06, perf phase 3) : module monté dans le faux arbre (a41-anim.pl).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a41-anim a220-banc/autres-bancs/a41-anim/run.sh "" "$@"
