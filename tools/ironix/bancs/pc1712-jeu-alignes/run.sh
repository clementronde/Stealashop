#!/usr/bin/env bash
# Banc pc1712-jeu-alignes (17/12 tard, parcours de Cantin vérifiés par Claude, partie jeu : T-649, T-794, T-765, T-506, T-857).
# Le commit f0cd3ef2 (alignement de la PROD sur le DEV, 210 interrupteurs X = true) a laissé des bancs dont les attentes
# supposent encore « X = false en PROD, XDev = true » ou un appui de vol d'1 s (StealHoldLonger coupé en PROD) : ils rougissent
# sur l'arbre d'aujourd'hui sans que le jeu ait changé pour un joueur du DEV (la variante Dev, déjà allumée, est le code
# que la PROD fait désormais tourner). Ce banc ne touche à aucun de ces bancs :
#   A. alignement   (attentes en dur) : dans Config/Features de l'arbre, chaque X qui a une variante XDev vaut XDev, sauf
#                   ceux au DEV seulement, lus par xdev-sans-prod.sh (l'outil d'avant publication) : jamais l'inverse ;
#                   les interrupteurs des fiches valent true ; StealHoldLonger est coupé (Cantin 21/12 : appui de 1 s) ;
#                   et le vrai PvPService accepte un vol tenu 1 s (objet pris, aucun « maintien trop court », lu dans
#                   la sortie du banc l824 lancé tel quel sur l'arbre).
#   B. avant        chaque banc de la liste tourne sur une copie de l'arbre où SEULS les 210 interrupteurs du commit f0cd3ef2
#                   reprennent leur valeur d'avant (patch inverse de f0cd3ef2 sur Config/Features ; aucun autre fichier de src
#                   ne change) : le monde que leurs attentes supposent. Leur passe « allumée » (variante Dev, jeu DEV simulé
#                   ou interrupteur posé par le banc) y exerce le même code que la PROD alignée.
# Entrées du lanceur (un lancement par groupe, pour tenir sous le délai) : pc1712jeuA (alignement.sh, partie A seule), pc1712jeuvol
# (vol.sh), pc1712jeututo (tuto.sh), pc1712jeuautres (autres.sh), pc1712jeucompl (complements.sh) : partie B sur leur groupe.
#   bash run.sh [racine du dépôt]      PC_PARTIES="A B" ; PC_BANCS="volsave l824 …" (défaut : toute la liste) ; VERBOSE=1
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
NAME="banc pc1712-jeu-alignes"
F="$SRC/shared/Config/Features.luau"
[ -f "$F" ] || { echo "$NAME : Config/Features introuvable ($F) : 0 vérification(s), 1 échec(s)"; exit 1; }
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
B="$ROOT/tools/ironix/bancs"
# id:script (scripts du dépôt ou des notes, comme dans le lanceur)
LISTE_DEFAUT="volsave:$NOTES/volsave-banc/run.sh robrules:$NOTES/robrules-banc/run.sh l806:$B/l806-banc/run.sh l824:$B/l824-banc/run.sh greedyfix:$B/greedyfix-banc/run.sh fullguard:$B/fullguard-banc/run.sh murnuit:$B/murnuit-banc/run.sh adminjournal:$B/adminjournal-banc/run.sh stowsave:$B/stowsave-banc/run.sh l860:$B/l860-banc/run.sh l823:$B/l823-banc/run.sh carrynotlost:$B/carrynotlost-banc/run.sh tutonight:$B/tutonight-banc/run.sh tutov4:$B/tutov4-banc/run.sh tutoguard:$B/tutoguard-banc/run.sh tutov5:$B/tutov5-banc/run.sh tutov7:$B/tutov7-banc/run.sh admin1612:$B/admin1612-banc/run.sh t2tuto:$B/t2tuto-banc/run.sh volsimple:$B/vol-simple-banc/run.sh tutogift:$B/tutogift-banc/run.sh eventloot:$B/eventloot-banc/run.sh cinemav22:$B/cinemav22-banc/run.sh l953film:$B/l953film-banc/run.sh p1tuto:$B/preuves1-tuto-banc/run.sh verroupiege:$B/verroupiege-banc/run.sh rtbf:$B/rtbf-banc/run.sh"
LISTE="${PC_LISTE:-$LISTE_DEFAUT}"
if [ -n "${PC_BANCS:-}" ]; then
	sel=""; for e in $LISTE; do for w in $PC_BANCS; do [ "${e%%:*}" = "$w" ] && sel="$sel $e"; done; done; LISTE="$sel"
