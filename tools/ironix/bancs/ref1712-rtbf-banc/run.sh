#!/usr/bin/env bash
# Banc ref1712-rtbf (lot REF-1712, décision D5 de Cantin, clés de sauvegarde : « vérifie explicitement la compatibilité avec les
# anciens profils PROD à partir de profils représentatifs isolés ») ; Features.RtbfKeysFix.
# Ce que l'interrupteur change : les clés des journaux PARTAGÉS (Feedback_v1, AdminLog_v1, ligne AWARD des titres), jamais le
# profil d'un joueur (DataStore PlayerData, clé Player_<UserId>). Parties :
#   lecture   tests.lecture.luau sur la copie du DEV de référence (vue prod) : lecteurs de l'interrupteur, profil indépendant ;
#   profils   banc profils du dossier des notes (prodmode-banc/profils.sh : 5 anciens profils PROD synthétiques v1 et v8,
#             débutant, joueur moyen, gros joueur à 60 objets et 20 présentoirs, acheteur Robux avec reçus, gamepass, dons,
#             classements, tuto arrêté ; chargés par le jeu démarré tel qu'en PROD, sauvegardés, rechargés), lancements lot1 et
#             fichier, une fois avec RtbfKeysFix = true, une fois = false (seul changement) : les deux verts, sauvegardes
#             écrites (clés et contenu) identiques octet pour octet, sorties identiques ;
#   anciennes tests.anciennes-feedback.luau (en-tête du test F du banc rtbf) et tests.anciennes-journal.luau (après le test J du
#             banc rtbf) : données d'avant déjà là quand l'interrupteur s'allume : gardées telles quelles, relues, aucune
#             écriture sous une autre clé ;
#   rtbf      banc rtbf (F, J, L : lecteurs MAIL et LOG des anciennes entrées) sur la copie du DEV de référence (vue dev).
# MUTANT=<nom> (mutants.sh) : défaut injecté. Attentes en littéraux.
#   bash run.sh [racine du dépôt] [parties…]      VERBOSE=1 : sortie complète
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
shift || true
PARTS="${*:-lecture profils anciennes rtbf}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc ref1712-rtbf (RtbfKeysFix : anciens profils PROD et anciennes clés)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="${NOTES_BANCS:-$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
RB="$ME/../rtbf-banc"
for f in "$NOTES/prodmode-banc/profils.sh" "$NOTES/sortie-lot1-banc/coupe.sh" "$RB/run.sh" "$RB/tests.feedback.luau" "$RB/tests.journal.luau" "$ME/../notes/a98-banc/harness.luau" "$ME/../ref1712-commun/config.sh"; do
	[ -f "$f" ] || { echo "$LABEL : mise en place introuvable ($f) : 0 vérification(s), 1 échec(s)"; exit 1; }
done
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
ok() { total=$((total + 1)); [ "${VERBOSE:-}" = "1" ] && echo "  ok   $1"; return 0; }
ko() { total=$((total + 1)); failed=$((failed + 1)); echo "  ÉCHEC $1"; }
count() { # $1 étiquette, $2 sortie, $3 motif de la ligne de bilan
	local line c f
	line=$(printf '%s\n' "$2" | grep -E "$3" | tail -1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$2"; else printf '%s\n' "$2" | grep -E "ÉCHEC|ERREUR|attempt to" | grep -v "WARN\]" | sed "s/^/[$1] /" | head -30 || true; fi
	if [ -z "$line" ]; then
		printf '%s\n' "$2" | tail -12 | sed "s/^/[$1] /"
		echo "  $1 : arrêté avant la fin : 0 vérification(s), 1 échec(s)"
		failed=$((failed + 1))
		return
	fi
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+" | tail -1)
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+" | tail -1)
	echo "  $1 : $c vérification(s), $f échec(s)"
	[ "$c" -gt 0 ] || failed=$((failed + 1))
	total=$((total + c))
	failed=$((failed + f))
}
luaurun() { local w="$1"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$1")"; "$LUAU" "$w" 2>&1; }
sources() { # $1 racine src, $2… fichiers ou dossiers
	local root="$1"; shift
	(cd "$root" && find "$@" -name '*.luau' 2>/dev/null | sed 's|^\./||' | sort) | awk -v root="$root" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
# Mutants : remplacement littéral dans une copie de src ; introuvable = code 3.
mutate() { # $1 copie de src, $2 nom du mutant visé (rien si MUTANT est autre)
	[ "${MUTANT:-}" = "$2" ] || return 0
	local file from to
	case "$2" in
	profilcle) # la clé du profil changerait avec l'interrupteur
		file="server/Services/DataService.luau"
		from='	local key = `Player_{player.UserId}`'
		to='	local key = if (require(ReplicatedStorage.Shared.Config.Features) :: any).RtbfKeysFix == true then `User_{player.UserId}` else `Player_{player.UserId}`' ;;
	ecrase) # le message du jour remplacerait les entrées d'avant de la clé
		file="server/Services/FeedbackService.luau"
		from='				local list = if type(value.Entries) == "table" then value.Entries else {}
				for _, entry in entries do
					if anonymous then'
		to='				local list = if type(value.Entries) == "table" and not anonymous then value.Entries else {}
				for _, entry in entries do
					if anonymous then' ;;
	lecteur) # l'onglet LOG ne lirait plus les clés de jour d'avant
		file="server/Services/AdminPanelService.luau"
		from='for _, entry in readDay(day) do'
		to='for _, entry in (if rtbf then {} else readDay(day)) do' ;;
	*) echo "mutant inconnu : $2"; exit 3 ;;
	esac
	perl -pi -e 's/\r$//' "$1/$file"
	FROM="$from" TO="$to" perl -e 'my $p = shift; open(my $h, "<:raw", $p) or exit 9; local $/; my $s = <$h>; close $h; my $n = ($s =~ s/\Q$ENV{FROM}\E/$ENV{TO}/); exit 7 unless $n; open($h, ">:raw", $p) or exit 9; print $h $s; close $h; exit 0' "$1/$file" || { echo "mutant $2 pas posé dans $file"; exit 3; }
}
if [ -n "${MUTANT:-}" ]; then case "$MUTANT" in profilcle | ecrase | lecteur) ;; *) echo "mutant inconnu : $MUTANT"; exit 3 ;; esac; fi
PROD="$TMP/src-prod"
DEV="$TMP/src-dev"
bash "$ME/../ref1712-commun/config.sh" "$ROOT/src" "$PROD" prod || { echo "$LABEL : copie prod impossible : 0 vérification(s), 1 échec(s)"; exit 1; }
bash "$ME/../ref1712-commun/config.sh" "$ROOT/src" "$DEV" dev || { echo "$LABEL : copie dev impossible : 0 vérification(s), 1 échec(s)"; exit 1; }
for m in profilcle ecrase lecteur; do mutate "$PROD" "$m"; mutate "$DEV" "$m"; done

