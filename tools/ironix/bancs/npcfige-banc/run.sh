#!/usr/bin/env bash
# Banc npcfige (Cantin 22/12, « fige les PNJ à plus de 300 studs » ; Features.NpcFarFreeze, Services/Npc/FarFreeze) :
#   passants  vrais PasserbyService, FarFreeze, FarPace, NpcAvoid (faux Roblox du banc a590)
#   temoins   vrais WitnessService, FarFreeze, FarPace (faux Roblox du banc a100, copie a151)
# Passes : on, off (interrupteur à false dans une copie de src : jamais figé), puis un mutant par règle qui doit rougir.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
N="${NOTES:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
NAME="banc npcfige (PNJ de la rue figés loin des joueurs)"
if [ ! -f "$ROOT/src/server/Services/Npc/FarFreeze.luau" ]; then echo "$NAME SAUTÉ : pas de FarFreeze"; echo "0 vérification(s), 0 échec(s)"; exit 0; fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0; failed=0
passe() { # passe <copie de src> <on|off> <partie> [muet] -> "vérifications échecs"
	local C="$1" OUT="$TMP/$3.luau" out line f harness
	harness="$N/a590-banc/harness.luau"
	[ "$3" = temoins ] && harness="$N/a151-banc/autres-bancs/a100/witness/harness.luau"
	{
		echo "VERBOSE = ${VERBOSE:+true}${VERBOSE:-false}" | sed 's/true1/true/'
		echo "ON = $([ "$2" = on ] && echo true || echo false); SOURCES = {}"
		(cd "$C" && find shared -name '*.luau'; echo server/Services/PasserbyService.luau; echo server/Services/WitnessService.luau; cd "$C" && find server/Services/Npc -name '*.luau') | awk -v root="$C" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		tr -d '\r' < "$harness"
		tr -d '\r' < "$H/monde.luau"
		tr -d '\r' < "$H/tests.$3.luau"
	} > "$OUT"
	out=$(timeout 300 "$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then [ "${4:-}" = muet ] || printf '%s\n' "$out" | tail -15 >&2; echo "0 999"; return; fi
	[ "${4:-}" = muet ] || printf '%s\n' "$out" | grep -E "ÉCHEC|mesure${VERBOSE:+|ok}" >&2
	printf '%s\n' "$line" | sed -E 's/^([0-9]+) .*, ([0-9]+) .*/\1 \2/'
}
for PASS in on off; do
	COPY="$TMP/src-$PASS"; cp -r "$ROOT/src" "$COPY"
	[ "$PASS" = off ] && perl -pi -e 's/^(\tNpcFarFreeze(?:Dev)?) = true,/$1 = false,/' "$COPY/shared/Config/Features.luau"
	for part in passants temoins; do
		r=$(passe "$COPY" "$PASS" "$part"); echo "  passe $PASS, $part : ${r% *} vérification(s), ${r#* } échec(s)"
		total=$((total + ${r% *})); failed=$((failed + ${r#* }))
	done
done
mutant() { # mutant <nom> <partie> <fichier> <expression perl>
	local COPY="$TMP/src-mutant" r
	rm -rf "$COPY"; cp -r "$ROOT/src" "$COPY"
	perl -0pi -e "$4" "$COPY/$3"
	total=$((total + 1))
	if cmp -s "$ROOT/src/$3" "$COPY/$3"; then echo "  ÉCHEC mutant $1 : non appliqué"; failed=$((failed + 1)); return; fi
	r=$(passe "$COPY" on "$2" muet 2>/dev/null); r=${r#* }
	echo "  mutant $1 : $r échec(s) (attendu > 0, pas 999)"
	{ [ "$r" -gt 0 ] && [ "$r" != 999 ]; } || { echo "  ÉCHEC mutant $1 : le banc ne rougit pas"; failed=$((failed + 1)); }
}
F=server/Services/Npc/FarFreeze.luau; P=server/Services/PasserbyService.luau; W=server/Services/WitnessService.luau
mutant "figé près d'un joueur" passants $F 's/<= NEAR then/< 0 then/'
mutant "figé sans attendre" passants $F 's/now - npc\.farSince < DELAY or //'
mutant "figé devant une vitrine" passants $F 's/ or atWindow\(npc\.root\.Position\)//'
mutant "physique pas arrêtée" passants $F 's/npc\.root\.Anchored = true/npc.root.Anchored = false/'
mutant "animations pas arrêtées" passants $F 's/\t\t\ttrack:Stop\(0\)//'
mutant "fondu de sortie rejoué au réveil" passants $F 's/if track\.IsPlaying then/if true then/'
mutant "réseau pas rendu au serveur" passants $F 's/npc\.root:SetNetworkOwner\(nil\)//'
mutant "marche pas relancée" passants $P 's/if n\.frozen ~= nil and FarFreeze\.Thaw\(n\) then\r?\n\t\tresetProgress\(n, now\)/if n.frozen ~= nil and FarFreeze.Thaw(n) then/'
mutant "passant figé pendant la nuit" passants $P 's/(n\.model\.Parent ~= nil then\r?\n)\t\t\twake\(n, now\)/$1/'
mutant "passant figé pendant sa fuite" passants $P 's/(local function startFlee\([^\n]*\n)\twake\(n, now\)/$1/'
mutant "témoin figé pendant une casse" temoins $W 's/(caché la nuit, ou en fuite\r?\n\tend\r?\n)\twake\(w, now\)/$1/'
mutant "témoin figé pendant son regard" temoins $W 's/FarFreeze\.Hold\(w, strolling\(w\), /FarFreeze.Hold(w, true, /'
echo "$NAME : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
