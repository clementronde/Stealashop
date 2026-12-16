#!/usr/bin/env bash
# Banc crochetage (dossier des notes) sur une copie de src où UnboxV22Fixes et UnboxV22FixesDev sont coupés (coupe.sh).
exec bash "$(cd "$(dirname "$0")" && pwd)/coupe.sh" crochetage-banc/run.sh "$@"
