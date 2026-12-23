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
#   off          src tel quel (StoreSmash et StoreSmashDev à false) : aucune accroche, aucune session, aucun remote, aucune boucle ;
#   z4off        (raccord Z4 de Clément, L-953) StoreSmashZ4 et StoreSmashZ4Dev à false, données présentes : la casse R2 ;
#                passe « on » : contacts des vrais maillages de la Zone_4 (PanneauxZ4), maillage sans données : repli R2.
# Modules de rendu : F27, F27-R2 et F27-Z4 de Clément (compare.pl). Les vraies données SurfacesZ4 (générées, hors dépôt)
# sont retirées de chaque copie : le banc pose les siennes.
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
for pass in ${PASSES:-on film off z4off}; do
	COPY="$TMP/src-$pass"
	rm -rf "$COPY"; cp -r "$ROOT/src" "$COPY"
	# Données SurfacesZ4 réelles (générées, hors dépôt) : jamais dans les passes ; tests.luau pose ses propres données.
	rm -f "$COPY/shared/StoreSmash/SurfacesZ4.luau"
	F="$COPY/shared/Config/Features.luau"
	# Cantin 17/12 tard : UnboxV29Dev est à true dans le fichier (film visible au DEV) ; les passes « on » et « off » gardent le
	# film coupé dans leur copie (courbe F27, comme avant), la passe « film » l'allume. Copie : run.sh.avant-allume.
	if [ "$pass" != "film" ]; then perl -pi -e 's/^(\t)UnboxV29Dev = true,.*$/${1}UnboxV29Dev = false,/' "$F"; fi
	# 17/12 tard (f0cd3ef2, PROD alignée sur le DEV) : UnboxV29 est aussi à true dans le fichier ; même règle.
	if [ "$pass" != "film" ]; then perl -pi -e 's/^(\t)UnboxV29 = true,.*$/${1}UnboxV29 = false,/' "$F"; fi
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
		# 17/12 tard (f0cd3ef2, PROD alignée sur le DEV) : StoreSmash est aussi à true dans le fichier ; la passe « off » le coupe.
		perl -pi -e 's/^(\t)StoreSmash = true,.*$/${1}StoreSmash = false,/' "$F"
		if [ "$(grep -cE "^	StoreSmash(Dev)? = false," "$F")" != "2" ]; then echo "  off : StoreSmash et StoreSmashDev ne sont pas tous deux à false dans src : 0 vérification(s), 1 échec(s)"; failed=$((failed + 1)); continue; fi
	fi
	# Raccord Z4 (StoreSmashZ4) : allumé dans les passes on, film et off (contacts de la Zone_4 du banc) ; z4off le coupe.
	if [ "$pass" = "z4off" ]; then
		perl -pi -e 's/^(\t)StoreSmashZ4 = (true|false),/${1}StoreSmashZ4 = false,/; s/^(\t)StoreSmashZ4Dev = (true|false),/${1}StoreSmashZ4Dev = false,/' "$F"
		Z4OK=$(grep -cE "^	StoreSmashZ4(Dev)? = false," "$F")
	else
		perl -pi -e 's/^(\t)StoreSmashZ4 = false,/${1}StoreSmashZ4 = true,/' "$F"
		Z4OK=$(( $(grep -c "^	StoreSmashZ4 = true," "$F") * 2 ))
	fi
	if [ "$Z4OK" != "2" ]; then echo "  $pass : Features.StoreSmashZ4 introuvable : 0 vérification(s), 1 échec(s)"; failed=$((failed + 1)); continue; fi
	OUT="$TMP/l953casse-$pass.luau"
	{
		# Révision du film V29 dans la copie (empreinte LF de ShelfOpen/V29/Rendu) : « v29 » (629d3470, remise du 17/12 soir) ou
		# « qte » (V29-QTE de Clément, f6e567d1, 17/12 tard : révélation toujours à 2,64 s, plus de 1,74 ni de 2,85 s) ; la passe
		# « film » prend les repères de cette révision (L-953, Rendu raccordé par un autre agent).
		RSHA=$(tr -d '\r' < "$COPY/client/Controllers/ShelfOpen/V29/Rendu.luau" 2>/dev/null | sha256sum | cut -c1-64)
		case "$RSHA" in
			629d347011e92dc06233d595a0b3a6dd2df8bd725bc7ae57446403692c633d45) RENDU=v29 ;;
			f6e567d182ac5b3c0be7b0d83c08dbf1c6e39b41233e2bfddd660cd28c4c1088) RENDU=qte ;;
			# L-953 V29-Selection (Clément 18/12) : même chronologie que V29-QTE (révélation, masse, taille, durée) ; seuls la chute
			# et le départ sur le rayon changent (sample.fall, lift), que la casse ne lit pas.
			98ba02463292b4281f6d6c6cf00f56bc0dd0c8282801d8810bee1ea5613c043f) RENDU=qte ;;
			# L-1009 (Clément 23/12, V29-Camera) : V29-Selection, la caméra seule recule devant une grande caisse.
			255ed4a94b19deec91370bcc09a0edb447e43019934ef7c3bcd74433fed4a491) RENDU=qte ;;
			*) RENDU=inconnu ;;
		esac
		printf -- '--!nocheck\nSMASH_PASS = "%s"\nFEATURES_FILE_V29_OFF = %s\nRENDU_V29 = "%s"\n' "$pass" "$V29OFF" "$RENDU"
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
