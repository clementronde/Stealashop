#!/usr/bin/env bash
# Banc annonces2512 (L-1053, Clément 25/12 ; Features.TopAnnounceV4) : entrées de zone et annonces neuves, petite icône en bas à droite.
# Vrais ZoneBannerController, EventTopController, EventTop/*, EventPillsController, HudDevice, TopSpace, TopSlot, TopMotion, HudMask,
# Motion et leurs voisins du haut, sur le faux Roblox et les écrans de hautecran (vraies places à l'écran) ; écrans neufs d'après la
# note de Clément (scene.luau). Attentes en littéraux.
#   zone-*        écran d'entrée de zone neuf          evenement-*   écran des annonces neuf, pastilles, places par appareil
#   arrivee-*     joueur arrivé pendant l'événement (« tard » : bouton de saut arrivé après)
#   coffre-*      le coffre, avec les attributs relevés chez les vrais FortuneTowerService et EventTopService (vault2512-banc, « releve »)
#   ensemble-*    les deux ensemble, et contre toutes les autres cartes du haut ; ensemble-*-zone, -evenement : un seul écran posé
#   trace-*       écrans d'aujourd'hui, interrupteurs du DEV : toutes les propriétés, image par image, IDENTIQUES au commit BASE
#   coupe-*       écrans neufs, TopAnnounceV4 coupé : pareil
#   bash run.sh [racine du dépôt] [parties…]   VERBOSE=1 ; MUTANT=<nom> ; EN_PARALLELE=6 ; mutants : mutants.sh
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASEDIR="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASEDIR="$(cygpath -u "$BASEDIR")"
	for d in "$BASEDIR"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && { NOTES="$d"; break; }; done
