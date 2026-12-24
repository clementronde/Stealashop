#!/usr/bin/env bash
# Anciens profils : deux exclusions de Cantin levées depuis (LockpickOnOpen 17/12, RobuxCrate 18/12), cadeau de fin du tuto (Cantin 24/12), GetPassOwnershipAsync du faux Roblox (PassTrials, 22/12) (profils.pl).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" profils prodmode-banc/profils.sh "" "$@"
