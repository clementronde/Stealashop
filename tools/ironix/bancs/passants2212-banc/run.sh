#!/usr/bin/env bash
# Banc passants2212 (L-1008 point 2, Cantin 22/12 ; Features.PasserbyLife2212, Config/Passerby.Life) : virages arrondis,
# vitesse par modèle, gestes à l'arrêt, regard vers la vitrine ou le joueur. Vrais PasserbyService, FarPace, NpcAvoid,
# AnimPlayer, Config, Contract ; faux Roblox du banc a590 ; circuit et vitrines de la zone 1 relevés dans le DEV le 22/12.
# Passes : allumée (modèles neufs), coupée, modèle ancien (allumé et coupé), circuit sans coin ; empreintes de balade
# comparées entre passes ; puis un mutant par règle, qui doit rougir.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
N="${NOTES:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
NAME="banc passants2212 (virages, vitesses et gestes des passants)"
if ! grep -q "PasserbyLife2212" "$ROOT/src/shared/Config/Features.luau"; then echo "$NAME SAUTÉ : pas de PasserbyLife2212"; echo "0 vérification(s), 0 échec(s)"; exit 0; fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0; failed=0
FILES="server/Services/PasserbyService.luau server/Services/Npc/NpcAvoid.luau server/Services/Npc/FarPace.luau shared/Anim/AnimPlayer.luau"
for m in DeepFreeze Features Passerby Witness; do FILES="$FILES shared/Config/$m.luau"; done
for m in Animations Find; do FILES="$FILES shared/Contract/$m.luau"; done
passe() { # passe <src> <on|off> <neuf|ancien> <rue|ligne> [muet] -> "vérifications échecs empreinte"
	local OUT="$TMP/passe-$2-$3-$4.luau" out line
	{
		echo "VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"
		echo "ON = $([ "$2" = on ] && echo true || echo false); KIND = \"$3\"; HASH = $([ "${5:-}" = muet ] && echo false || echo true); CIRCUIT = \"$4\"; SOURCES = {}"
		printf '%s\n' $FILES | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		tr -d '\r' < "$N/a590-banc/harness.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out=$(timeout 300 "$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\), empreinte [0-9]+$" | tail -1)
	if [ -z "$line" ]; then [ "${5:-}" = muet ] || printf '%s\n' "$out" | tail -15 >&2; echo "0 999 0"; return; fi
	[ "${5:-}" = muet ] || printf '%s\n' "$out" | grep -E "ÉCHEC|mesure${VERBOSE:+|ok}" >&2
	printf '%s\n' "$line" | sed -E 's/^([0-9]+) .*, ([0-9]+) .* ([0-9]+)$/\1 \2 \3/'
}
joue() { # joue <on|off> <neuf|ancien> <rue|ligne> : empreinte dans $E
	local r; r=$(passe "$ROOT/src" "$1" "$2" "$3"); set -- "$@" $r
	echo "  passe $1, modèle $2, $3 : $4 vérification(s), $5 échec(s)"
	total=$((total + $4)); failed=$((failed + $5)); E=$6
}
pareil() { # pareil <nom> <a> <b>
	total=$((total + 1))
	if [ "$2" = "$3" ] && [ "$2" != 0 ]; then echo "  $1 : même balade au pas près"; else echo "  ÉCHEC $1 : balades différentes ($2, $3)"; failed=$((failed + 1)); fi
}
joue on neuf rue
joue off neuf rue; A=$E
joue off ancien rue; pareil "coupé, modèle neuf ou ancien" "$A" "$E"
joue on ancien rue
joue on ancien ligne; A=$E
joue off ancien ligne; pareil "modèle ancien, circuit sans coin, allumé ou coupé" "$A" "$E"
mutant() { # mutant <nom> <fichier> <expression perl>
	local COPY="$TMP/src-mutant" r
	rm -rf "$COPY"; mkdir -p "$COPY"
	for f in $FILES; do mkdir -p "$COPY/$(dirname "$f")"; tr -d '\r' < "$ROOT/src/$f" > "$COPY/$f"; done
	cp "$COPY/$2" "$TMP/avant"; perl -0pi -e "$3" "$COPY/$2"
	total=$((total + 1))
	if cmp -s "$TMP/avant" "$COPY/$2"; then echo "  RATÉ mutant $1 : non appliqué"; failed=$((failed + 1)); return; fi
	r=$(passe "$COPY" on neuf rue muet 2>/dev/null); set -- "$1" $r
	if [ "$3" -gt 0 ] && [ "$3" != 999 ]; then echo "  mutant $1 : rougit ($3)"; else echo "  RATÉ mutant $1 : le banc ne rougit pas ($3)"; failed=$((failed + 1)); fi
}
P=server/Services/PasserbyService.luau
mutant "virage sec" $P 's/if ahead and n\.pathStep == sense then/if false then/'
mutant "virage vers l'extérieur" $P 's/corner - along \* \(cut \* \(1 - t\) \* \(1 - t\)\) \+/corner + along * (cut * (1 - t) * (1 - t)) +/'
mutant "virage trop large" shared/Config/Passerby.luau 's/TurnCut = 6,/TurnCut = 30,/'
mutant "virage à travers un panneau" $P 's/return ok and clear/return true/'
mutant "témoin pris pour un mur" $P 's/if part\.Anchored then/if true then/'
mutant "vitesse du modèle ignorée" $P 's/ownSpeed = ownSpeedOf\(model, SPEED_ATTRIBUTE, Passerby\.WalkSpeed\)/ownSpeed = Passerby.WalkSpeed/'
mutant "vitesse d'animation ignorée" $P 's/ownAnimSpeed = ownSpeedOf\(model, ANIM_SPEED_ATTRIBUTE, Passerby\.WalkAnimSpeed\)/ownAnimSpeed = Passerby.WalkAnimSpeed/'
mutant "vitesse sans borne" $P 's/return math\.clamp\(value, Passerby\.Life\.OwnSpeedMin, Passerby\.Life\.OwnSpeedMax\)/return value/'
mutant "attribut illisible accepté" $P 's/ or value ~= value then/ then/'
mutant "aucun geste" $P 's/if lifeOn and #n\.gestures > 0 then/if false then/'
mutant "geste écourté" $P 's/n\.pauseUntil = math\.max\(n\.pauseUntil, now \+ life\.GestureMin\)//'
mutant "geste jamais arrêté" $P 's/\tn\.anims:Stop\(gesture\)\n//'
mutant "téléphone toujours visible" $P 's/if shown then 0 else 1/0/'
mutant "téléphone jamais visible" $P 's/if shown then 0 else 1/1/'
mutant "pas tourné vers sa cible" $P 's/\t\tturnToward\(n, target, now\)\n\tend\nend\n\n-- Il s/\tend\nend\n\n-- Il s/'
mutant "vitrine la plus loin" $P 's/if distance <= best then\n\t\t\tfound, best/if distance <= within and (found == nil or distance > best) then\n\t\t\tfound, best/'
mutant "salut sans joueur proche" shared/Config/Passerby.luau 's/WaveDistance = 15,/WaveDistance = 1500,/'
mutant "geste gardé après un coup" $P 's/(un coup ne le dérange pas\n\tend\n)\tstopGesture\(n\)\n/$1/'
mutant "geste gardé pendant la fuite" $P 's/\tstopGesture\(n\)\n(\tn\.curve = nil\n)/$1/'
mutant "geste gardé la nuit" $P 's/\t\t\tstopGesture\(n\)\n(\t\t\tn\.turning = false)/$1/'
mutant "coupure en jeu sans effet sur le geste" $P 's/(n\.walkSpeed = baseSpeed\(n\)\n)\tstopGesture\(n\)\n/$1/'
echo "$NAME : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
