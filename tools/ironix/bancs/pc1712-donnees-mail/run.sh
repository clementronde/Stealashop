#!/usr/bin/env bash
# Banc pc1712-donnees-mail (T-878, Cantin 17/12 tard : parcours vérifié par Claude ; Features.RtbfKeysFix) : ce que le banc
# rtbf ne montrait pas, côté écran de l'admin. Le VRAI AdminController et ses modules Admin/* (PanelV6 : MAIL) sur le faux
# PlayerGui du banc adminf2r (faux.luau, écran F2R de tools/clement/f2r_ui_admin_pret.luau), lus sur place, jamais modifiés :
# son scénario F est rejoué tel quel, puis inject.luau (après « F : jour demandé ») vérifie l'expéditeur « Anonymous » d'un
# message sans uid, le pseudo d'un message d'avant, et qu'un appui sur un jour d'avant demande ce jour et remplace la liste.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
A="$ROOT/tools/ironix/bancs/adminf2r-banc"
NAME="banc pc1712-donnees-mail"
LUAU="$HOME/.rokit/bin/luau.exe"
SCRIPT="$ROOT/tools/clement/f2r_ui_admin_pret.luau"
for f in "$A/faux.luau" "$A/tests.f2r.luau" "$SCRIPT"; do
	[ -f "$f" ] || { echo "$NAME : $f absent : 0 vérification(s), 1 échec(s)"; exit 1; }
done
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
w() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
# Tests : ceux du banc adminf2r (scénario F), le bloc inject.luau juste après « F : jour demandé ».
MARK='check("F : jour demandé"'
tr -d '\r' < "$A/tests.f2r.luau" | awk -v inj="$H/inject.luau" -v mark="$MARK" '
	{ print }
	index($0, mark) == 1 { while ((getline l < inj) > 0) { sub(/\r$/, "", l); print l }; n++ }
	END { if (n != 1) { print "error(\"pc1712 : repère « F : jour demandé » trouvé " n " fois\")" } }' > "$T/tests.luau"
FILES="shared/Config/Admin.luau shared/Config/AdminAbuse.luau shared/Config/AdminAnnounce.luau shared/Config/AdminTarget.luau
shared/Config/LiveEvents.luau shared/Config/Titles.luau shared/Config/Features.luau shared/Config/DeepFreeze.luau
shared/Contract/Find.luau shared/Format.luau client/Controllers/AdminController.luau client/Controllers/Admin/PanelV5.luau
client/Controllers/Admin/PanelV6.luau client/Controllers/Admin/PanelV6b.luau client/Controllers/Admin/PanelV7.luau
client/Controllers/Admin/TargetBoosts.luau client/Controllers/Admin/PanelF2R.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in $FILES; do
		if [ -f "$ROOT/src/$f" ]; then
			printf 'SOURCES["src/%s"] = [==========[\n' "$f"
			tr -d '\r' < "$ROOT/src/$f"
			printf '\n]==========]\n'
		fi
	done
	awk '/^local SPEC = \{/{f=1} f{print} f&&/^\}$/{exit}' "$SCRIPT" | tr -d '\r' | sed '1s/^local SPEC = {/function SPEC_FN() return {/; $s/^}$/} end/'
	tr -d '\r' < "$A/faux.luau"
	cat "$T/tests.luau"
} > "$T/run.luau"
out=$("$LUAU" "$(w "$T/run.luau")" 2>&1)
line=$(printf '%s\n' "$out" | grep -E "^banc adminf2r F : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "$NAME : arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
echo "$NAME : $c vérification(s), $f échec(s) (dont 9 de T-878 ; lignes T878 rouges : $(printf '%s\n' "$out" | grep -cE '^ÉCHEC.*T878'))"
[ "$c" -gt 0 ] || exit 1
exit $((f > 0))
