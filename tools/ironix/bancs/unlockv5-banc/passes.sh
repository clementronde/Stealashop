# Moteur du banc (copie identique dans boxcard-banc et unlockv5-banc) (à lire par « . ») : passes on, prod, coupe, puis les mutants, sur le faux Roblox de
# panneaux1612-banc/tests.luau (tout ce qui précède sa section « 1. Serveur »). Fournis par le banc : H, ROOT, SRC, CTRL
# (contrôleur testé), SWITCH (interrupteur), NAME, EXTRA (autres sources), MUTANTS (fonction qui appelle mutant).
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
HEAD="$H/../panneaux1612-banc/tests.luau"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
if ! grep -q "$SWITCH" "$SRC/$CTRL"; then
	echo "$NAME : SAUTÉ, pas de $SWITCH dans $CTRL : 0 vérification(s), 0 échec(s)"; exit 0
fi
if ! tr -d '\r' < "$HEAD" | grep -q '^-- 1\. Serveur'; then
	echo "$NAME : faux Roblox introuvable dans $HEAD : 0 vérification(s), 1 échec(s)"; exit 1
fi
(cd "$SRC" && find $EXTRA -name '*.luau' | sort) | while read -r f; do
	[ "$f" = "shared/Config/Features.luau" ] && continue
	printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
done > "$T/sources"
# run_pass <passe> <contrôleur>
run_pass() {
	local mode="$1" out="$T/pass.luau"
	{
		printf -- '--!nocheck\nPASS = "%s"\nVERBOSE = %s\nSOURCES = {}\n' "$mode" "$([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"
		cat "$T/sources"
		printf 'SOURCES["shared/Config/Features.luau"] = [==========[\n'
		if [ "$mode" = coupe ]; then
			tr -d '\r' < "$SRC/shared/Config/Features.luau" | sed -E "s/^(\t)$SWITCH(Dev)? = true,/\1$SWITCH\2 = false,/"
		else
			tr -d '\r' < "$SRC/shared/Config/Features.luau"
		fi
		printf '\n]==========]\nSOURCES["%s"] = [==========[\n' "$CTRL"; tr -d '\r' < "$2"; printf '\n]==========]\n'
		tr -d '\r' < "$HEAD" | sed '/^-- 1\. Serveur/,$d'
		tr -d '\r' < "$H/tests.luau"
	} > "$out"
	command -v cygpath >/dev/null 2>&1 && out="$(cygpath -w "$out")"
	"$LUAU" "$out" 2>&1
}
total=0; failed=0
for MODE in on prod coupe; do
	out="$(run_pass "$MODE" "$SRC/$CTRL")"
	line=$(printf '%s\n' "$out" | grep -E "^$NAME $MODE : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "$NAME : passe $MODE arrêtée avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"; exit 1
	fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	total=$((total + $(printf '%s' "$line" | sed -E 's/^.* : ([0-9]+) vérif.*/\1/')))
	failed=$((failed + $(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')))
done
# mutant <règle> <expression sed -E> : doit changer la copie et faire échouer la passe on.
mutant() {
	total=$((total + 1))
	tr -d '\r' < "$SRC/$CTRL" > "$T/base.luau"
	sed -E "$2" "$T/base.luau" > "$T/mutant.luau"
	if cmp -s "$T/base.luau" "$T/mutant.luau"; then echo "ÉCHEC mutant sans effet : $1"; failed=$((failed + 1)); return; fi
	local out; out="$(run_pass on "$T/mutant.luau")"
	if printf '%s\n' "$out" | grep -qE "^$NAME on : [0-9]+ vérification\(s\), [1-9][0-9]* échec"; then
		[ "${VERBOSE:-}" = 1 ] && echo "ok : mutant vu : $1"
	else
		echo "ÉCHEC mutant non vu : $1 : $(printf '%s\n' "$out" | tail -2)"; failed=$((failed + 1))
	fi
}
MUTANTS
for flag in "$SWITCH" "${SWITCH}Dev"; do
	total=$((total + 1))
	if ! tr -d '\r' < "$SRC/shared/Config/Features.luau" | grep -qE "^	$flag = true,"; then echo "ÉCHEC lu : Features.$flag = true"; failed=$((failed + 1)); fi
done
echo "$NAME : $total vérification(s), $failed échec(s)"
[ $failed -eq 0 ]
