#!/usr/bin/env bash
# Banc menage2212 (22/12, lot menage-2212) : trois interrupteurs ou événements passés au crible, sur le vrai code.
#   nuit       NightRefillSpread : vrai StoreHeistService, 12 magasins. Trace complète (images de remplissage, raretés, annonces de
#              nuit et d'aube, sortie, envois) comparée ligne à ligne entre « off » (fichier), « on » (interrupteur allumé) et
#              « retire » (correctif-refillspread.pl appliqué) ; mutant : NightFreezeFix n'écrase plus le délai, la trace doit différer.
#   evenement  POTION RAIN : vrais Config/LiveEvents, Config/Potions, AdminLists, EventService ; potions coupées, puis allumées ;
#              mutant : le format posé sans condition.
#   vitrine    RobuxShopPreview : vrai RobuxShopController ; voir tests.vitrine.luau.
#   bash run.sh [racine du dépôt] [parties…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
PARTS="${*:-nuit evenement vitrine}"
LABEL="banc menage2212 (interrupteurs morts, POTION RAIN)"
if [ -n "${GARDER:-}" ]; then T="$GARDER"; mkdir -p "$T"; else T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT; fi
checks=0; fails=0
sources() {
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
verdict() { # verdict <vrai|faux> <texte>
	checks=$((checks + 1))
	if [ "$1" = vrai ]; then echo "  ok $2"; else echo "  ÉCHEC $2"; fails=$((fails + 1)); fi
}
lancer() { # lancer <nom> : joue $T/<nom>.luau, sortie dans $T/<nom>.txt, compte ses contrôles (sauf <nom> commençant par mut)
	local out line c f
	"$LUAU" "$(cygpath -w "$T/$1.luau")" > "$T/$1.txt" 2>&1
	[ "${VERBOSE:-}" = 1 ] && grep -v "^TRACE" "$T/$1.txt"
	line=$(grep -E "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)" "$T/$1.txt" | tail -1)
	if [ -z "$line" ]; then
		tail -15 "$T/$1.txt"; echo "  $1 : arrêté avant la fin"; fails=$((fails + 1)); return 1
	fi
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	F_LAST="$f"
	case "$1" in *mut*) return 0 ;; esac
	grep -E "ÉCHEC|ERREUR" "$T/$1.txt"
	echo "  $1 : $c contrôles, $f raté(s)"
	checks=$((checks + c)); fails=$((fails + f))
}

partie_nuit() {
	local base="$NOTES/a66-banc/autres-bancs/a30-banc" v
	if ! grep -q "NightRefillSpread = " "$SRC/shared/Config/Features.luau"; then
		echo "  nuit : SAUTÉ, NightRefillSpread déjà retiré"; return
	fi
	{
		cat "$base/stubs.luau" "$base/../stub-anticheat.luau"
		sources "$SRC" "shared server/Services/BatService.luau server/Services/CarryService.luau server/Services/GuardService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/StatsService.luau server/Services/TruckEventService.luau client/Controllers/BatController.luau client/Controllers/HitController.luau client/Controllers/TruckController.luau"
		cat "$base/setup.luau" "$NOTES/a103-banc/head.luau"
		tr -d '\r' < "$H/tests.nuit.luau"
	} > "$T/nuit.base"
	# Un réglage du banc, le même dans toutes les variantes : l ordre des magasins (table indexée par instance, tirée au sort à
	# chaque processus) fixé par leur nom, sinon deux traces ne se comparent pas.
	sed -i -e "s/for _, store in stores do/for _, store in ORDRE(stores) do/" "$T/nuit.base"
	[ "$(grep -c "in ORDRE(stores) do" "$T/nuit.base")" -ge 4 ] || verdict faux "nuit : réglage du banc non posé"
	{ echo 'VARIANTE = "off"'; cat "$T/nuit.base"; } > "$T/nuit-off.luau"
	{ echo 'VARIANTE = "on"'; sed 's/^\tNightRefillSpread = false,/\tNightRefillSpread = true,/' "$T/nuit.base"; } > "$T/nuit-on.luau"
	{ echo 'VARIANTE = "retire"'; perl "$H/correctif-refillspread.pl" < "$T/nuit.base"; } > "$T/nuit-retire.luau" || { verdict faux "nuit : le correctif ne s'applique plus au StoreHeistService de cet arbre"; return; }
	{ echo 'VARIANTE = "mut"'; sed 's/^\t\t\tgap = fixWindow \/ #list\r\{0,1\}$/\t\t\tgap = if gap > 0 then gap else fixWindow \/ #list/' "$T/nuit-on.luau" | sed 1d; } > "$T/nuit-mut.luau"
	cmp -s "$T/nuit-on.luau" "$T/nuit-mut.luau" && verdict faux "nuit : mutant non posé"
	for v in off on retire mut; do
		lancer "nuit-$v" || return
		grep "^TRACE" "$T/nuit-$v.txt" > "$T/nuit-$v.trace"
		grep "^TRACE fenetre" "$T/nuit-$v.trace" > "$T/nuit-$v.fenetre"
	done
	echo "  traces : $(wc -l < "$T/nuit-off.trace") lignes, dont $(grep -c "lever du jour" "$T/nuit-off.trace") annonce(s) de l'aube"
	verdict "$([ "$(wc -l < "$T/nuit-off.fenetre")" -gt 80 ] && echo vrai || echo faux)" "nuit : la trace n'est pas vide"
	verdict "$(cmp -s "$T/nuit-off.fenetre" "$T/nuit-on.fenetre" && echo vrai || echo faux)" "nuit : NightFreezeFix allumé, interrupteur coupé = interrupteur allumé (6 nuits, 6 aubes, aube forcée à 1 s)"
	verdict "$(cmp -s "$T/nuit-off.trace" "$T/nuit-retire.trace" && echo vrai || echo faux)" "nuit : code retiré = code d'aujourd'hui, NightFreezeFix allumé ET coupé"
	verdict "$(cmp -s "$T/nuit-off.fenetre" "$T/nuit-mut.fenetre" && echo faux || echo vrai)" "nuit : mutant vu (NightFreezeFix n'écrase plus le délai)"
	verdict "$(cmp -s "$T/nuit-off.trace" "$T/nuit-on.trace" && echo faux || echo vrai)" "nuit : la comparaison sait voir l'interrupteur (NightFreezeFix coupé : il change bien la nuit)"
}

[ -d "$NOTES/a66-banc" ] || { echo "$LABEL : harnais des notes introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
for p in $PARTS; do
	[ -f "$H/$p.sh" ] && . "$H/$p.sh"
	"partie_$p"
done
echo "$LABEL : $checks vérification(s), $fails échec(s)"
exit $((fails > 0))
