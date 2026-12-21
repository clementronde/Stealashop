#!/usr/bin/env bash
# captureretard (N10, Cantin 21/12 : « regarde si ça vaut le coup de faire passer par le serveur la poursuite ») : la
# capture du vigile vue par le joueur, vrai GuardService + image du client, aux vitesses réelles des 6 zones, réseau
# simulé de 0 à 267 ms d'aller-retour. Compare la capture du jeu (retour en arrière borné : Guard/ClientView, Guard/Close)
# à un serveur sans retour en arrière, sur les mêmes courses (tests.retard.luau). Harnais : close-banc des notes.
#   bash run.sh [racine du dépôt] [scénarios…]   scénario : retard_<aller simple, images>_<erreur de tampon, images>
#   VERBOSE=1 : sortie entière ; RETARD_SRC_PATCH=<script perl> : mutant sur la copie de src
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; ROOT="${ROOT%/src}"; shift || true
B="${NOTES_BANCS:-}"
if [ -z "$B" ]; then for d in "$(cygpath -u "$LOCALAPPDATA")"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d/close-banc" ] && B="$d"; done; fi
[ -d "$B/close-banc" ] || { echo "banc captureretard : INCOMPLET, notes des bancs introuvables (0 vérification(s), 1 échec(s))"; exit 1; }
SCENARIOS="${*:-retard_0_0 retard_2_0 retard_4_0 retard_8_0}"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
cp -r "$ROOT/src" "$T/src"
perl -pi -e 's/^(\s*)BaseSeconds = 0\.34,/${1}BaseSeconds = 0.25,/' "$T/src/shared/Config/Chase.luau" # tampons du faux réseau : 0,25 s
if [ -n "${RETARD_SRC_PATCH:-}" ]; then (cd "$T/src" && perl -pi -e "$RETARD_SRC_PATCH" server/Services/Guard/ClientView.luau server/Services/Guard/Close.luau shared/Config/Chase.luau); fi
mkdir -p "$T/n"
# (ChaseV3 est allumé dans le fichier : pas de pre443.luau.) Le harnais lit preclose.luau à côté d'assemble.sh : une copie d'assemble.sh avec la préparation d'ici.
sed -e "s#^ME=.*#ME=\"$B/close-banc\"#" -e "s#\"\$ME/preclose.luau\"#\"$H/pre.luau\"#" -e 's# "$A443/pre443.luau"##' "$B/close-banc/assemble.sh" > "$T/n/assemble.sh"
{
	cat "$B/a443-banc/tests.tete.luau"
	awk '/^\tif S == "loi" then$/ { exit } { print }' "$B/a443-banc/tests.scenarios.luau"
	cat "$B/intercept-banc/tests.intercept.luau"
	# La capture arrive chez le joueur un aller simple plus tard ; ici PING vaut l'aller-retour (doc de GetNetworkPing).
	sed 's/>= (PING\[P\] or 0) - 1e-9/>= (PING[P] or 0) \/ 2 - 1e-9/' "$B/close-banc/tests.close.luau"
	cat "$H/tests.retard.luau" "$B/intercept-banc/tests.fin.luau"
} > "$T/tests.luau"
checks=0; fails=0
one() {
	bash "$T/n/assemble.sh" "$T/src" "$T/tests.luau" "$1" > "$T/run.$1.luau"
	timeout 550 bash "$B/a172-banc/corrige.sh" a168 bash -c '"$HOME/.rokit/bin/luau.exe" "$1"' _ "$(cygpath -w "$T/run.$1.luau")" > "$T/out.$1" 2>&1
}
for s in $SCENARIOS; do one "$s" & done
wait
for s in $SCENARIOS; do
	if [ "${VERBOSE:-}" = 1 ]; then cat "$T/out.$s"; else grep -aE "^BILAN|^ *(ÉCHEC|KO|RATÉ|échec)|^  (mesure zone)" "$T/out.$s"; fi
	line="$(grep -aE '[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$' "$T/out.$s" | tail -1)"
	if [ -z "$line" ] || ! grep -q '^BILAN' "$T/out.$s"; then tail -15 "$T/out.$s"; echo "scénario $s : INCOMPLET"; fails=$((fails + 1)); continue; fi
	c="$(sed -E 's/.* ([0-9]+) vérification.*/\1/' <<< " $line")"; f="$(sed -E 's/.*, ([0-9]+) échec.*/\1/' <<< "$line")"
	checks=$((checks + c)); fails=$((fails + f)); echo "  $s : $c contrôles, $f raté(s)"
done
echo "banc captureretard : $checks vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]
