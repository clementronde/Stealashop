#!/usr/bin/env bash
# Banc tutoaudit (audit 13/12, T2 et T5 ; Features.TutorialStep7Guide, TutorialStoreClosedSkip) : harnais a28/botshop
# (hors dépôt, comme botshop-banc) en configuration PROD du tuto (v3, auras retirées, sans bot), deux passes :
# interrupteurs coupés (comme avant) puis allumés (corrigé). Attentes écrites à la main dans tests.luau.
# Usage : bash run.sh <racine du dépôt>
set -u
H="$(cd "$(dirname "$0")" && pwd)"
N=/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
A121="$N/a121-banc"
A28="$N/a169-banc/autres-bancs/a28"
A124="$N/a124-banc"
LUAU="$HOME/.rokit/bin/luau.exe"
FILES="shared server/Services/TutorialService.luau client/Controllers/TutorialController.luau"
TOTAL=0
FAILS=0
for ON in false true; do
	OUT="$(mktemp -d)/tutoaudit.luau"
	flip() {
		if grep -q "^	$1 = $2,\$" "$OUT"; then sed -i "s/^\t$1 = $2,\$/\t$1 = $3,/" "$OUT"; fi
	}
	{
		echo "AUDIT_ON = $ON"
		cat "$A28/stubs.luau" "$A28/ext.luau" "$A28/ext28.luau"
		(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		awk -v bot="$A121/bot.luau" -v extra="$A124/bot-extra.luau" '/^print\("== A\. Config\/Tutorial"\)/ { exit } /^-+ démarrage/ { while ((getline line < bot) > 0) print line; while ((getline line < extra) > 0) print line } { print }' "$A28/tests.luau"
		cat "$H/tests.luau"
	} > "$OUT"
	flip BotShop true false
	flip TutorialV3 false true
	flip WeaponsV2 false true
	flip AurasRemoved false true
	flip TutorialSkipInStudio true false
	flip StoreNoLateEntry false true
	flip StoreStealth false true
	# 23/12 : les paliers v4 à v7 et le cadeau tôt sont allumés partout depuis le 17/12 (f0cd3ef2, Cantin : « je ne veux plus aucune
	# différence entre dev et prod ») : coupés ici, ce banc prouve T2 et T5 sur le tuto v3. Un nom absent est une erreur.
	for f in TutorialV4 TutorialTrain5 TutorialBatLater TutorialSpawnSafe TutorialBatOutro TutorialNoSkip TutorialSecondBoxLuck TutorialV5 TutorialV5Fix TutorialV7 TutorialGiftMessage TutorialGiftEarly TutorialDirectRoll TutorialSpawnCamera; do
		grep -qE "^	$f = (true|false)," "$OUT" || { echo "banc tutoaudit : interrupteur $f introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
		flip $f true false
	done
	for f in TutorialStep7Guide TutorialStoreClosedSkip; do
		sed -i "s/^\t$f = [a-z]*,\$/\t$f = $ON,/" "$OUT"
		grep -q "^	$f = $ON,\$" "$OUT" || { echo "banc tutoaudit : $f pas posé : 0 vérification(s), 1 échec(s)"; exit 1; }
	done
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	rm -rf "$(dirname "$OUT")"
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|rror" || true; fi
	line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc tutoaudit : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	TOTAL=$((TOTAL + c))
	FAILS=$((FAILS + f))
done
echo "banc tutoaudit : $TOTAL vérification(s), $FAILS échec(s)"
exit $((FAILS > 0))
