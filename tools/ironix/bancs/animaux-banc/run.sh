#!/usr/bin/env bash
# Banc animaux (L-1018, 23/12) : objets articulés (Motor6D) exposés, portés, tenus, lâchés, rangés, volés, et leur boucle.
# VRAIS DisplayService, CarryService, HeldItemService, PvPService, DataService (faux Roblox de ../ancienprofil-banc/monde.luau, avec
# une vraie géométrie pour les objets), puis VRAIS ItemIdleController et ItemLoopController sur les modèles que ces services ont
# construits. Objet ordinaire : l'arbre obtenu est comparé, propriété par propriété, à celui du même code sans Shared/ItemJoints
# (défaut) ou à une vraie révision (BASE=<rev>). Puis un mutant par règle, chacun DOIT rougir sur la vérification nommée.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok      MUTANTS=0 : sans les mutants      BASE=<rev git>
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$H/../../../..}"; ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
ROOT="$(cd "$ROOT" && pwd)" || exit 1
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc animaux"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
w() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
total=0; fails=0
rate() { echo "$1"; total=$((total + 1)); fails=$((fails + 1)); }
fin() { echo "$NAME : $total vérification(s), $fails échec(s)"; [ "$fails" -eq 0 ]; exit $?; }
if [ ! -f "$ROOT/src/shared/ItemJoints.luau" ]; then rate "ÉCHEC : Shared/ItemJoints absent (arbre d'avant L-1018)"; fin; fi

sources() { # $1 = dossier qui contient src, $2 = clé de SOURCES
	( cd "$1/src" && { find shared server -name '*.luau' | grep -v legacy | sort; echo client/Controllers/ItemIdleController.luau; echo client/Controllers/ItemLoopController.luau; } ) | awk -v root="$1/src" -v cle="$2" 'BEGIN { printf "SOURCES[\"%s\"] = {}\n", cle } { f = $0; k = f; sub(/^server\//, "", k); p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"][\"%s\"] = [==========[\n%s\n]==========]\n", cle, k, c }'
}
{ echo "SOURCES = {}"; sources "$ROOT" actuel; } > "$T/src.luau"
if [ -n "${BASE:-}" ]; then
	mkdir "$T/base"; ( cd "$ROOT" && git archive "$BASE" src ) | tar -x -C "$T/base" || { rate "ÉCHEC : révision $BASE introuvable"; fin; }
	sources "$T/base" base >> "$T/src.luau"
else
	echo 'SOURCES.base = table.clone(SOURCES.actuel); SOURCES.base["shared/ItemJoints.luau"] = nil' >> "$T/src.luau"
fi
tr -d '\r' < "$H/../ancienprofil-banc/monde.luau" > "$T/monde.luau"

jouer() { # $1 = remplacement de source (mutant)
	local f="$T/run.luau"
	{
		echo "VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false); BAVARD = false"
		cat "$T/src.luau"
		if [ -n "${1:-}" ]; then cat "$1"; fi
		cat "$T/monde.luau"; tr -d '\r' < "$H/tests.luau"
	} > "$f"
	timeout 300 "$LUAU" "$(w "$f")" 2>&1
}
out=$(jouer "")
cf=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1 | sed -E 's/^([0-9]+) .*, ([0-9]+) .*/\1 \2/')
if [ -z "$cf" ]; then printf '%s\n' "$out" | tail -25 | cut -c1-400; rate "$NAME : arrêté avant la fin (erreur ci-dessus)"; fin; fi
if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep "ÉCHEC" || true; fi
total=$((total + ${cf% *})); fails=$((fails + ${cf#* }))
if [ "${cf% *}" -lt 60 ]; then rate "ÉCHEC : ${cf% *} vérifications, au moins 60 attendues"; fi

mutant() { # $1 = nom, $2 = fichier sous src, $3 = programme perl, $4 = vérification qui doit rougir
	local out key="${2#server/}"
	tr -d '\r' < "$ROOT/src/$2" > "$T/m0.luau"; perl -0pe "$3" < "$T/m0.luau" > "$T/m1.luau"
	total=$((total + 1))
	if cmp -s "$T/m0.luau" "$T/m1.luau"; then echo "  mutant $1 : NON APPLIQUÉ"; fails=$((fails + 1)); return; fi
	{ printf 'SOURCES["actuel"]["%s"] = [==========[\n' "$key"; cat "$T/m1.luau"; printf '\n]==========]\n'; } > "$T/m.luau"
	out=$(jouer "$T/m.luau")
	if printf '%s\n' "$out" | grep "^ÉCHEC" | grep -qF -- "$4"; then
		echo "  mutant $1 : rouge comme attendu ($4)"
	else
		echo "  mutant $1 : PAS ROUGE sur « $4 »"; printf '%s\n' "$out" | tail -4 | cut -c1-300; fails=$((fails + 1))
	fi
}
if [ "${MUTANTS:-1}" != 0 ]; then
	DS=server/Services/DisplayService.luau; CS=server/Services/CarryService.luau; HS=server/Services/HeldItemService.luau
	IJ=shared/ItemJoints.luau; II=client/Controllers/ItemIdleController.luau; IL=client/Controllers/ItemLoopController.luau
	mutant expose-tout-ancre $DS 's/if driven ~= nil and driven\[part\] ~= nil then/if false then/' "exposé : Body libre"
	mutant expose-collision $DS 's/\n\t\t\t\tpart\.CanQuery = false\n/\n/' "exposé : pièces sans collision, contact, requête ni masse"
	mutant porte-tout-soude $CS 's/ and \(driven == nil or driven\[descendant\] == nil\)//' "porté : Head libre"
	mutant porte-par-le-corps $CS 's/if root ~= nil and driven ~= nil and driven\[anchor\] ~= nil then/if false then/' "porté : tenu par Root"
	mutant tenu-tout-soude $HS 's/if driven == nil or driven\[part\] == nil then/if true then/' "tenu : Leg libre"
	mutant orpheline-lachee $IJ 's/return places\nend/for _, d in model:GetDescendants() do if d:IsA("BasePart") and d ~= root then places[d] = places[d] or CFrame.identity end end\n\treturn places\nend/' "exposé : pièce reliée à rien ancrée"
	mutant sens-du-joint $IJ 's/link\(d\.Part1, d\.Part0, offset:Inverse\(\)\)/link(d.Part1, d.Part0, offset)/' "repos : Tail"
	mutant copie-figee $II 's/ItemJoints\.Driven\(model, true\)/ItemJoints.Driven(model)/' "copie figée du socle : toutes ses pièces suivent"
	mutant deplace-tout $II 's/\n\t\t\tif place then\n\t\t\t\tcontinue[^\n]*\n\t\t\tend//' "flottement : seul Root est écrit"
	mutant pose-du-moment $II 's/local rest = if place and root then root\.CFrame \* place else part\.CFrame/local rest = part.CFrame/' "flottement : hauteur sans la pose de la boucle"
	mutant sans-plafond $IL 's/math\.min\(#found, ItemIdle\.JointedMaxPlaying\)/#found/' "boucle : 12 animaux au plus"
	mutant plafond-pour-tous $IL 's/if entry\.jointed then chosen\[model\] == true else/if true then chosen[model] == true else/' "boucle : objets ordinaires tous animés"
	mutant pas-les-proches $IL 's/a\.distance < b\.distance/a.distance > b.distance/' "boucle : les plus proches"
fi
fin
