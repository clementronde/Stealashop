#!/usr/bin/env bash
# Banc mobileperf (Cantin 18/12, Features.MobilePerfLite / …Dev, Shared/PerfLite) :
#   calcul   vrai PerfLite.On / PerfLite.Hidden (faux LiveFeatures lisant la copie de Features) : hors champ = en pause si
#            allumé, dans le champ = animé, retour dans le champ = reprise ; coupé = jamais en pause ;
#   forme    Potion, TreadmillFx (tapis au repos), ExclusiveShowcase sautent leur pose par PerfLite.OffScreen ;
#            GuardSeenEdge lit la liste tenue par signaux seulement si PerfLite.On(), sinon GetTagged comme avant.
# Passes : on, off (interrupteurs à false), mutant (Hidden neutralisé dans la copie : le banc doit rougir).
# Entrée du lanceur : "mobileperf:$REPO/tools/ironix/bancs/mobileperf-banc/run.sh:$REPO"
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0; failed=0
check() { total=$((total + 1)); if [ "$1" != "0" ]; then echo "  ÉCHEC $2"; failed=$((failed + 1)); fi; }
calc() { # calc <copie> <on true/false> -> nombre d'échecs
	local C="$1" OUT="$TMP/t.luau" v vd
	v=$(tr -d '\r' < "$C/shared/Config/Features.luau" | sed -nE 's/^\tMobilePerfLite = (true|false),$/\1/p')
	vd=$(tr -d '\r' < "$C/shared/Config/Features.luau" | sed -nE 's/^\tMobilePerfLiteDev = (true|false),$/\1/p')
	{
		echo "local FEATURES = { MobilePerfLite = ${v:-nil}, MobilePerfLiteDev = ${vd:-nil} }"
		echo "local EXPECT_ON = $2"
		echo 'local script = { Parent = { WaitForChild = function() return "LiveFeatures" end } }'
		echo 'local require = function() return { On = function(n) return FEATURES[n] == true or FEATURES[n .. "Dev"] == true end } end'
		echo "local PerfLite = (function()"
		tr -d '\r' < "$C/shared/PerfLite.luau" | sed '1d'
		echo "end)()"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	local out line
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -10 >&2; echo "0 999"; return; fi
	printf '%s\n' "$out" | grep "ÉCHEC" >&2
	printf "%s %s" "$(printf "%s" "$line" | sed -E "s/^([0-9]+) .*/\\1/")" "$(printf "%s" "$line" | sed -E "s/.*, ([0-9]+) échec.*/\\1/")"
}
forme() { # forme <copie>
	local C="$1/client/Controllers"
	grep -qF 'if not PerfLite.OffScreen(entry.Base.Position, POTION_VIEW_RADIUS) then' "$C/PotionController.luau"; check $? "Potion : pose sautée hors champ"
	grep -qF 'PerfLite.OffScreen((model :: Model):GetPivot().Position, IDLE_VIEW_RADIUS) then' "$C/TreadmillFxController.luau"; check $? "Tapis au repos : sautés hors champ"
	grep -qF 'if PerfLite.OffScreen(axis, SHOWCASE_VIEW_RADIUS) then' "$C/ExclusiveShowcaseController.luau"; check $? "Vitrine exclusive : sautée hors champ"
	tr -d '\r' < "$C/GuardSeenEdgeController.luau" | grep -qF 'for _, model in CollectionService:GetTagged(WitnessGauge.GuardTag) do'; check $? "Bord vu : chemin d'avant gardé (coupé)"
	tr -d '\r' < "$C/GuardSeenEdgeController.luau" | grep -qF 'for model in liteGuards() do'; check $? "Bord vu : liste tenue par signaux (allumé)"
}
for PASS in on off mutant; do
	COPY="$TMP/src-$PASS"; cp -r "$ROOT/src" "$COPY"
	VALUE=$([ "$PASS" = off ] && echo false || echo true)
	perl -pi -e "s/^(\\t)(MobilePerfLite|MobilePerfLiteDev) = (true|false),/\${1}\${2} = $VALUE,/" "$COPY/shared/Config/Features.luau"
	if [ "$PASS" = mutant ]; then
		perl -pi -e 's/^\tif not on then(\r?)$/\tif true then$1/' "$COPY/shared/PerfLite.luau"
		got=$(calc "$COPY" true 2>/dev/null); got=${got#* }
		[ "$got" -gt 0 ]; check $? "mutant : le banc rougit ($got échec(s), attendu > 0)"
		echo "  mutant : $got échec(s) sur la copie mutée (attendu > 0)"
		continue
	fi
	r=$(calc "$COPY" "$VALUE"); total=$((total + ${r% *})); f=${r#* }; echo "  calcul $PASS : $f échec(s)"; failed=$((failed + f))
	forme "$COPY"
done
echo "banc mobileperf (pauses hors champ, MobilePerfLite) : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
