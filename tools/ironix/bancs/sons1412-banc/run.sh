#!/usr/bin/env bash
# Banc sons1412 (L-887, règle 2 de SON-009 : le $/s qui rentre tout seul est silencieux). Même faux Roblox et mêmes
# sources que le banc l816 (plaques), trois passes :
#   on    Features.PassiveIncomeSilent et PassiveIncomeSilentDev allumés : l'encaissement automatique ne joue aucun son ;
#         plaque touchée, écran des gains hors ligne et hausse sans CashCollectedAuto gardent leur son ;
#   off   les deux coupés : l'encaissement automatique joue Cash_Collect une fois, comme avant ;
#   fly   allumés, avec UiMotion.CashFly.Enabled = true (case qui vole, son d'arrivée) : même résultat.
# Règles 1 (« Hey ! ») et 3 (portée du ronflement) : rien dans src ne joue de voix au repérage ni de ronflement (voir le
# rapport) ; le banc contrôle seulement que le son de détection reste non vocal (Config/Guards.Readable).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
N="$H/../notes"
A422="$N/a422-banc"
B60="$N/a62-banc/autres-bancs/a60-banc"
A75="$N/a75-banc"
A80="$N/a80-banc"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
sources() {
	(cd "$SRC" && find "$@" -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0; failed=0
for PASS in on off fly; do
	COPY="$TMP/src-$PASS"
	cp -r "$SRC" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	if [ "$PASS" = "off" ]; then V=false; else V=true; fi
	perl -pi -e "s/^(\\t)(PassiveIncomeSilent|PassiveIncomeSilentDev) = (true|false),/\${1}\${2} = $V,/" "$F"
	if [ "$(grep -cE "^	(PassiveIncomeSilent|PassiveIncomeSilentDev) = $V," "$F")" != "2" ]; then echo "  $PASS : interrupteurs pas posés"; failed=$((failed + 1)); continue; fi
	if [ "$PASS" = "fly" ]; then
		M="$COPY/shared/Config/UiMotion.luau"
		perl -0pi -e 's/(true remet la case\.\r?\n\t\t)Enabled = false,/${1}Enabled = true,/' "$M"
		if [ "$(grep -c "true remet la case" "$M")" != "1" ] || ! grep -A1 "true remet la case" "$M" | tr -d '\r' | grep -q "Enabled = true,"; then echo "  $PASS : CashFly.Enabled pas posé"; failed=$((failed + 1)); continue; fi
	fi
	SRC="$COPY"
	OUT="$TMP/sons1412.$PASS.luau"
	{
		printf 'SONS_PASS = "%s"\n' "$PASS"
		cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau" "$A75/ext-a75.luau" "$A80/ext-a80.luau" "$A422/ext-a401.luau"
		sources shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/GainController.luau client/Controllers/UiFeelController.luau client/Controllers/NotifyController.luau client/Controllers/VfxController.luau client/Controllers/CollectFeelController.luau
		cat "$A422/pre-a401.luau" "$B60/setup.luau" "$B60/setup-a60.luau" "$A75/setup-a75.luau"
		echo 'PROPS.TextLabel.TextXAlignment = "Enum.TextXAlignment.Center" -- le « +$X » de l encaissement automatique lit l alignement du compteur (comme le banc a215)'
		sed -n '/^SOURCES\["stub\/ShelfBoxController"\]/,/^local cash = el/p' "$A422/tests.contact.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	perl -pi -e 's/speed = self\.PlaybackSpeed \}/speed = self.PlaybackSpeed, sound = self }/' "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | sed "s/^/[$PASS] /" || true; fi
	line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "  $PASS : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c)); failed=$((failed + f))
done
echo "banc sons1412 (sons : le plus-dollar-par-seconde silencieux) : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
