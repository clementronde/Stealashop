#!/usr/bin/env bash
# Comme a85 : Lock « 30s ▶ 45s », 5 s de plus par niveau depuis LockPlusFive (Clément, précisé par Cantin 14/12). Allumé : banc lockplus5.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a471 doorbreaker-banc/a471.sh "LockPlusFive" "$@"