fi

checks=0; fails=0
ok() { checks=$((checks + 1)); [ -n "${VERBOSE:-}" ] && echo "  ok   $1"; return 0; }
ko() { checks=$((checks + 1)); fails=$((fails + 1)); echo "  ÉCHEC $1"; }
expect() { if eval "$1"; then ok "$2"; else ko "$2"; fi; }

T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT

PARTIES="${PC_PARTIES:-A B}"
# ---------------------------------------------------------------- A. alignement
if [[ " $PARTIES " == *" A "* ]]; then
echo "--- A. alignement de la PROD sur le DEV (Config/Features de l'arbre)"
perl -ne 'if (/^\s(\w+) = (true|false),/) { $v{$1}=$2 } END { for $k (sort keys %v) { next if $k =~ /Dev$/; next unless exists $v{$k."Dev"}; print "$k\n" if $v{$k} ne $v{$k."Dev"} } }' "$F" | tr -d '\r' > "$T/ecarts.txt"
ecarts="$(tr '\n' ' ' < "$T/ecarts.txt" | sed 's/ $//')"
# 23/12 : la liste des fonctions au DEV seulement vient de l'outil d'avant publication, plus d'une liste en dur (22 ce jour-là : argent,
# sauvegardes et première minute attendent leur test humain, Cantin 22/12). Rougit si une fonction est allumée en PROD et coupée au DEV.
XDEV="$ROOT/.claude/skills/interrupteurs-publication/xdev-sans-prod.sh"
[ -f "$XDEV" ] || { echo "$NAME : $XDEV introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
# Hors des cales du lanceur : cet outil sort 1 quand la liste n'est pas vide, elles y verraient une panne du banc.
voulus="$(PATH="/usr/bin:/bin:$PATH" bash "$XDEV" "$ROOT" | tr -d '\r' | grep -E '^[A-Za-z0-9_]+$' | tr '\n' ' ' | sed 's/ $//')"
expect '[ -n "$voulus" ] && [ "$ecarts" = "$voulus" ]' "seuls les interrupteurs au DEV seulement (xdev-sans-prod.sh) diffèrent de leur variante Dev (lu : ${ecarts:-aucun})"
nb_paires=$(perl -ne 'if (/^\s(\w+) = (true|false),/) { $v{$1}=1 } END { $n=0; for $k (keys %v) { $n++ if $k !~ /Dev$/ && exists $v{$k."Dev"} } print $n }' "$F")
expect '[ "$nb_paires" -ge 210 ]' "au moins 210 paires X / XDev lues ($nb_paires)"
for x in StealSaveVictimFirst ThiefHitByAnyone ShopGlassRebuildWithInside ShopLockNoReentry ShopLikes CarryNeverLost UnboxFullInventoryGuard \
	FortuneTower PlaceOnUpperFloor DisplayBestFloor TutorialV5 TutorialV5Fix TutorialNightRescue TutorialSafe TreadmillZoneEnter \
	AdminTargetBoosts AdminPanelV5 AdminF2R AdminProdSafety NightFreezeFix NightWallClientMotion UnboxV29 HeistGreedyFix RtbfKeysFix NightWallClientSync; do
	expect "grep -qE '^\\s$x = true,' '$F'" "Features.$x = true (PROD)"
done
# Cantin 21/12 : appui du vol entre joueurs revenu de 2 s à 1 s.
expect "grep -qE '^\\sStealHoldLonger = false,' '$F' && grep -qE '^\\sStealHoldLongerDev = false,' '$F'" "StealHoldLonger coupé en PROD et au DEV (Cantin 21/12)"
expect "grep -qE '^\\s*StealGrabTime = if STEAL_HOLD_LONGER then 2\\.0 else 1\\.0,' '$SRC/shared/Config/PvP.luau'" "Config/PvP.StealGrabTime : 2 s allumé, 1 s coupé"
if [ -f "$B/l824-banc/run.sh" ]; then
	out=$(VERBOSE=1 bash "$B/l824-banc/run.sh" "$ROOT" on 2>&1)
	n=$(printf '%s\n' "$out" | grep -c "maintien trop court")
	pris=$(printf '%s\n' "$out" | grep -c "Ada : .* sur le présentoir 1 tenu par un voleur")
	expect '[ "$n" -eq 0 ] && [ "$pris" -ge 1 ]' "vrai PvPService, arbre tel quel : un vol tenu 1 s passe (refus « trop court » : $n ; objet pris : $pris)"
	n=$(printf '%s\n' "$out" | grep -c "refusé : victime dans son tuto (L-824)")
	expect '[ "$n" -ge 1 ]' "vrai PvPService, arbre tel quel : victime dans son tuto, vol refusé ($n ligne(s))"
else
	ko "banc l824 introuvable ($B/l824-banc/run.sh)"
fi

fi
# ---------------------------------------------------------------- B. avant l alignement
if [[ " $PARTIES " == *" B "* ]]; then
echo "--- B. bancs d'avant l'alignement sur une copie (seuls les interrupteurs de f0cd3ef2 remis)"
mkdir -p "$T/repo"
cp -r "$SRC" "$T/repo/src"
if [ -f "$ROOT/.git" ]; then cp "$ROOT/.git" "$T/repo/.git"; elif [ -d "$ROOT/.git" ]; then echo "gitdir: $(cygpath -m "$(cd "$ROOT/.git" && pwd)")" > "$T/repo/.git"; fi
for p in tools/ironix/commun tools/ironix/equilibrage tools/ironix/profil-lancement.pl tools/ironix/profil-lancement.exceptions.tsv \
	tools/ironix/sortie-v1-candidate.changements.tsv tools/ironix/bancs tools/clement/ouverture-v29-f27 tools/clement/colis_ouverture_v22_demo.luau tools/prod-check.luau docs/claude/notes/objets-catalogue-v2.json; do
	if [ -e "$ROOT/$p" ]; then mkdir -p "$T/repo/$(dirname "$p")" && cp -r "$ROOT/$p" "$T/repo/$p"; fi
done
if [ -d "$ROOT/docs/claude" ]; then mkdir -p "$T/repo/docs/claude" && cp "$ROOT"/docs/claude/*.md "$T/repo/docs/claude/" 2>/dev/null; fi
if ! git -C "$ROOT" show f0cd3ef2 -- src/shared/Config/Features.luau > "$T/align.patch" 2>/dev/null || [ ! -s "$T/align.patch" ]; then
	ko "commit f0cd3ef2 illisible dans $ROOT"
elif ! (cd "$T/repo" && git apply -R --unsafe-paths --directory=. "$T/align.patch" 2>"$T/apply.err" || patch -s -R -p1 < "$T/align.patch" >>"$T/apply.err" 2>&1); then
	ko "patch inverse de f0cd3ef2 refusé : $(head -2 "$T/apply.err" | tr '\n' ' ')"
else
	changed=$(diff "$F" "$T/repo/src/shared/Config/Features.luau" | grep -c '^>')
	expect '[ "$changed" -eq 210 ]' "copie : 210 lignes d'interrupteurs remises (lu $changed)"
	other=$(diff -rq "$SRC" "$T/repo/src" | grep -v "Features.luau" | wc -l)
	expect '[ "$other" -eq 0 ]' "copie : aucun autre fichier de src changé ($other)"
	for e in $LISTE; do
		id="${e%%:*}"; script="${e#*:}"
		if [ ! -f "$script" ]; then ko "$id : script introuvable ($script)"; continue; fi
		out=$(bash "$script" "$T/repo" 2>&1); rc=$?
		line=$(printf '%s\n' "$out" | tr -d '\r' | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
		c=$(printf '%s' "$line" | grep -oE "^[0-9]+"); f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "^[0-9]+")
		[ -n "${VERBOSE:-}" ] && printf '%s\n' "$out" | sed "s/^/  [$id] /"
		if [ -z "$line" ]; then
			ko "$id : arrêté avant la fin (code $rc)"; printf '%s\n' "$out" | tail -5 | sed "s/^/  [$id] /"
		elif [ "$f" = "0" ] && [ "$c" -gt 0 ]; then
			ok "$id : $line"; echo "  [$id] $line"
		else
			ko "$id : $line"; printf '%s\n' "$out" | grep "ÉCHEC" | head -8 | sed "s/^/  [$id] /"
		fi
	done
fi
fi

echo "$NAME : $checks vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]
