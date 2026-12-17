#!/usr/bin/env bash
# Banc l953casse (L-953, demande de Clément du 17/12, chantier F27 ; décisions de Cantin du 17/12 soir ;
# Features.StoreSmash / StoreSmashDev) : casse des magasins PNJ par l'objet ouvert puis porté.
#   comparaison  compare.pl : les six modules de rendu de Clément (Navire, Fragments, Nuage, Ouvriers, Son, Cadence) sont
#                dans src octet pour octet (fins de ligne à part) ; Volume et Contacts redonnent ses fichiers une fois leurs
#                blocs « ADAPT L-953 » défaits, chaque bloc déclaré dans blocs-adapt.txt ; auto-contrôle par valeurs changées ;
#   accroche     StoreHeistService : les deux appels de l'accroche Smash sont derrière « Smash ~= nil », le début jamais
#                sur un rayon d'événement ni un contenu imposé ; rien d'autre du lot dans ce fichier ;
#   on           tests.luau sur le faux Roblox d'a53, copie de src avec StoreSmash = true : courbe de Volume (poids non
#                tabulés, mutations), Contacts, session par ouverture, impacts ordonnés à tous et à un arrivant, sortie une
#                fois et seulement avec des dégâts, restauration après 5 s, mort / départ / nouvelle ouverture, téléportation,
#                hors magasin ; le vrai contrôleur client et les vrais modules de Clément jouent chaque session ;
#   film         (L-953 suite, Cantin 17/12 tard) copie de src avec StoreSmash = true et UnboxV29 = true : la casse suit la
#                chronologie du film V29 (vrai ShelfOpen/V29/Rendu de Clément lu par Shared/StoreSmash/Film), sur le serveur
#                et le client ; objet hors du film : courbe F27 ; la passe « on » (UnboxV29 coupé) reste la courbe F27 ;
#   off          src tel quel (StoreSmash et StoreSmashDev à false) : aucune accroche, aucune session, aucun remote, aucune boucle.
# Rouge sur la base a8ca7a39 (modules absents).
# Entrée du lanceur :  "l953casse:$REPO/tools/ironix/bancs/l953casse-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
total=0
failed=0
add() {
	local l
	l=$(printf '%s\n' "$1" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$l" ]; then
		failed=$((failed + 1))
		return
	fi
	total=$((total + $(printf '%s' "$l" | sed -E 's/^([0-9]+) vérif.*/\1/')))
	failed=$((failed + $(printf '%s' "$l" | sed -E 's/.*, ([0-9]+) échec.*/\1/')))
}
TMP="${KEEP_TMP:-$(mktemp -d)}"; mkdir -p "$TMP"; [ -z "${KEEP_TMP:-}" ] && trap 'rm -rf "$TMP"' EXIT

# 1. Comparaison avec les fichiers de Clément.
out=$(perl "$H/compare.pl" "$ROOT" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|retrouvées" || true; fi
line=$(printf '%s\n' "$out" | grep -E "vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
echo "  ${line:-banc l953casse comparaison : arrêté avant la fin : 0 vérification(s), 1 échec(s)}"
add "${line:-x}"

# 2. Accroche dans StoreHeistService : derrière l'interrupteur, au strict nécessaire.
out=$(perl "$H/accroche.pl" "$ROOT/src/server/Services/StoreHeistService.luau" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC" || true; fi
line=$(printf '%s\n' "$out" | grep -E "vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
echo "  ${line:-banc l953casse accroche : arrêté avant la fin : 0 vérification(s), 1 échec(s)}"
add "${line:-x}"

# 3. Fonctionnement : on (copie de src, StoreSmash = true), film (en plus UnboxV29 = true), off (src tel quel).
for pass in on film off; do
	COPY="$TMP/src-$pass"
	rm -rf "$COPY"; cp -r "$ROOT/src" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	# Cantin 17/12 tard : UnboxV29Dev est à true dans le fichier (film visible au DEV) ; les passes « on » et « off » gardent le
	# film coupé dans leur copie (courbe F27, comme avant), la passe « film » l'allume. Copie : run.sh.avant-allume.
	if [ "$pass" != "film" ]; then perl -pi -e 's/^(\t)UnboxV29Dev = true,.*$/${1}UnboxV29Dev = false,/' "$F"; fi
	V29OFF=false; [ "$(grep -cE "^	UnboxV29(Dev)? = false," "$F")" = "2" ] && V29OFF=true
	if [ "$pass" = "film" ]; then
		perl -pi -e 's/^(\t)UnboxV29 = false,/${1}UnboxV29 = true,/' "$F"
		if ! grep -q "^	UnboxV29 = true," "$F"; then echo "  film : Features.UnboxV29 introuvable : 0 vérification(s), 1 échec(s)"; failed=$((failed + 1)); continue; fi
	fi
	if [ "$pass" = "on" ] || [ "$pass" = "film" ]; then
		perl -pi -e 's/^(\t)StoreSmash = false,/${1}StoreSmash = true,/' "$F"
		if ! grep -q "^	StoreSmash = true," "$F"; then echo "  on : Features.StoreSmash introuvable : 0 vérification(s), 1 échec(s)"; failed=$((failed + 1)); continue; fi
	else
		# Cantin 17/12 tard : StoreSmashDev est à true dans le fichier ; la passe « off » le coupe dans sa copie (copie : run.sh.avant-cassedev).
		perl -pi -e 's/^(\t)StoreSmashDev = true,.*$/${1}StoreSmashDev = false,/' "$F"
		if [ "$(grep -cE "^	StoreSmash(Dev)? = false," "$F")" != "2" ]; then echo "  off : StoreSmash et StoreSmashDev ne sont pas tous deux à false dans src : 0 vérification(s), 1 échec(s)"; failed=$((failed + 1)); continue; fi
	fi
	OUT="$TMP/l953casse-$pass.luau"
	{
		printf -- '--!nocheck\nSMASH_PASS = "%s"\nFEATURES_FILE_V29_OFF = %s\n' "$pass" "$V29OFF"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		tr -d '\r' < "$B53/stubs.luau"
		(cd "$COPY" && find shared client/Controllers/StoreSmash client/Controllers/ShelfOpen/V29 client/Controllers/StoreSmashController.luau server/Services/StoreSmashService.luau -name '*.luau' | sort) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"
			tr -d '\r' < "$COPY/$f"
			printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error|attempt" | head -30 || true; fi
	line=$(printf '%s\n' "$out" | grep -E "^banc l953casse $pass : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -15
		line="banc l953casse $pass : arrêté avant la fin : 0 vérification(s), 1 échec(s)"
	fi
	echo "  $line"
	add "$line"
done
echo "banc l953casse : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
