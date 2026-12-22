#!/usr/bin/env bash
# Tirage forcé de la caisse : nouvelle signature de drawCrate, a412.pl (CrateLuck, Cantin 18/12).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a412 a485-bancs/a412/run.sh "" "$@"
