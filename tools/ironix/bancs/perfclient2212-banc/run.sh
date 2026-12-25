#!/usr/bin/env bash
# Banc perfclient2212 (Cantin 22/12, lot perf-client) : moins de travail chez le joueur, mêmes images.
#   vrais DisplayController, CosmeticController, HubController, ExclusiveShowcaseController, PerfLite, InventoryState, HubZone,
#   Config/Hub, joués sur un faux Roblox (faux.luau) qui compte les appels ; même scénario, interrupteurs de la copie puis coupés.
#   Aussi HubInviteGuard (audit B1) : la zone du noob n'ouvre rien un objet porté ou pendant le tuto.
#   Aussi OfflineDoubleFix (audit A5) : ×2 hors ligne acheté après 60 s, CLAIM attend le reçu, jamais bloqué pour de bon.
# Passes : on, off (les quatre interrupteurs à false dans la copie : mêmes compteurs qu'avant), puis un mutant par
# correctif (copie de src) qui doit rougir.
#   bash run.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0; failed=0
SWITCHES="ClientScanQuery|ClientRepeatLite|HubInviteGuard|OfflineDoubleFix"
src() { printf 'local %s = [==========[\n' "$1"; tr -d '\r' < "$2"; printf '\n]==========]\n'; }
passe() { # passe <copie> <on|off> [muet] -> "vérifications échecs"
	local C="$1/client/Controllers" OUT="$TMP/passe.luau" out line
	{
		printf 'local FEATURES = {'
		tr -d '\r' < "$1/shared/Config/Features.luau" | sed -nE "s/^\t(($SWITCHES)(Dev)?) = (true|false),$/ \1 = \4,/p" | tr '\n' ' '
		printf '}\nlocal EXPECT_ON = %s\n' "$([ "$2" = on ] && echo true || echo false)"
		src PERFLITE "$1/shared/PerfLite.luau"; src INVENTORY "$1/shared/InventoryState.luau"; src HUBZONE "$1/shared/HubZone.luau"
		src HUBCONFIG "$1/shared/Config/Hub.luau"; src DISPLAY "$C/DisplayController.luau"; src COSMETIC "$C/CosmeticController.luau"
		src OFFLINE "$C/OfflineController.luau"; src OFFLINECONFIG "$1/shared/Config/Offline.luau"
		src HUB "$C/HubController.luau"; src EXCLUSIVE "$C/ExclusiveShowcaseController.luau"
		tr -d '\r' < "$H/faux.luau"; tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -15 >&2; echo "0 999"; return; fi
	[ "${3:-}" = muet ] || printf '%s\n' "$out" | grep -E "ÉCHEC|mesure" >&2
	printf '%s\n' "$line" | sed -E 's/^([0-9]+) .*, ([0-9]+) .*/\1 \2/'
}
n=$(tr -d '\r' < "$ROOT/src/shared/Config/Features.luau" | grep -cE "^	($SWITCHES)(Dev)? = (true|false),$")
total=$((total + 1)); [ "$n" = 8 ] || { echo "  ÉCHEC : $n ligne(s) d'interrupteur, 8 attendues"; failed=$((failed + 1)); }
for PASS in ${PASSES:-on off}; do
	COPY="$TMP/src-$PASS"; cp -r "$ROOT/src" "$COPY"
	WANT=$([ "$PASS" = on ] && echo true || echo false)
	perl -pi -e "s/^(\\t(?:$SWITCHES)(?:Dev)?) = (?:true|false),/\$1 = $WANT,/" "$COPY/shared/Config/Features.luau"
	r=$(passe "$COPY" "$PASS"); echo "  passe $PASS : ${r% *} vérification(s), ${r#* } échec(s)"
	total=$((total + ${r% *})); failed=$((failed + ${r#* }))
done
mutant() { # mutant <nom> <contrôleur> <expression perl>
	local COPY="$TMP/src-mutant" F r avant
	rm -rf "$COPY"; cp -r "$TMP/src-on" "$COPY"; F="$COPY/client/Controllers/$2.luau"; avant=$(md5sum < "$F")
	perl -0pi -e "$3" "$F"
	total=$((total + 1))
	if [ "$avant" = "$(md5sum < "$F")" ]; then echo "  ÉCHEC mutant $1 : non appliqué"; failed=$((failed + 1)); return; fi
	r=$(passe "$COPY" on muet 2>/dev/null); r=${r#* }
	echo "  mutant $1 : $r échec(s) (attendu > 0, pas 999)"
	{ [ "$r" -gt 0 ] && [ "$r" != 999 ]; } || { echo "  ÉCHEC mutant $1 : le banc ne rougit pas"; failed=$((failed + 1)); }
}
mutant "antivol gardé quand l'inventaire change" DisplayController 's/ and text == antiTheftText//'
mutant "antivol gardé quand l'objet tenu change" DisplayController 's/ and uid == antiTheftUid//'
mutant "porteur du trail d'un autre" CosmeticController 's/if kept ~= nil then/if next(known) ~= nil then kept = select(2, next(known))/'
mutant "lumières oubliées à VISUAL EFFECTS OFF" CosmeticController 's/scan\(table\.concat\(CUT_CLASSES, ", "\)\)/scan("ParticleEmitter")/'
mutant "trails oubliés au démarrage" CosmeticController 's/scan\("ParticleEmitter"\)/scan("Trail")/'
mutant "chance périmée au retour" ExclusiveShowcaseController 's/luckAsleep = repeatLite\(\) and not readable\(\)/luckAsleep = luckAsleep or (repeatLite() and not readable())/; s/if luckAsleep and readable\(\) then/if false then/'
mutant "caisse pas trouvée" ExclusiveShowcaseController 's/scan\("#" \.\. SHOWCASE\.Model\)/scan(SHOWCASE.Model)/'
mutant "étiquette pas trouvée" HubController 's/scan\("#" \.\. Hub\.LabelBillboard\)/scan(Hub.LabelBillboard)/'
mutant "invitation ouverte un objet porté" HubController 's/return localPlayer:GetAttribute\("Carrying"\) ~= nil or /return /'
mutant "invitation en traversant la zone" HubController 's/INVITE_STAY = 1/INVITE_STAY = 0/'
mutant "deux passages courts comptés ensemble" HubController 's/mine == inviteEntry and //'
mutant "invitation ouverte pendant le tuto" HubController 's/ or \(type\(step\) == "number" and step > 0\)//'
mutant "achat tardif ignoré" OfflineController 's/not buying\(\) and not late/not buying()/'
mutant "claim libre à 60 s" OfflineController 's/if doubleFix\(\) then BUY_OPEN_MAX else BUY_OPEN_TIMEOUT/BUY_OPEN_TIMEOUT/'
mutant "bouton bloqué sans fin" OfflineController 's/BUY_OPEN_MAX = 180/BUY_OPEN_MAX = 1e9/'
echo "banc perfclient2212 (téléphone, travail répété du client) : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
