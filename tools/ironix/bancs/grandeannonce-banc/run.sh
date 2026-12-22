#!/usr/bin/env bash
# Banc grandeannonce (L-1008 point 4 (b), Cantin 22/12) : grande annonce, « <joueur> GOT » et fond RarityBack à la couleur
# de la rareté (Features.BigAnnounceRarity / BigAnnounceRarityDev). Passes on (DEV), prod (IsDev faux, Features du dépôt),
# coupe (les deux à false) ; l'ancienne carte (sans RarityBack) est dans chaque passe. Puis un mutant par règle, sur une
# copie d'AnnounceController : la passe « on » doit échouer.
# Usage : bash run.sh <racine du dépôt>      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
NAME="banc grandeannonce"
LUAU="$HOME/.rokit/bin/luau.exe"
CTRL="client/Controllers/AnnounceController.luau"
if ! grep -q "BigAnnounceRarity" "$SRC/$CTRL"; then
	echo "$NAME : SAUTÉ, pas de BigAnnounceRarity dans AnnounceController : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
FILES="$CTRL shared/Config/Features.luau shared/Config/DeepFreeze.luau shared/Config/Announce.luau shared/Config/Rarities.luau shared/Config/SecuredCard.luau shared/Contract/Find.luau"

# run_pass <MODE> <fichier AnnounceController> : sortie du banc.
run_pass() {
	local mode="$1" ctrl="$2" out="$T/pass.luau" f
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "MODE = \"$mode\""
		echo "SOURCES = {}"
		for f in $FILES; do
			printf 'SOURCES["src/%s"] = [==========[\n' "$f"
			if [ "$f" = "$CTRL" ]; then
				tr -d '\r' < "$ctrl"
			elif [ "$f" = "shared/Config/Features.luau" ] && [ "$mode" = "coupe" ]; then
				tr -d '\r' < "$SRC/$f" | sed -E 's/^(\s)BigAnnounceRarity(Dev)? = true,/\1BigAnnounceRarity\2 = false,/'
			else
				tr -d '\r' < "$SRC/$f"
			fi
			printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/tests.luau"
	} > "$out"
	if command -v cygpath >/dev/null 2>&1; then out="$(cygpath -w "$out")"; fi
	"$LUAU" "$out" 2>&1
}

total=0
failed=0
for MODE in on prod coupe; do
	out="$(run_pass "$MODE" "$SRC/$CTRL")"
	line=$(printf '%s\n' "$out" | grep -E "^$NAME $MODE : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "$NAME : passe $MODE arrêtée avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
		exit 1
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	c=$(printf '%s\n' "$line" | sed -E 's/^.* : ([0-9]+) vérification.*$/\1/')
	f=$(printf '%s\n' "$line" | sed -E 's/^.*, ([0-9]+) échec.*$/\1/')
	total=$((total + c))
	failed=$((failed + f))
done

# mutant <règle> <expression sed> : doit changer la copie, tourner jusqu'au bout ou planter, et faire échouer la passe on.
mutant() {
	local label="$1" expr="$2" out
	total=$((total + 1))
	tr -d '\r' < "$SRC/$CTRL" > "$T/base.luau"
	sed -E "$expr" "$T/base.luau" > "$T/mutant.luau"
	if cmp -s "$T/base.luau" "$T/mutant.luau"; then
		echo "ÉCHEC mutant sans effet : $label"
		failed=$((failed + 1))
		return
	fi
	out="$(run_pass on "$T/mutant.luau")"
	if printf '%s\n' "$out" | grep -qE "^$NAME on : [0-9]+ vérification\(s\), [1-9][0-9]* échec"; then
		[ "${VERBOSE:-}" = "1" ] && echo "ok    mutant vu : $label : $(printf '%s\n' "$out" | tail -1)"
	else
		echo "ÉCHEC mutant non vu : $label : $(printf '%s\n' "$out" | tail -3)"
		failed=$((failed + 1))
	fi
}
mutant "pas de GOT" 's/`\{name\} GOT`/who/'
mutant "article an non reconnu" 's/ got an\?\$/ got a$/'
mutant "ancienne carte : GOT quand même" 's/local styled = .*/local styled = bigRarityOn()/;s/styled and rarity then/back and rarity then/'
mutant "fond jamais teinté" 's/back.ImageColor3 = rarity.Color$/local _ = rarity.Color/'
mutant "doré jamais rendu" 's/^(\t+)back.ImageColor3 = original$/\1local _ = original/'
mutant "objet sans rareté : fond blanc" 's/return card, if styled and rarity then tintBack\(back :: ImageLabel, rarity\) else nil/return card, if styled then tintBack(back :: ImageLabel, rarity or { Color = Color3.new(1, 1, 1) }) else nil/'
mutant "Secret fixe" 's/if colors and #colors > 0 then/if false then/'
mutant "Secret : connexion laissée" 's/connection:Disconnect\(\)/local _ = connection/'

# L'interrupteur « coupé » est bien lu : la passe coupe d'une copie qui ignore Features doit échouer.
total=$((total + 1))
tr -d '\r' < "$SRC/$CTRL" | sed -E 's/ and bigRarityOn\(\)$//' > "$T/mutant.luau"
if run_pass coupe "$T/mutant.luau" | grep -qE "^$NAME coupe : [0-9]+ vérification\(s\), [1-9][0-9]* échec"; then
	[ "${VERBOSE:-}" = "1" ] && echo "ok    mutant vu : coupe ignorée"
else
	echo "ÉCHEC mutant non vu : coupe ignorée"
	failed=$((failed + 1))
fi

total=$((total + 2))
for flag in BigAnnounceRarity BigAnnounceRarityDev; do
	if ! grep -qE "^\s$flag = true," "$SRC/shared/Config/Features.luau"; then
		echo "ÉCHEC lu : Features.$flag = true"
		failed=$((failed + 1))
	fi
done
echo "$NAME : $total vérification(s), $failed échec(s)"
[ $failed -eq 0 ]
