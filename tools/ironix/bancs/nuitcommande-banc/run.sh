#!/usr/bin/env bash
# Banc nuitcommande (L-1043, 24/12) : « /alarm » et « /dawn », vrai NightQuestTriggerService, voisins remplacés. Qui a le droit, où, et ce
# que chaque commande demande à NightQuestService.Test ; puis un mutant par règle.
#   bash run.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
F="$ROOT/src/server/Services/NightQuestTriggerService.luau"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
jouer() { # <source> <sortie>
	{ echo '--!nocheck'; echo 'local function MODULE(game, script, require, Instance, warn)'; tr -d '\r' < "$1" | sed 's/^--!strict$//'; echo 'end'; tr -d '\r' < "$H/tests.luau"; } > "$2"
	"$LUAU" "$(cygpath -w "$2")" 2>&1
}
[ -f "$F" ] || { echo "banc nuitcommande : service introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
out="$(jouer "$F" "$T/a.luau")"; echo "$out" | grep -E 'ÉCHEC|:[0-9]+:'
line="$(echo "$out" | grep -oE '^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$' | tail -1)"
[ -n "$line" ] || { echo "banc nuitcommande : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; }
n="${line%% *}"; f="$(echo "$line" | sed -E 's/.*, ([0-9]+) .*/\1/')"
mutant() { # <nom> <perl>
	perl -0pe "$2" "$F" > "$T/m.luau"; n=$((n + 1))
	if cmp -s "$F" "$T/m.luau"; then echo "ÉCHEC mutant $1 : rien changé"; f=$((f + 1)); return; fi
	if jouer "$T/m.luau" "$T/b.luau" | grep -q '^ÉCHEC'; then echo "  mutant $1 : rouge"; else echo "ÉCHEC mutant $1 : resté vert"; f=$((f + 1)); fi
}
mutant sans-admin 's/ or not AdminService\.IsAdmin\(player\)//'
mutant sans-liste 's/RunService:IsStudio\(\) or table\.find\(Admin\.UserIds, player\.UserId\) ~= nil/true/'
mutant partout 's/BaseShieldService\.TestAllowed\(\) == true and //'
mutant interrupteur-ignore 's/ and LiveFeatures\.On\("NightQuests"\) == true//'
mutant inverse 's/\["\/alarm"\] = "break", \["\/dawn"\] = "dawn"/["\/alarm"] = "dawn", ["\/dawn"] = "break"/'
mutant muet 's/Net\.Server\.Notify:Fire\(player, message, if done then "Info" else "Warning"\)//'
echo "banc nuitcommande : $n vérification(s), $f échec(s)"
exit $((f > 0))
