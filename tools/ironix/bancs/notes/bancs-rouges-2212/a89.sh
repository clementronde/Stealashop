#!/usr/bin/env bash
# Faux arbre sans Shared/PerfLite (MobilePerfLite, Cantin 18/12) : perflite.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a89 a246-banc/autres-bancs/a89/run.sh "" "$@"
