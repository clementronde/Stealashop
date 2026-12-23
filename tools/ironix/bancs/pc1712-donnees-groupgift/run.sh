#!/usr/bin/env bash
# Banc pc1712-donnees-groupgift (T-798, Cantin 17/12 tard : parcours vérifié par Claude ; GroupGiftItem, GroupGiftClaim,
# GroupGiftClaimCache allumés, comme le DEV et la PROD d'aujourd'hui). Le banc l860 rejoue « pas membre, puis membre » en
# recliquant 1 s après le refus : avec GroupGiftClaimCache (refus gardé 10 s), il rougit sur une attente périmée (le jeu
# donne bien l'objet ensuite, voir son journal) ; finale1712-groupgift attend encore la chance ×2 d'avant L-860.
# Ici : les vrais tests du banc l860 (lus sur place, jamais modifiés ; seule la passe « on »), avec, dans une copie
# temporaire, le geste de la fiche : JOIN, puis un CLAIM trop tôt (refus gardé, rien donné), puis 10 s, puis CLAIM :
# Golden Reindeer une seule fois, « Rare Item: Golden Reindeer », 2e CLAIM et reconnexion sans effet, inventaire plein.
# Garde du cache dans la source contrôlée (DENIED_KEEP = 10). Le vrai groupe Roblox (GroupService:GetGroupsAsync juste
# après un JOIN réel) et la fenêtre de favori de Roblox ne se simulent pas : faux GroupService du banc j2j7.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
B="$ROOT/tools/ironix/bancs"
NAME="banc pc1712-donnees-groupgift"
for f in "$B/l860-banc/run.sh" "$B/l860-banc/tests.luau" "$B/j2j7-banc/groupstub.luau"; do
	[ -f "$f" ] || { echo "$NAME : $f absent : 0 vérification(s), 1 échec(s)"; exit 1; }
done
grep -q "^local DENIED_KEEP = 10$" <(tr -d '\r' < "$ROOT/src/server/Services/GroupGiftService.luau") || { echo "$NAME : DENIED_KEEP n'est plus 10 s (GroupGiftService) : attente à revoir : 0 vérification(s), 1 échec(s)"; exit 1; }
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/bancs"
cp -r "$B/l860-banc" "$B/j2j7-banc" "$T/bancs/"
# Seule la passe « on » ; geste de la fiche inséré après « GROUP_MEMBERS[4001] = true ».
# 23/12 : l860 coupe GroupGiftClaimCache depuis fe801429 ; ici le cache reste allumé, comme dans le jeu (c'est le geste de la fiche).
perl -0pi -e 's/for SCEN in on avantp3 off; do/for SCEN in on; do/ or exit 7; s/CUT="GroupGiftClaimCache"; /CUT=""; / or exit 7' "$T/bancs/l860-banc/run.sh" \
	|| { echo "$NAME : passes du banc l860 changées : 0 vérification(s), 1 échec(s)"; exit 1; }
tr -d '\r' < "$B/l860-banc/tests.luau" | perl -0pe '
	my $inj = "\t\t-- pc1712 (T-798) : JOIN fait, CLAIM trop tôt : refus gardé 10 s (GroupGiftClaimCache), rien donné\n"
		. "\t\tclaim(p)\n"
		. "\t\tcheck(#notifies(p, NOT_MEMBER) == 2 and itemCount(p, ITEM) == 0 and dataOf(p).GroupGift ~= true, \"T798 CLAIM 1 s après le JOIN : même refus, rien donné ni noté\")\n"
		. "\t\tadvance(10) -- la fiche : « JOIN, attendre 10 s, CLAIM »\n";
	my $n = s/(\t\tGROUP_MEMBERS\[4001\] = true\n)/$1$inj/;
	die "repère GROUP_MEMBERS[4001] absent\n" unless $n == 1;
' > "$T/bancs/l860-banc/tests.luau" || { echo "$NAME : tests du banc l860 changés : 0 vérification(s), 1 échec(s)"; exit 1; }
out=$(VERBOSE="${VERBOSE:-}" bash "$T/bancs/l860-banc/run.sh" "$ROOT" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^  l860-on : [0-9]+ contrôles, [0-9]+ raté\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -20
	echo "$NAME : arrêté avant la fin : 0 vérification(s), 1 échec(s)"
	exit 1
fi
c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) contrôles.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) raté.*/\1/')
echo "$NAME : $c vérification(s), $f échec(s)"
[ "$c" -gt 0 ] || exit 1
exit $((f > 0))
