#!/usr/bin/env bash
# Tirage forcé de la caisse : nouvelle signature de drawCrate, a412.pl (CrateLuck, Cantin 18/12).
# 24/12 (L-1008) : caisse à 6 objets, celle de la PROD ; ExclusiveCrateFiveDev, allumé ce jour-là, est coupé sur la copie. La
# caisse à 5 objets : banc caisse5.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a412 a485-bancs/a412/run.sh "ExclusiveCrateFive" "$@"
