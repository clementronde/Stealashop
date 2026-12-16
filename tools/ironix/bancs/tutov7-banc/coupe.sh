#!/usr/bin/env bash
# Banc tutov7, passe coupée (L-934) : les bancs d'avant du tuto (tutov5, tutov4, du dépôt) tournent sur une copie de src où
# Features.TutorialV7 et TutorialV7Dev sont remis à false : preuve que, coupé, le tuto v5 d'aujourd'hui ne change pas (modèle :
# vitreferme-banc/coupe.sh). Allumé : tutov7-banc/run.sh.
#   bash coupe.sh [racine du dépôt]
set -u
REPO="${1:-/c/StealAShop}"; REPO="${REPO%/src}"
NAME="banc tutov7 (coupé)"
F="$REPO/src/shared/Config/Features.luau"
grep -q "TutorialV7 = " "$F" 2>/dev/null || { echo "$NAME : arbre sans TutorialV7 : 0 vérification(s), 1 échec(s)"; exit 1; }
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo"
cp -r "$REPO/src" "$T/repo/src"
if [ -f "$REPO/.git" ]; then cp "$REPO/.git" "$T/repo/.git"; elif [ -d "$REPO/.git" ]; then echo "gitdir: $(cd "$REPO/.git" && pwd)" > "$T/repo/.git"; fi
for p in tools/ironix/commun tools/ironix/sortie-v1-candidate.changements.tsv tools/ironix/bancs/tutov5-banc tools/ironix/bancs/tutov4-banc; do
	if [ -e "$REPO/$p" ]; then mkdir -p "$T/repo/$(dirname "$p")" && cp -r "$REPO/$p" "$T/repo/$p"; fi
done
perl -0pi -e 's/^(\s)TutorialV7 = true,/$1TutorialV7 = false,/m; s/^(\s)TutorialV7Dev = true,/$1TutorialV7Dev = false,/m' "$T/repo/src/shared/Config/Features.luau"
grep -qE "^\sTutorialV7(Dev)? = true," "$T/repo/src/shared/Config/Features.luau" \
	&& { echo "$NAME : TutorialV7 pas coupé : 0 vérification(s), 1 échec(s)"; exit 1; }
total_c=0
total_f=0
for b in tutov5 tutov4; do
	out=$(bash "$T/repo/tools/ironix/bancs/$b-banc/run.sh" "$T/repo" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^banc $b : [0-9]+ vérification" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -15
		echo "$NAME : $b arrêté avant la fin"
		total_f=$((total_f + 1))
		continue
	fi
	printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | sed "s/^/[$b coupé] /" || true
	echo "[$b coupé] $line"
	c=$(printf '%s' "$line" | sed -E 's/.* ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total_c=$((total_c + c))
	total_f=$((total_f + f))
done
echo "$NAME : $total_c vérification(s), $total_f échec(s)"
exit $((total_f > 0))
