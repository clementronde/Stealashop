#!/usr/bin/env bash
# Banc rtbf, passe coupée (audit du 15/12, Features.RtbfKeysFix) : les bancs d'avant de la boîte aux lettres et du journal admin
# (feedback, adminjournal, adminv6) tournent sur une copie de src où RtbfKeysFix et RtbfKeysFixDev sont remis à false : preuve
# que, coupé, rien ne change. Allumé : run.sh. Arbre sans l'interrupteur : les bancs tels quels.
#   bash coupe.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
REPO="${1:-/c/StealAShop}"; REPO="${REPO%/src}"
NAME="banc rtbf coupé"
F="$REPO/src/shared/Config/Features.luau"
ROOT="$REPO"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
if grep -q "RtbfKeysFix = " "$F" 2>/dev/null; then
	mkdir -p "$T/repo"
	cp -r "$REPO/src" "$T/repo/src"
	if [ -f "$REPO/.git" ]; then cp "$REPO/.git" "$T/repo/.git"; elif [ -d "$REPO/.git" ]; then echo "gitdir: $(cd "$REPO/.git" && pwd)" > "$T/repo/.git"; fi
	for p in tools/ironix/commun tools/ironix/sortie-v1-candidate.changements.tsv; do
		if [ -e "$REPO/$p" ]; then mkdir -p "$T/repo/$(dirname "$p")" && cp -r "$REPO/$p" "$T/repo/$p"; fi
	done
	perl -0pi -e 's/^(\s)RtbfKeysFix = true,/$1RtbfKeysFix = false,/m; s/^(\s)RtbfKeysFixDev = true,/$1RtbfKeysFixDev = false,/m' "$T/repo/src/shared/Config/Features.luau"
	grep -qE "^\sRtbfKeysFix(Dev)? = true," "$T/repo/src/shared/Config/Features.luau" \
		&& { echo "$NAME : RtbfKeysFix pas coupé : 0 vérification(s), 1 échec(s)"; exit 1; }
	ROOT="$T/repo"
fi
total=0
fails=0
for b in feedback adminjournal adminv6; do
	out=$(bash "$H/../$b-banc/run.sh" "$ROOT" 2>&1)
	code=$?
	line=$(printf '%s\n' "$out" | grep -E "^banc $b : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true
	echo "${line:-banc $b : pas de résumé (code $code)}"
	if [ -z "$line" ]; then fails=$((fails + 1)); continue; fi
	t=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total=$((total + t)); fails=$((fails + f))
	[ "$code" -eq 0 ] || [ "$f" -gt 0 ] || fails=$((fails + 1))
done
echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]
