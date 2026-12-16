#!/usr/bin/env bash
# Banc publication-paires (lot K du chantier de fidélité, 16/12 ; docs/claude/chantier-fidelite/LOTS.md) :
#   F-041 : contrôle UI-11 « écran ou contenu présent dans la place ⇒ interrupteurs allumés là où l'on publie » et profils
#           de clés (une clé jamais allumée sans ses prérequis) : paires.tsv, prerequis.tsv, paires.pl, verifier.sh,
#           releve-place.luau ;
#   F-057 : révision git dans Shared/Version (Revision = "?" dans le dépôt, inscrire-revision.sh à la publication).
# Parties :
#   A. Tables contre le vrai Config/Features (chaque clé a sa paire X / XDev) et contre releve-place.luau (chaque nom final
#      d'un motif est relevé).
#   B. Détecteur sur des données FIGÉES (fixtures/features-prod-1612.luau, relevés synthétiques) : UI-11 reproduit (place DEV
#      + configuration PROD = 9 incohérences attendues en littéraux), cohérent une fois les clés allumées, écrans d'avant,
#      jeu DEV, prérequis, lignes « retirée », clé inconnue, motifs « & », préfixe du relevé, table mutante.
#   C. Shared/Version : champ Revision « ? » lu par luau ; inscrire-revision.sh (commit, date, +modifs, --remettre à l'octet).
# Outillage seul : aucun code de jeu, aucun interrupteur (allumé / coupé sans objet). Rouge sur la base 1cacb34e (partie C).
# Entrée du lanceur :  "publicationpaires:$REPO/tools/ironix/bancs/publication-paires-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/}"
ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc publication-paires (F-041 contrôle UI-11, F-057 révision)"
FX="$H/fixtures"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
w() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
total=0
fails=0
ok() { total=$((total + 1)); [ "${VERBOSE:-}" = "1" ] && echo "ok    $1"; return 0; }
ko() { total=$((total + 1)); fails=$((fails + 1)); echo "ÉCHEC $1"; }
verifie() { if eval "$2"; then ok "$1"; else ko "$1"; fi; }

# A ------------------------------------------------------------------------------------------------------------------------------
FEAT="$SRC/shared/Config/Features.luau"
if [ ! -f "$FEAT" ]; then ko "A : $FEAT introuvable"; fi
cles_tables() {
	{ grep -v '^#' "$H/paires.tsv" | tr -d '\r' | awk -F'\t' 'NF==4{print $3}'
	  grep -v '^#' "$H/prerequis.tsv" | tr -d '\r' | awk -F'\t' 'NF==4{print $2; print $3}'; } | tr ',' '\n' | sed 's/^ *//;s/ *$//' | grep -v '^$' | sort -u
}
nk=0
for k in $(cles_tables); do
	nk=$((nk + 1))
	verifie "A : Features : $k = true|false" "tr -d '\r' < '$FEAT' | grep -qE '^	$k = (true|false),'"
	verifie "A : Features : ${k}Dev = true|false (paire X / XDev)" "tr -d '\r' < '$FEAT' | grep -qE '^	${k}Dev = (true|false),'"
done
verifie "A : 23 clés dans les tables (lu : $nk)" "[ $nk -eq 23 ]"
# Noms finaux des motifs (hors « ** », « FAIT/ », écran de 1er niveau) couverts par MARQUEURS / MARQUEURS_ATTRIBUTS.
marq="$(tr -d '\r' < "$H/releve-place.luau" | sed -n '/^local MARQUEURS = {/,/^}/p' | grep -oE '"[^"]+"' | tr -d '"')"
attrs="$(tr -d '\r' < "$H/releve-place.luau" | grep '^local MARQUEURS_ATTRIBUTS' | grep -oE '"[^"]+"' | tr -d '"')"
couvert() { # $1 = nom final ; vrai si un marqueur le couvre (exact, ou « X* » qui couvre « X… »)
	local m
	for m in $marq; do
		case "$m" in *'*') case "$1" in "${m%\*}"*) return 0 ;; esac ;; *) [ "$m" = "$1" ] && return 0 ;; esac
	done
	return 1
}
nm=0
while IFS= read -r motif; do
	[ -n "$motif" ] || continue
	nm=$((nm + 1))
	chemin="${motif%%@*}"
	if [ "$chemin" != "$motif" ]; then
		a="${motif#*@}"; a="${a%%=*}"
		verifie "A : attribut « $a » de « $motif » relevé (MARQUEURS_ATTRIBUTS)" "printf '%s\n' \$attrs | grep -qx '$a'"
		continue
	fi
	case "$chemin" in
		FAIT/*) verifie "A : fait « $chemin » produit par releve-place.luau" "grep -q '\"${chemin}\"' '$H/releve-place.luau'" ;;
		StarterGui/*/*|Workspace/*) n="${chemin##*/}"; verifie "A : nom « $n » de « $motif » dans MARQUEURS" "couvert '$n' || [ '$n' = FX_WindowGlints ]" ;;
		StarterGui/*) ok "A : écran « $chemin » (1er niveau, toujours relevé)" ;;
		*) ko "A : motif « $motif » hors de ce que releve-place.luau relève" ;;
	esac
done < <(grep -v '^#' "$H/paires.tsv" | tr -d '\r' | awk -F'\t' 'NF==4{print $2}' | sed 's/ *[|&] */\n/g')
verifie "A : 17 motifs dans paires.tsv (lu : $nm)" "[ $nm -eq 17 ]"

