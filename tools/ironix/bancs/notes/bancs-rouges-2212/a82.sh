#!/usr/bin/env bash
# Faux arbre sans Shared/PerfLite (MobilePerfLite, Cantin 18/12) : perflite.pl. Faux Color3 sans fromRGB : a82.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a82 a181-banc/autres-bancs/a82/run.sh "" "$@"
