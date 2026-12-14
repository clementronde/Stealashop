#!/usr/bin/env bash
# Banc sansv1cand (Cantin 14/12 : « supprime le V1 candidate parce qu'il ne sert plus à rien. Le dev normal […] tu le
# laisses comme ça ») : profil « V1 candidate » retiré (Config/LaunchMode, Config/LaunchProfile, Shared/LaunchProfile,
# LaunchProfileService, LaunchProfileController ; Features.V1CandidatePurchases renommé DevPublishedPurchases). Dans le
# jeu DEV habituel, TEST, LAB, PROD et Studio, chaque interrupteur lu par Shared/LiveFeatures (On, Source, clés de
# ConfigService au démarrage et à chaud, Hot, commande d'admin), Config/ProductIds (PurchasesDisabled compris),
# Config/Monetization, Config/Economy, Shared/EconomyProfile, Config/Disguise, Config/Potions et Config/SkillTree
# donnent la même valeur qu'avant. Faux Roblox : harness.luau (repris du banc v1cand) ; mesures et comparaison :
# tests.luau ; référence relevée sur la base 5f4de7f7 : reference.tsv (littéraux, jamais recalculés ici).
# Le banc tourne sur le fichier Config/Features tel quel (pas de coupe.sh) : la référence est celle du fichier de la
# base. Un interrupteur dont la valeur change exprès plus tard fait rougir sa ligne : relever à nouveau (RELEVE=1 sur
# un arbre dont on a vérifié le comportement) ou retirer le banc une fois la suppression du profil fusionnée et jouée.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok ; RELEVE=1 : imprime la mesure au format de reference.tsv
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
NAME="banc sansv1cand"
LUAU="$HOME/.rokit/bin/luau.exe"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
OUT="$T/sansv1cand.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	if [ "${RELEVE:-}" = "1" ]; then echo "RELEVE = true"; else echo "RELEVE = false"; fi
	echo "SOURCES = {}"
	(cd "$SRC" && find shared -name '*.luau' | sort) | while IFS= read -r f; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		tr -d '\r' < "$SRC/$f"
		printf '\n]==========]\n'
	done
	printf 'REFERENCE = [==========[\n'
	if [ -f "$H/reference.tsv" ]; then tr -d '\r' < "$H/reference.tsv"; fi
	printf '\n]==========]\n'
	tr -d '\r' < "$H/harness.luau"
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
W="$OUT"
if command -v cygpath >/dev/null 2>&1; then W="$(cygpath -w "$OUT")"; fi
out=$("$LUAU" "$W" 2>&1)
if [ "${RELEVE:-}" = "1" ]; then
	if ! printf "%s\n" "$out" | grep -qE $'^R\t'; then printf "%s\n" "$out" | tail -25; exit 1; fi
	printf '%s\n' "$out" | grep -E $'^R\t' | sed -E $'s/^R\t//'
	exit 0
fi
line=$(printf '%s\n' "$out" | grep -E "^$NAME : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "$NAME : arrêté avant la fin : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|hors référence|comparées" | head -60 || true; fi
echo "$line"
fails=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((fails > 0))