# B ------------------------------------------------------------------------------------------------------------------------------
FF="$FX/features-prod-1612.luau"
CP="$FX/cles-prod-1612.txt"
DEVP="$FX/place-dev-1612.txt"
OLDP="$FX/place-ecrans-anciens.txt"
# Copie en .txt : les cales du lanceur prennent tout perl lancé sur un .luau pour un correctif (code ≠ 0 = ERREUR_BANC).
tr -d '\r' < "$FX/features-prod-1612.luau" > "$T/features-fige.txt"
pp() { perl "$H/paires.pl" --features "$T/features-fige.txt" "$@" > "$T/out" 2>&1; echo $? > "$T/code"; tr -d '\r' < "$T/out" > "$T/o"; }
code() { cat "$T/code"; }
inco() { grep -c '^INCOHÉRENT' "$T/o"; }
a_ligne() { grep -qF -- "$1" "$T/o"; }

# B1 : UI-11 reproduit (place DEV + configuration PROD du 16/12, clé Configs Feature_UnboxCamera = false).
pp --place "$DEVP" --cles "$CP"
verifie "B1 : place DEV + PROD : code 1 (lu $(code))" "[ $(code) -eq 1 ]"
verifie "B1 : 9 incohérences (lu $(inco))" "[ $(inco) -eq 9 ]"
verifie "B1 : résumé 20 contrôles, 9 incohérences" "a_ligne 'paires.pl : 20 contrôle(s), 9 incohérence(s) (env prod, 19 ligne(s) de relevé, 1 clé(s) Configs)'"
for attendu in "boutique-v26 :|UiMatchMockups éteint en prod (fichier)" "boutique-v26-vip :|RobuxShopFixes1612 éteint en prod (fichier)" \
	"index-f2r :|IndexF2R éteint en prod (fichier)" "admin-f2r : « StarterGui/UI_Admin/Root@F2R »|AdminF2R éteint en prod (fichier)" \
	"recompenses-v23 :|RewardsCardsV23 éteint en prod (fichier)" "recompenses-badges :|RewardsIcons éteint en prod (fichier)" \
	"alerte-vol-v4 :|TheftAlertV4 éteint en prod (fichier)" "couloir-court : « FAIT/CouloirCourt »|ShortCorridor éteint en prod (fichier)" \
	"reflets-vitres :|WindowGlintsHide éteint en prod (fichier)"; do
	g="${attendu%%|*}"; d="${attendu#*|}"
	verifie "B1 : INCOHÉRENT paire $g … $d" "grep -F -- 'INCOHÉRENT paire $g' '$T/o' | grep -qF -- '$d'"
done
verifie "B1 : aucun prérequis en défaut (UnboxCamera coupé par clé, UnboxCinemaV2 éteint)" "! grep -q 'prérequis' '$T/o'"

# B2 : les 9 clés allumées par clés Configs dans la même publication : cohérent.
printf '%s\n' "Feature_UiMatchMockups = true" "Feature_RobuxShopFixes1612 = true" "Feature_IndexF2R = true" "Feature_AdminF2R = true" \
	"Feature_RewardsCardsV23 = true" "Feature_RewardsIcons = true" "Feature_TheftAlertV4 = true" "Feature_ShortCorridor = true" \
	"Feature_WindowGlintsHide = true" > "$T/allume.txt"
pp --place "$DEVP" --cles "$CP" --cles "$T/allume.txt"
verifie "B2 : clés allumées : code 0 (lu $(code))" "[ $(code) -eq 0 ]"
verifie "B2 : résumé 0 incohérence, 10 clés Configs" "a_ligne '20 contrôle(s), 0 incohérence(s) (env prod, 19 ligne(s) de relevé, 10 clé(s) Configs)'"

# B2b : une seule clé manquante (IndexF2R) : une seule incohérence, la bonne.
grep -v IndexF2R "$T/allume.txt" > "$T/allume8.txt"
pp --place "$DEVP" --cles "$CP" --cles "$T/allume8.txt"
verifie "B2b : sans IndexF2R : code 1, 1 incohérence (lu $(inco))" "[ $(code) -eq 1 ] && [ $(inco) -eq 1 ] && a_ligne 'INCOHÉRENT paire index-f2r'"

