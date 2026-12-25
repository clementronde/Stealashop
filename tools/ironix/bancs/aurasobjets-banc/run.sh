#!/usr/bin/env bash
# Banc aurasobjets (L-1054, 25/12 ; Features.ObjectAuras) : aura propre à un objet exposé (tests.luau), puis un mutant par règle, chacun doit
# rougir. Monde de ../convoite-banc/feu.luau (faux Roblox à CFrame complètes), pris jusqu'à ses scénarios.
#   bash run.sh [racine du dépôt]   VERBOSE=1 : lignes ok   MUTANTS=0 : sans les mutants
set -u
H="$(cd "$(dirname "$0")" && pwd)"; ROOT="${1:-$(git -C "$H" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"; T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
C=client/Controllers/ObjectAuraController.luau; K=shared/Config/ObjectAuras.luau
if [ ! -f "$ROOT/src/$C" ]; then echo "banc aurasobjets : SAUTÉ (arbre d'avant L-1054), 0 vérification(s), 0 échec(s)"; exit 0; fi
tr -d '\r' < "$H/../convoite-banc/feu.luau" | sed '/^-- Scénarios/,$d' | sed 's/^local function couleur(nom)/local couleur\ncouleur = function(nom)/; s/Color3 = { fromRGB = couleur, fromHex = couleur, new = couleur }/Color3 = { fromRGB = function(...) return couleur(...) end, fromHex = function(...) return couleur(...) end, new = function(...) return couleur(...) end }, Instance = { new = function(c) return cree(c, c) end }, os = { clock = function() return horloge end }/' > "$T/monde.luau"
jouer() { # <nom> [fichier muté] [source mutée]
	{
		echo "VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false); SOURCES = { actuel = {} }"
		for f in $C $K shared/RarityHalo.luau shared/Config/{Settings,Music,DeepFreeze}.luau; do
			printf 'SOURCES.actuel["%s"] = [==========[\n' "$f"; if [ "${2:-}" = "$f" ]; then cat "$3"; else tr -d '\r' < "$ROOT/src/$f"; fi; printf '\n]==========]\n'
		done
		cat "$T/monde.luau"; tr -d '\r' < "$H/tests.luau"
	} > "$T/$1.luau"
	timeout 120 "$LUAU" "$(cygpath -w "$T/$1.luau")" > "$T/$1.out" 2>&1
}
jouer base; [ "${VERBOSE:-}" = 1 ] && cat "$T/base.out" || grep ÉCHEC "$T/base.out"
ligne=$(grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$T/base.out" | tail -1)
if [ -z "$ligne" ]; then tail -12 "$T/base.out"; echo "banc aurasobjets : arrêté avant la fin, 0 vérification(s), 1 échec(s)"; exit 1; fi
n=${ligne%% *}; e=$(echo "$ligne" | sed -E 's/.*, ([0-9]+) .*/\1/')
mutant() { # <nom> <fichier> <perl>
	(
		tr -d '\r' < "$ROOT/src/$2" > "$T/$1.avant"; perl -0pe "$3" "$T/$1.avant" > "$T/$1.src"
		if cmp -s "$T/$1.avant" "$T/$1.src"; then echo "  ÉCHEC mutant $1 : pas posé"; exit; fi
		jouer "$1" "$2" "$T/$1.src"
		if grep -q "^ÉCHEC" "$T/$1.out" && grep -qE "^[0-9]+ vérification" "$T/$1.out"; then echo "  mutant $1 : rouge, $(grep -m1 "^ÉCHEC" "$T/$1.out" | cut -c1-120)"; else echo "  ÉCHEC mutant $1 : pas vu ($(tail -1 "$T/$1.out" | cut -c1-150))"; fi
	) > "$T/$1.verdict" &
	while [ "$(jobs -rp | wc -l)" -ge 4 ]; do wait -n; done
}
if [ "${MUTANTS:-1}" != 0 ]; then
	mutant echelle $C 's/copy:ScaleTo\(copy:GetScale\(\) \* scale\)/local _ = scale/'
	mutant marge $C 's/halo\.Size\.Y - 2 \* RarityHalo\.DisplayMargin/halo.Size.Y/'
	mutant pivot $C 's/CFrame\.Angles\(0, yawAt\(place \* TURN \/ 4\), 0\):Inverse\(\) \* //'
	mutant demitour $C 's/ \* piece\.import/ * CFrame.identity/'
	mutant signe $C 's/targets\[rider\.on\] \* rider\.offset/base * aura.rests[rider.index]/'
	mutant fige $C 's/\t\taura\.frozen = now\n/\t\taura.frozen = nil\n/'
	mutant reprise $C 's/aura\.start \+= now - \(aura\.frozen or now\)/aura.start += 0/'
	mutant debit $K 's/FarRate = 0\.5/FarRate = 1/'
	mutant loin $K 's/ObjectAuras\.Far = 90/ObjectAuras.Far = 900/'
	mutant marges $K 's/ObjectAuras\.Margin = 3/ObjectAuras.Margin = 0/'
	mutant mutation $C 's/and aura\.mutated then/and false then/'
	mutant lumieremutee $C 's/aura\.near and not aura\.mutated and/aura.near and/'
	mutant reglage $C 's/ and not Settings\.VfxReduced\(Players\.LocalPlayer\)//'
	mutant interrupteur $C 's/ and ObjectAuras\.On\(\)//'
	mutant douze $K 's/MaxAuras = 12/MaxAuras = 15/'
	mutant six $K 's/MaxLights = 6/MaxLights = 7/'
	mutant gerbe $C 's/t % EYE\.Period < EYE\.Rise/t % EYE.Period < EYE.Hold/'
	mutant dedans $C 's/aura\.copy\.Parent = folder/aura.copy.Parent = folder; aura.copy:Clone().Parent = entry.model/'
	mutant etincelles $K 's/if not ObjectAuras\.On\(\) or/if/'
	mutant reste $C 's/\taura\.copy:Destroy\(\)/\tlocal _ = aura/; s/\t\taura\.copy:Destroy\(\)/\t\tlocal _ = aura/'
	wait; cat "$T"/*.verdict; n=$((n + $(ls "$T"/*.verdict | wc -l))); e=$((e + $(cat "$T"/*.verdict | grep -c "^  ÉCHEC")))
fi
echo "banc aurasobjets (auras propres à un objet) : $n vérification(s), $e échec(s)"; exit $((e > 0))