for part in $PARTS; do
	case "$part" in
	lecture)
		OUT="$TMP/lecture.luau"
		{
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
			echo "SOURCES = {}"
			sources "$PROD" .
			tr -d '\r' < "$ME/tests.lecture.luau"
		} > "$OUT"
		count lecture "$(luaurun "$OUT")" "^banc ref1712-rtbf lecture : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
		;;
	profils)
		# Profils sans la configuration de référence (les attentes du banc profils sont celles du jeu PROD) : src du commit,
		# RtbfKeysFix seul basculé (et sa variante Dev, pour le lancement « fichier »). Chaque dépôt factice a son petit dépôt git
		# (HEAD = Features de la passe) : le banc profils relit le Features du commit sous la coupe du lot 1.
		W="$TMP/profils-garde.sh"
		sed -e "s|^H=\"\$(cd \"\$(dirname \"\$0\")\" \&\& pwd)\"|H=\"$NOTES/prodmode-banc\"|" -e "s|^trap 'rm -rf \"\$TMP\"' EXIT|echo \"GARDE \$TMP\"|" "$NOTES/prodmode-banc/profils.sh" > "$W"
		grep -q "^echo \"GARDE " "$W" && grep -q "^H=\"$NOTES/prodmode-banc\"" "$W" || { ko "profils : copie du banc profils impossible (forme changée)"; continue; }
		# 23/12 : les attentes du banc profils mises à jour le 22/12 (notes/bancs-rouges-2212/profils.pl, avec leurs décisions), posées par un
		# faux luau.exe comme le fait son enveloppe ; patch sans effet : échec.
		PH="$TMP/home-profils"; PL="$(cd "$ME/../notes/bancs-rouges-2212" && pwd)/profils.pl"
		mkdir -p "$PH/.rokit/bin"
		{
			echo '#!/usr/bin/env bash'
			echo 'f="$(cygpath -u "$1")"'
			echo "PATCH_OK=\"$TMP/profils-patch\" perl -0777 -pi \"$PL\" \"\$f\" || { echo \"profils.pl en erreur\"; exit 1; }"
			echo "exec \"$HOME/.rokit/bin/luau.exe\" \"\$@\""
		} > "$PH/.rokit/bin/luau.exe"
		chmod +x "$PH/.rokit/bin/luau.exe"
		for v in on off; do
			R="$TMP/depot-$v"
			mkdir -p "$R/tools/ironix"
			cp -r "$ROOT/src" "$R/src"
			for p in tools/ironix/sortie-v1-candidate.changements.tsv tools/ironix/commun tools/ironix/profil-lancement.exceptions.tsv; do
				[ -e "$ROOT/$p" ] && cp -r "$ROOT/$p" "$R/$p"
			done
			if [ "$v" = on ]; then V=true; else V=false; fi
			perl -pi -e "s/^(\\t)RtbfKeysFix(Dev)? = (true|false),/\${1}RtbfKeysFix\${2} = $V,/" "$R/src/shared/Config/Features.luau"
			[ "$v" = on ] && mutate "$R/src" profilcle
			if [ "$(grep -cE "^	RtbfKeysFix(Dev)? = $V," "$R/src/shared/Config/Features.luau")" = "2" ]; then ok "profils $v : RtbfKeysFix et RtbfKeysFixDev = $V"; else ko "profils $v : RtbfKeysFix = $V pas posé"; fi
			(cd "$R" && git init -q && git -c user.name=banc -c user.email=banc@banc.invalid add src/shared/Config/Features.luau && git -c user.name=banc -c user.email=banc@banc.invalid commit -q -m "banc ref1712") || ko "profils $v : dépôt git factice"
			out=$(HOME="$PH" VERBOSE=1 bash "$NOTES/sortie-lot1-banc/coupe.sh" "$W" "$R" lot1 fichier 2>&1) # VERBOSE : chaque contrôle et sa valeur dans out.<lot>.txt, comparés plus bas
			printf '%s\n' "$out" > "$TMP/profils-$v.txt"
			count "profils $v" "$out" "^banc profils .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
		done
		[ -s "$TMP/profils-patch" ] || ko "profils : profils.pl n'a rien changé"
		A="$(grep -o "^GARDE .*" "$TMP/profils-on.txt" | head -1 | cut -d' ' -f2)"
		B="$(grep -o "^GARDE .*" "$TMP/profils-off.txt" | head -1 | cut -d' ' -f2)"
		if [ -n "$A" ] && grep -q "RtbfKeysFix = true" "$A/run.profils.lot1.luau" 2>/dev/null; then ok "profils on : lancement lot1 joué avec RtbfKeysFix = true"; else ko "profils on : lancement lot1 sans RtbfKeysFix = true"; fi
		# Seul le lancement lot1 écrit ses sauvegardes (SEED, relues par « retour ») ; fichier : sa sortie seule.
		for lot in lot1 fichier; do
			if [ "$lot" = fichier ]; then :
			elif [ -s "$A/seed.$lot.luau" ] && [ -s "$B/seed.$lot.luau" ] && cmp -s "$A/seed.$lot.luau" "$B/seed.$lot.luau"; then
				ok "profils $lot : sauvegardes des anciens profils identiques octet pour octet, interrupteur allumé ou coupé ($(grep -c '^SEED\[' "$A/seed.$lot.luau") clés Player_)"
			else
				ko "profils $lot : sauvegardes différentes entre RtbfKeysFix allumé et coupé (ou absentes)"
			fi
			if [ -n "$A" ] && [ -n "$B" ] && diff -q <(grep -vE '^SEED\[|interrupteur\(s\) changé' "$A/out.$lot.txt") <(grep -vE '^SEED\[|interrupteur\(s\) changé' "$B/out.$lot.txt") > /dev/null; then
				ok "profils $lot : chaque contrôle des anciens profils (avec ses valeurs) donne la même ligne, allumé ou coupé ($(grep -c "ok " "$A/out.$lot.txt") lignes ok)"
			else
				ko "profils $lot : sorties différentes entre allumé et coupé"
			fi
		done
		if [ -s "$A/seed.lot1.luau" ] && [ "$(grep -c '^SEED\["Player_' "$A/seed.lot1.luau")" = "$(grep -c '^SEED\[' "$A/seed.lot1.luau")" ]; then ok "profils : toutes les sauvegardes sous une clé Player_<UserId>"; else ko "profils : une sauvegarde hors clé Player_"; fi
		rm -rf "$A" "$B"
		;;
	anciennes)
		OUT="$TMP/anciennes-f.luau"
		{
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
			echo "SOURCES = {}"
			for f in shared/Config/Feedback.luau shared/Config/DeepFreeze.luau server/Services/FeedbackService.luau shared/Config/Features.luau; do
				printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$PROD/$f"; printf '\n]==========]\n'
			done
			tr -d '\r' < "$RB/tests.feedback.luau" | sed -n '1,/^-- Interrupteur dans Features/p' | sed '$d'
			tr -d '\r' < "$ME/tests.anciennes-feedback.luau"
		} > "$OUT"
		count "anciennes feedback" "$(luaurun "$OUT")" "^banc ref1712-rtbf anciennes-feedback : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
		FILES="shared/ItemWeight.luau server/Services/AdminService.luau server/Services/LiveFeaturesService.luau shared/Config/LiveFeatures.luau shared/AdminLists.luau shared/Format.luau shared/Types/Profile.luau shared/Net/Definitions.luau shared/Net/Validate.luau"
		for m in Admin Balance Cosmetics DeepFreeze Features Items LiveEvents Boosts Weight Tools Disguise Monetization Mutations Potions Rarities SkillTree Unbox Upgrades Zones; do
			FILES="$FILES shared/Config/$m.luau"
		done
		OUT="$TMP/anciennes-j.luau"
		{
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
			echo "SOURCES = {}"
			printf '%s\n' $FILES | awk -v root="$PROD" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
			tr -d '\r' < "$ME/../notes/a98-banc/harness.luau"
			tr -d '\r' < "$RB/tests.journal.luau" | grep -v '^print(`banc rtbf J : '
			tr -d '\r' < "$ME/tests.anciennes-journal.luau"
		} > "$OUT"
		count "anciennes journal" "$(luaurun "$OUT")" "^banc ref1712-rtbf anciennes-journal : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
		;;
	rtbf)
		R="$TMP/depot-dev"
		mkdir -p "$R/tools/ironix"
		cp -r "$DEV" "$R/src"
		for p in tools/ironix/sortie-v1-candidate.changements.tsv tools/ironix/commun; do
			[ -e "$ROOT/$p" ] && cp -r "$ROOT/$p" "$R/$p"
		done
		count "rtbf (DEV de référence)" "$(bash "$RB/run.sh" "$R" 2>&1)" "^banc rtbf : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
		;;
	*) echo "partie inconnue : $part"; failed=$((failed + 1)) ;;
	esac
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