# B3 : écrans d'avant + PROD : cohérent.
pp --place "$OLDP" --cles "$CP"
verifie "B3 : écrans d'avant + PROD : code 0 (lu $(code))" "[ $(code) -eq 0 ]"
verifie "B3 : 0 incohérence, 10 lignes de relevé" "a_ligne '20 contrôle(s), 0 incohérence(s) (env prod, 10 ligne(s) de relevé, 1 clé(s) Configs)'"

# B4 : jeu DEV (X ou XDev) : la place DEV est cohérente.
pp --place "$DEVP" --cles "$CP" --env dev
verifie "B4 : place DEV + env dev : code 0 (lu $(code))" "[ $(code) -eq 0 ]"

# B5 : prérequis : UnboxCinemaV2 allumé par clé alors que UnboxCamera est coupé par clé.
printf '%s\n' "Feature_UnboxCinemaV2 = true" > "$T/v2.txt"
pp --place "$OLDP" --cles "$CP" --cles "$T/v2.txt"
verifie "B5 : UnboxCinemaV2 sans UnboxCamera : code 1, 1 incohérence" "[ $(code) -eq 1 ] && [ $(inco) -eq 1 ]"
verifie "B5 : ligne du prérequis" "a_ligne 'INCOHÉRENT prérequis ouverture-v2 : UnboxCinemaV2 allumé en prod (clé Configs) sans UnboxCamera (clé Configs)'"
pp --place "$OLDP" --cles "$T/v2.txt"
verifie "B5b : UnboxCamera du fichier (true) sans la clé Configs : cohérent" "[ $(code) -eq 0 ]"

# B6 : tuto v7 allumé seul : V4, V5, V5Fix manquent (et V5Fix seul n'ajoute rien de plus).
printf '%s\n' "| \`Feature_TutorialV7\` | true | essai |" > "$T/v7.txt"
pp --place "$OLDP" --cles "$T/v7.txt"
verifie "B6 : TutorialV7 seul : 3 incohérences (lu $(inco))" "[ $(code) -eq 1 ] && [ $(inco) -eq 3 ]"
for p in TutorialV4 TutorialV5 TutorialV5Fix; do
	verifie "B6 : tuto-v7 sans $p" "a_ligne 'INCOHÉRENT prérequis tuto-v7 : TutorialV7 allumé en prod (clé Configs) sans $p (fichier)'"
done
printf '%s\n' "Feature_TutorialV4 = true" "Feature_TutorialV5 = true" "Feature_TutorialV5Fix = true" >> "$T/v7.txt"
pp --place "$OLDP" --cles "$T/v7.txt"
verifie "B6b : profil complet du tuto v7 : cohérent" "[ $(code) -eq 0 ]"

# B7 : ligne « retirée » et commentaire ignorés.
printf '%s\n' "| \`Feature_UiMatchMockups\` | true | 13/12 | retirée le 15/12 |" "# Feature_RobuxShopFixes1612 = true" > "$T/retiree.txt"
pp --place "$DEVP" --cles "$CP" --cles "$T/retiree.txt"
verifie "B7 : clé retirée et commentaire ignorés : toujours 9 incohérences" "[ $(inco) -eq 9 ] && a_ligne '1 clé(s) Configs'"

# B8 : table avec une clé inconnue de Config/Features : code 2.
mkdir -p "$T/tab"; cp "$H/prerequis.tsv" "$T/tab/"
{ cat "$H/paires.tsv"; printf 'essai\tStarterGui/UI_Essai\tCleQuiNExistePas\tbanc\n'; } > "$T/tab/paires.tsv"
pp --place "$DEVP" --tables "$T/tab"
verifie "B8 : clé inconnue : code 2 et message" "[ $(code) -eq 2 ] && a_ligne 'CleQuiNExistePas'"

# B9 : table mutante (sans la ligne index-f2r) : le détecteur suit la table (8 incohérences, plus d'index-f2r).
cp "$H/prerequis.tsv" "$T/tab/"; grep -v '^index-f2r' "$H/paires.tsv" > "$T/tab/paires.tsv"
pp --place "$DEVP" --cles "$CP" --tables "$T/tab"
verifie "B9 : table sans index-f2r : 8 incohérences" "[ $(inco) -eq 8 ] && ! a_ligne 'index-f2r'"

# B10 : motifs « & » : UI_Index avec ItemPanel seul (ni ZoneSection ni Cards/Template) n'est pas l'Index F2R.
grep -v -e 'ZoneSection' -e 'Cards/Template' "$DEVP" > "$T/sansindex.txt"
pp --place "$T/sansindex.txt" --cles "$CP"
verifie "B10 : ItemPanel seul : pas d'index-f2r, 8 incohérences" "[ $(inco) -eq 8 ] && ! a_ligne 'index-f2r'"
# Motif « * » limité à un segment : Today_Preview_1 caché sous un autre écran ne déclenche rien.
printf '%s\n' "StarterGui/UI_Daily/Root/Cards/Today_Preview_1" > "$T/autre.txt"
pp --place "$T/autre.txt"
verifie "B10 : Today_Preview_ hors de UI_Rewards : cohérent" "[ $(code) -eq 0 ]"

