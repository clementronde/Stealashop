#!/usr/bin/env bash
# Le banc casse sur un require (module du banc absent) : vrai luau.exe s'il est là, sinon sa sortie exacte.
L="$HOME/.rokit/bin/luau.exe"; T="$(mktemp -d)"
printf 'local m = require("./absent")\nprint("banc require : 1 vérification(s), 0 échec(s)")\n' > "$T/run.luau"
if [ -x "$L" ]; then (cd "$T" && "$L" run.luau); rc=$?
else printf '%s\n' 'Error requiring module "./absent": could not resolve child component "absent"' 'stacktrace:' '[C] function require' './run.luau:1'; rc=1; fi
rm -rf "$T"; exit $rc