fi
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
PARTS="${*:-zone-pc zone-tel evenement-pc evenement-tel evenement-petit evenement-encoche evenement-tablette evenement-tele arrivee-pc arrivee-tard coffre-tel ensemble-pc ensemble-tel ensemble-tel-zone ensemble-tel-evenement trace-pc trace-tel coupe-pc coupe-tel}"
BASE="${BASE:-c0f0f2d6d}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc annonces2512 (annonces du haut)"
B60="${NOTES:-}/a62-banc/autres-bancs/a60-banc"; A75="${NOTES:-}/a85-banc/autres-bancs/a75-banc"
if [ ! -f "$B60/stubs.luau" ]; then echo "$LABEL : faux Roblox introuvable : 0 vérification(s), 1 échec(s)"; exit 1; fi
if ! grep -q "TopAnnounceV4 = " "$ROOT/src/shared/Config/Features.luau"; then echo "$LABEL : SAUTÉ (arbre d'avant TopAnnounceV4), 0 vérification(s), 0 échec(s)"; exit 0; fi
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
C=client/Controllers
FILES="shared $C/UI $C/Escape $C/EventTop"
for n in Hud Gain UiFeel Notify Chase ChaseFeel UnlockBanner Announce AdminAnnouncement ZoneBanner EventTop EventPills TreadmillGoal Wanted TheftAlert EventBanner; do FILES="$FILES $C/${n}Controller.luau"; done
sources() {
	(cd "$1" && find $FILES -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
copie() { # <src> <dossier> <TopAnnounceV4> <fourgon> : le reste comme au DEV pour ces écrans
	mkdir -p "$2"; (cd "$1" && cp -r --parents $FILES "$2" 2>/dev/null)
	perl -pi -e "s/^(\\tTopAnnounceV4(?:Dev)? = )(?:true|false),/\${1}$3,/; s/^(\\t(?:TopBannerOrder|WantedFade|EventTop|WantedList|TutoAfterGuide|Zone7|Zone8|Zone9|Zone10|Zone11|Zone12) = )false,/\${1}true,/; s/^(\\tNextZoneOffMatHidden = )true,/\${1}false,/; s/^(\\tArmoredVanBanner = )false,/\${1}$4,/; s/^(\\tRobbedOneDisplay(?:Dev)? = )true,/\${1}false,/" "$2/shared/Config/Features.luau"
}
programme() { # <src> <mode> <taille> <écrans neufs> <avant le début>
	echo "MODE = \"$2\" SIZE = \"$3\" NEUF = \"$4\" OLD = false $5"
	echo "do local plus = SIZE == 'tele' and 'pc' or SIZE REAL_SIZE = SIZE end"
	cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau" "$A75/ext-a75.luau"
	tr -d '\r' < "$ME/../bandeau2212-banc/pre.luau"; tr -d '\r' < "$ME/../ecransvol-banc/pre.luau"; tr -d "\r" < "$ME/../hautlibre-banc/pre.luau"; tr -d "\r" < "$ME/../hautecran-banc/pre.luau"; tr -d "\r" < "$ME/pre.luau"
	sources "$1"
	echo "function ECRAN()"; tr -d '\r' < "$ME/../eventtop-banc/ecran.luau"; echo "end"
	cat "$B60/setup.luau" "$B60/setup-a60.luau" "$A75/setup-a75.luau"
	echo "SIZE = if SIZE == 'pc' or SIZE == 'tele' then 'pc' else 'tel'" # hautecran ne connaît que ces deux tailles
	tr -d '\r' < "$ME/../hautecran-banc/scene.luau"
	echo "SIZE = REAL_SIZE"; tr -d '\r' < "$ME/scene.luau"; tr -d '\r' < "$ME/tests.luau"
}
lancer() { # <src> <mode> <taille> <neuf> <avant> <sortie>
	programme "$1" "$2" "$3" "$4" "$5" > "$6.luau"
	timeout 900 "$LUAU" "$(cygpath -w "$6.luau")" > "$6.txt" 2>&1
}
partie() { # <partie> ; écrit TMP/<partie>.txt
	local mode taille reste neuf=deux copy="$TMP/src-$1" on=true van=false avant=""
	IFS=- read -r mode taille reste <<< "$1"
	[ "$mode" = zone ] && neuf=zone
	[ -n "$reste" ] && neuf="$reste"
	[ "$mode" = evenement ] && van=true # la bannière du fourgon, rallumée : elle doit rester éteinte
	if [ "$mode" = arrivee ]; then
		avant='START = function() local t = EPOCH + now() + 300; for k, v in { AdminAbuseFactor_Speed = 1.5, AdminAbuseEndsAt_Speed = t, AdminAbuseFactor_Cash = 1.5, AdminAbuseEndsAt_Cash = t, AdminAbuseList = "Cash,Speed", AdminAbuseTheme = "Disco", AdminAbuseThemeEndsAt = t, TruckZone = 3, TruckHP = 5, TruckMaxHP = 9, TruckEndsAt = t, VaultZone = 6, VaultPosition = Vector3.new(1, 2, 3), VaultSpawnedAt = t - 298, VaultHP = 5, VaultMaxHP = 9, VaultEndsAt = t } do Workspace:SetAttribute(k, v) end end'
		[ "$taille" = tard ] && { taille=tel; avant="$avant LATE_JUMP = true"; }
	fi
	if [ "$mode" = trace ] || [ "$mode" = coupe ]; then
		[ "$mode" = trace ] && neuf=aucun || on=false
		if ! git -C "$ROOT" cat-file -e "$BASE^{commit}" 2>/dev/null; then echo "SAUTÉ : commit $BASE absent, 0 vérification(s), 0 échec(s)" > "$TMP/$1.txt"; return; fi
		copie "$ROOT/src" "$copy" "$on" true
		if [ -n "${MUTANT:-}" ]; then perl "$ME/mutant.pl" "$MUTANT" "$copy" || { echo "mutant pas posé" > "$TMP/$1.txt"; return; }; fi
		mkdir -p "$TMP/avant-$1"; git -C "$ROOT" archive "$BASE" src | tar -x -C "$TMP/avant-$1"
		# Seuls changements voulus depuis (Clément 25/12, L-1053), posés ici dans la version d'avant : durées et textes en minuscules, la durée
		# sous chaque boost même quand elles sont égales. Tout le reste doit rester identique, image par image.
		perl -pi -e 's/"%d S"/"%d s"/; s/`\{minutes\} MIN`/`{minutes} min`/; s/`\{hours\} H` else `\{hours\} H \{rest\}`/`{hours} h` else `{hours} h {rest}`/' "$TMP/avant-$1/src/$C/EventTopController.luau"
		perl -pi -e 's/STOLEN ITEMS CAN TURN %s/Stolen items can turn %s/' "$TMP/avant-$1/src/shared/Config/EventTop.luau"
		perl -0777 -pi -e 's/\r//g; s/local same = spec\.Same == true/local same = false/ or die; s/\t\tsetText\(body\.EventTimer, spec\.Time or ""\)\n\t\tpart\(body\.EventTimer, Settings\.PartTime\)\n(?=\t\tlocal lines: \{ BoostLine \} = spec\.Lines or \{\}\n\t\tlocal list)// or die; s/setText\(frame\.BoostName, self:TitleOf\(line\.Look, nil\)\)/setText(frame.BoostName, (string.gsub(string.lower(self:TitleOf(line.Look, nil)), "^%l", string.upper)))/ or die; s/TEXTS\.Mutation, mutation\.Name\)/TEXTS.Mutation, string.lower(mutation.Name))/ or die' "$TMP/avant-$1/src/$C/EventTop/View.luau" || echo "version d'avant pas accordée" > "$TMP/avant-$1/src/$C/EventTop/View.luau"
		copie "$TMP/avant-$1/src" "$TMP/avant-$1/copie" "$on" true
		lancer "$copy" trace "$taille" "$neuf" "" "$TMP/t-$1-apres"; lancer "$TMP/avant-$1/copie" trace "$taille" "$neuf" "" "$TMP/t-$1-avant"
		local n; n=$(grep -c '^T ' "$TMP/t-$1-avant.txt")
		if [ "$n" -gt 1500 ] && cmp -s <(grep '^T ' "$TMP/t-$1-avant.txt") <(grep '^T ' "$TMP/t-$1-apres.txt") && ! grep -q "ERREUR" "$TMP/t-$1-apres.txt"; then echo "$1 : $n images identiques, 1 vérification(s), 0 échec(s)"
		else { diff <(grep '^T ' "$TMP/t-$1-avant.txt") <(grep '^T ' "$TMP/t-$1-apres.txt") | cut -c1-500 | head -4; grep -hE "ERREUR|luau:[0-9]+:" "$TMP/t-$1-avant.txt" "$TMP/t-$1-apres.txt" | cut -c1-300 | head -4; echo "  ÉCHEC $1 : $n images, différentes de la version d'avant"; echo "1 vérification(s), 1 échec(s)"; }; fi > "$TMP/$1.txt"
		return
	fi
	copie "$ROOT/src" "$copy" "$on" "$van"
	if [ -n "${MUTANT:-}" ]; then perl "$ME/mutant.pl" "$MUTANT" "$copy" || { echo "mutant pas posé" > "$TMP/$1.txt"; return; }; fi
	if [ "$mode" = coffre ]; then
		avant="RELEVE = { allume = {}, coupe = {} } $(bash "$ME/../vault2512-banc/run.sh" "$ROOT" releve | awk '$1 == "R" { printf "table.insert(RELEVE.%s, { %s, \"%s\", \"%s\" }) ", $2, $3, $4, $5 }')"
	fi
	lancer "$copy" "$mode" "$taille" "$neuf" "$avant" "$TMP/$1"
}
n=0
for part in $PARTS; do partie "$part" & n=$((n + 1)); [ $((n % ${EN_PARALLELE:-6})) = 0 ] && wait; done; wait
total=0; failed=0
for part in $PARTS; do
	line=$(grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$TMP/$part.txt" | tail -1)
	if [ -z "$line" ]; then grep -vE "^  ok" "$TMP/$part.txt" | tail -12 | cut -c1-400; echo "  $part : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	if [ "${VERBOSE:-}" = 1 ]; then cat "$TMP/$part.txt"; else grep -E "ÉCHEC|ERREUR|attempt to|SAUTÉ|identiques|^[<>]" "$TMP/$part.txt" | cut -c1-600 | head -40; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $part : $c contrôles, $f raté(s)"; total=$((total + c)); failed=$((failed + f))
done
[ -n "${GARDE:-}" ] && cp "$TMP"/*.txt "$GARDE"/ 2>/dev/null
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
