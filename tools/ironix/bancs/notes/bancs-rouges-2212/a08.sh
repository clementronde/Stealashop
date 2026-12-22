#!/usr/bin/env bash
# HitController lit Config/AnimFeel depuis L-988 (a6d2c6ce, Cantin 22/12) : module monté dans le faux arbre. Coupés : Zone1WindowHP5 (Clément 14/12) et WindowHitSmooth (Cantin 21/12), plus récents que le banc.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a08 a284-banc/autres-bancs/a08/regen10.sh "Zone1WindowHP5 WindowHitSmooth" "$@"
