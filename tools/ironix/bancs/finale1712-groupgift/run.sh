#!/usr/bin/env bash
# Banc finale1712-groupgift (17/12, validation finale de la candidate 13955e75) : le Free Gift du groupe avec
# GroupGiftClaimCache ALLUMÉ, sur l'arbre testé tel quel (sans copie coupée). Le banc freegift ne joue pas en vert sur la
# candidate : son scénario « claim » reclique en membre juste après un refus, ce que le cache garde 10 s (attente périmée).
# Ce banc rejoue seulement son scénario « cache » (tests et attentes du banc freegift, inchangés, en littéraux) :
#   3 CLAIM refusés hors du groupe = 1 seule lecture du groupe et 3 messages « pas membre », rien donné ni noté ;
#   10 s plus tard, CLAIM refusé relu ; devenu membre, 10 s plus tard : relu, cadeau donné (GroupGift = true, chance ×2) ;
#   2e CLAIM : « already claimed », aucune lecture, rien redonné ;
# plus les contrôles des sources du banc freegift (part Gift passée aux trois calculs de la chance et à ChanceDetails).
# Le script du banc freegift est relu tel quel ; seule la liste des scénarios est réduite à « cache » dans une copie
# temporaire (contrôlé : sinon 1 échec).
# Preuve du rouge : MUTATION=<nom> sur une copie temporaire de src (mutants.sh) :
#   garde-perpetuelle : le refus gardé pour toujours (DENIED_KEEP = 1e9) : le membre n'a jamais son cadeau ;
#   deja-ignore       : la branche « déjà pris » retirée : un 2e CLAIM redonne le cadeau ;
#   cache-inerte      : la garde du cache ne retient plus rien (une lecture du groupe par clic).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
NAME="banc finale1712-groupgift"
FG="$ROOT/tools/ironix/bancs/freegift-banc/run.sh"
[ -f "$FG" ] || FG="$H/../freegift-banc/run.sh"
[ -f "$FG" ] || { echo "$NAME : banc freegift introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
F="$ROOT/src/shared/Config/Features.luau"
grep -qE "^\sGroupGiftClaimCache = true," "$F" 2>/dev/null \
	|| { echo "$NAME : GroupGiftClaimCache n'est pas à true dans l'arbre testé : 0 vérification(s), 1 échec(s)"; exit 1; }
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
FGDIR="$(cd "$(dirname "$FG")" && pwd)"
# Copie du script freegift : ME = son vrai dossier, scénarios réduits à « cache ».
sed -e "s|^ME=\"\$(cd \"\$(dirname \"\$0\")\" \&\& pwd)\"\$|ME=\"$FGDIR\"|" -e 's/^for SCEN in claim auto off cache; do$/for SCEN in cache; do/' "$FG" > "$T/freegift.sh"
grep -q "^ME=\"$FGDIR\"$" "$T/freegift.sh" && grep -q "^for SCEN in cache; do$" "$T/freegift.sh" \
	|| { echo "$NAME : copie du banc freegift : forme changée (ME ou liste des scénarios) : 0 vérification(s), 1 échec(s)"; exit 1; }
RUNROOT="$ROOT"
if [ -n "${MUTATION:-}" ]; then
	mkdir -p "$T/repo"
	cp -r "$ROOT/src" "$T/repo/src"
	RUNROOT="$T/repo"
	G="$T/repo/src/server/Services/GroupGiftService.luau"
	case "$MUTATION" in
		garde-perpetuelle) from='local DENIED_KEEP = 10'; to='local DENIED_KEEP = 1e9 -- MUTATION' ;;
		deja-ignore) from='	if data.GroupGift == true then'; to='	if false then -- MUTATION' ;;
		cache-inerte) from='LiveFeatures.On(CACHE_SWITCH) then'; to='LiveFeatures.On(CACHE_SWITCH) and false then -- MUTATION' ;;
		*) echo "$NAME : mutation inconnue $MUTATION : 0 vérification(s), 1 échec(s)"; exit 1 ;;
	esac
	FROM="$from" TO="$to" perl -0pi -e 'my $n = () = /\Q$ENV{FROM}\E/g; die "motif trouvé $n fois\n" unless $n == 1; s/\Q$ENV{FROM}\E/$ENV{TO}/' "$G" \
		|| { echo "$NAME : mutation $MUTATION non appliquée : 0 vérification(s), 1 échec(s)"; exit 1; }
fi
out=$(bash "$T/freegift.sh" "$RUNROOT" 2>&1)
code=$?
line=$(printf '%s\n' "$out" | grep -E ": [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ] || ! printf '%s\n' "$out" | grep -qE "^  freegift-cache : [0-9]+ contrôles, [0-9]+ raté\(s\)$"; then
	printf '%s\n' "$out" | tail -20
	echo "$NAME : arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
printf '%s\n' "$out" | grep -vE ": [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
echo "$NAME : $c vérification(s), $f échec(s)${MUTATION:+ (mutation : $MUTATION)}"
exit $(( f > 0 || code != 0 ))
