#!/usr/bin/env bash
# Passe coupée du banc adminannonce (Cantin 17/12 tard) : les bancs d'avant fileannonces (file du haut, annonces admin) et
# adminf2r (panneau admin F2R, section ANNOUNCE) tournent sur une copie de src où AdminAnnounceNoCooldown(Dev) et
# AdminAnnounceClear(Dev) sont remis à false : preuve que, coupé, rien ne change (pas de bouton, file d'avant).
# Le banc adminannounce ne lit pas ces interrupteurs (faux Features sans eux : il est déjà la passe coupée du serveur).
#   bash coupe.sh [racine du dépôt]
set -u
REPO="${1:-/c/StealAShop}"; REPO="${REPO%/src}"
NAME="banc adminannonce coupé"
F="$REPO/src/shared/Config/Features.luau"
if ! grep -q "AdminAnnounceClear = " "$F" 2>/dev/null; then
	echo "$NAME : SAUTÉ, pas d'interrupteur AdminAnnounceClear : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo"
cp -r "$REPO/src" "$T/repo/src"
mkdir -p "$T/repo/tools/clement" && cp "$REPO/tools/clement/f2r_ui_admin_pret.luau" "$T/repo/tools/clement/" # lu par adminf2r
perl -0pi -e 's/^(\s)AdminAnnounceNoCooldown(Dev)? = true,/$1AdminAnnounceNoCooldown$2 = false,/mg; s/^(\s)AdminAnnounceClear(Dev)? = true,/$1AdminAnnounceClear$2 = false,/mg' "$T/repo/src/shared/Config/Features.luau"
if grep -qE "^\sAdminAnnounce(NoCooldown|Clear)(Dev)? = true," "$T/repo/src/shared/Config/Features.luau"; then
	echo "$NAME : interrupteurs pas coupés : 0 vérification(s), 1 échec(s)"
	exit 1
fi
total=0
failed=0
for banc in fileannonces adminf2r; do
	out=$(bash "$REPO/tools/ironix/bancs/$banc-banc/run.sh" "$T/repo" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^banc $banc : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -15
		echo "$NAME : banc $banc arrêté avant la fin : 0 vérification(s), 1 échec(s)"
		exit 1
	fi
	echo "  (coupé) $line"
	printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true
	c=$(printf '%s\n' "$line" | sed -E 's/^.* : ([0-9]+) vérification.*$/\1/')
	f=$(printf '%s\n' "$line" | sed -E 's/^.*, ([0-9]+) échec.*$/\1/')
	total=$((total + c))
	failed=$((failed + f))
done
echo "$NAME : $total vérification(s), $failed échec(s)"
[ "$failed" -eq 0 ]