# B11 : verifier.sh retire le préfixe « [ReleveUI11] » et la ligne de fin (sortie MCP collée telle quelle).
{ grep -v '^#' "$DEVP" | sed 's/^/[ReleveUI11] /'; echo "[ReleveUI11-fin] 19 ligne(s)"; } | sed 's/$/\r/' > "$T/mcp.txt"
mkdir -p "$T/depot/src/shared/Config"; cp "$FF" "$T/depot/src/shared/Config/Features.luau"
bash "$H/verifier.sh" --place "$T/mcp.txt" --cles "$CP" --repo "$T/depot" > "$T/v.out" 2>&1; vc=$?
verifie "B11 : verifier.sh sur une sortie MCP : code 1, 9 incohérences, 19 lignes" "[ $vc -eq 1 ] && [ \$(grep -c '^INCOHÉRENT' '$T/v.out') -eq 9 ] && grep -q '19 ligne(s) de relevé' '$T/v.out'"

# C ------------------------------------------------------------------------------------------------------------------------------
VER="$SRC/shared/Version.luau"
verifie "C : Version.luau : ligne « Revision = \"?\", » (état du dépôt)" "tr -d '\r' < '$VER' | grep -qx '	Revision = \"?\",'"
{ echo 'local V = (function()'; tr -d '\r' < "$VER" | grep -v '^--!'; echo 'end)()'
  echo 'print(`REV[{tostring(V.Revision)}] BUILD[{tostring(V.Build)}] GAME[{tostring(V.Game)}]`)'; } > "$T/v.luau"
lu="$("$LUAU" "$(w "$T/v.luau")" 2>&1)"
verifie "C : luau lit Revision « ? », Build et Game inchangés (lu : $lu)" "[ \"\$lu\" = 'REV[?] BUILD[0.0.1] GAME[Steal a Shop]' ]"
# inscrire-revision.sh sur un dépôt jetable (copie de Version.luau, fins de ligne gardées).
D="$T/jetable"
mkdir -p "$D/src/shared"; cp "$VER" "$D/src/shared/Version.luau"
( cd "$D" && git init -q && git config user.email banc@local && git config user.name banc && git config core.autocrlf false \
	&& git add -A && GIT_COMMITTER_DATE="2026-12-16T12:00:00" git commit -q -m essai --date "2026-12-16T12:00:00" ) || ko "C : dépôt jetable"
sha="$(git -C "$D" rev-parse --short=8 HEAD)"
bash "$H/inscrire-revision.sh" "$D" > "$T/i.out" 2>&1; ic=$?
verifie "C : inscrire : code 0 (lu $ic)" "[ $ic -eq 0 ]"
verifie "C : inscrire : Revision = \"<commit> 2026-12-16\"" "tr -d '\r' < '$D/src/shared/Version.luau' | grep -qx '	Revision = \"$sha 2026-12-16\",'"
seule_ligne() { [ "$(git -C "$D" diff --numstat | cut -f1,2)" = "$(printf '1\t1')" ]; }
verifie "C : inscrire : seule la ligne Revision change" seule_ligne
fins_gardees() { local f="$D/src/shared/Version.luau"; if grep -q $'\r' "$VER"; then [ "$(grep -c $'\r$' "$f")" -eq "$(wc -l < "$f")" ]; else ! grep -q $'\r' "$f"; fi; }
verifie "C : inscrire : fins de ligne d'origine gardées" fins_gardees
echo "-- modif" > "$D/src/shared/Autre.luau"
bash "$H/inscrire-revision.sh" "$D" > /dev/null 2>&1
verifie "C : src modifié hors Version.luau : « +modifs »" "tr -d '\r' < '$D/src/shared/Version.luau' | grep -qx '	Revision = \"$sha 2026-12-16 +modifs\",'"
rm -f "$D/src/shared/Autre.luau"
bash "$H/inscrire-revision.sh" --remettre "$D" > /dev/null 2>&1; rc=$?
verifie "C : --remettre : code 0 et fichier identique à l'octet" "[ $rc -eq 0 ] && cmp -s '$VER' '$D/src/shared/Version.luau'"
printf 'return {}\n' > "$D/src/shared/Version.luau"
bash "$H/inscrire-revision.sh" "$D" > /dev/null 2>&1; rc=$?
verifie "C : sans ligne Revision : refus (code 2, lu $rc)" "[ $rc -eq 2 ]"

echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]
