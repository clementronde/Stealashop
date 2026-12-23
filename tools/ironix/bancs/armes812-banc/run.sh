#!/usr/bin/env bash
# Banc armes812 (L-993 : Cantin 22/12, noms de Clément 23/12) : une arme par zone de 8 à 12, présente seulement zone ouverte.
# Attendus en littéraux (ligne L-993, notes 2026-12-22_calage_zones_7_a_12.md et 2026-12-23_armes_zones_8_a_12.md) ; contrat.txt :
# les 20 lignes de la note, telles quelles. Vrais modules de src/shared, vraies fonctions de ToolService, ShopService et
# ContractChecker, dans le monde du banc zones8a12 (début de son tests.luau).
#   bash run.sh [racine du dépôt]   VERBOSE=1 ; MUTATION=<nom> : un seul mutant, sans le reste
# base.sh [racine] [révision] : zones éteintes, tout Config et le contrat comparés à une révision d'avant (à la demande).
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"; NAME="banc armes812"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
FILES="server/Services/ToolService.luau server/Services/ShopService.luau server/Services/ContractChecker.luau"

assemble() { # dossier src, fichier de sortie, true : un mutant (trois états suffisent)
	{
		echo "--!nocheck"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "MUTANT = $3"
		echo "SOURCES = {}"
		(cd "$1" && { find shared -name '*.luau' | sort; printf '%s\n' $FILES; }) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$1/$f"; printf '\n]==========]\n'
		done
		printf 'CONTRAT = [==========[\n'; tr -d '\r' < "$H/contrat.txt"; printf ']==========]\n'
		tr -d '\r' < "$H/../zones8a12-banc/tests.luau" | sed '/^-- Attendus par zone/,$d'
		tr -d '\r' < "$H/tests.luau"
	} > "$2"
}
mutate() { # nom : une faute posée sur la copie de src
	local f a b C=shared/Config
	case "$1" in
		toujours) f=$C/Tools.luau; a='if ZONE_ODDS[tool.TargetZones[1]] ~= nil then'; b='if true then' ;;
		prix) f=$C/Tools.luau; a='Price = 225e21'; b='Price = 225e18' ;;
		puissance) f=$C/Tools.luau; a='Power = 3_200_000'; b='Power = 2_300_000' ;;
		rang) f=$C/Tools.luau; a='tool.Order = #List'; b='tool.Order = tool.Order' ;;
		avant) f=$C/Tools.luau; a='Before = {}, Asset = "TOOL_AreteDePoisson"'; b='Asset = "TOOL_AreteDePoisson"' ;;
		coup) f=$C/Tools.luau; a='"Hit_Machete_DiagDown", "Hit_Khopesh_Slice"'; b='"Hit_Machete_DiagDown", "Hit_Machete_Slice"' ;;
		kit) f=$C/Zones.luau; a='Kit = { "MorningStar", "Royal" }'; b='Kit = { "GoldKhopesh", "Royal" }' ;;
		contrat) f=shared/Contract/Animations.luau; a='	{ Name = "Hit_MorningStar_Erupt_Full", Loop = false, Priority = "Action", Marker = "Impact" },
'; b='' ;;
		jambes) f=shared/Contract/Animations.luau; a='Name = "ToolIdle_FishBone", Loop = true, Priority = "Action", UpperBodyOnly = true'; b='Name = "ToolIdle_FishBone", Loop = true, Priority = "Action"' ;;
		*) echo "mutation inconnue $1"; return 1 ;;
	esac
	A="$a" R="$b" perl -0pi -e 's/\r//g; my $n = () = /\Q$ENV{A}\E/g; die "motif trouvé $n fois\n" unless $n == 1; s/\Q$ENV{A}\E/$ENV{R}/' "$T/mut/src/$f"
}
play() { "$LUAU" "$(cygpath -w "$1")" 2>&1 | tr -d '\r'; }
result() { printf '%s\n' "$1" | grep -E "^$NAME : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1; }

checks=0; fails=0
if [ -z "${MUTATION:-}" ]; then
	assemble "$ROOT/src" "$T/tout.luau" false
	out=$(play "$T/tout.luau"); line=$(result "$out")
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | head -40 || true; fi
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -15; echo "$NAME : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
	checks=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérif.*/\1/'); fails=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
fi
for m in ${MUTATION:-toujours prix puissance rang avant coup kit contrat jambes}; do
	rm -rf "$T/mut"; mkdir -p "$T/mut"; cp -r "$ROOT/src" "$T/mut/src"
	checks=$((checks + 1))
	if ! mutate "$m"; then echo "ÉCHEC mutant $m : non appliqué"; fails=$((fails + 1)); continue; fi
	assemble "$T/mut/src" "$T/mut.luau" true
	out=$(play "$T/mut.luau"); line=$(result "$out")
	if [ -n "$line" ] && ! printf '%s' "$line" | grep -q ", 0 échec"; then
		echo "  mutant $m : rouge comme attendu : $(printf '%s\n' "$out" | grep -m1 ÉCHEC)"
	else
		echo "ÉCHEC mutant $m : resté vert ou en erreur : $(printf '%s\n' "$out" | tail -1)"; fails=$((fails + 1))
	fi
done
echo "$NAME : $checks vérification(s), $fails échec(s)"
exit $((fails > 0))
