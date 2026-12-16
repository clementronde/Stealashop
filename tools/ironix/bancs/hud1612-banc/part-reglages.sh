# Partie reglages (sourcée par run.sh) : harnais du banc « reglages » (faux Roblox d'a67, vrais SettingsService et
# SettingsController, Ids du Creator Hub corrigés par f101-bancs/corrige.sh) ; deux scénarios : tic allumé et coupé.
B="$NOTES/a117-banc/autres-bancs/a40-v3"
RG="$NOTES/reglages-banc"
FILES="shared server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/SettingsService.luau server/Services/UnboxService.luau client/Controllers/IndexController.luau client/Controllers/SettingsController.luau client/Controllers/UI server/Loader.luau client/Loader.luau"
# La liste de fichiers du banc reglages est reprise telle quelle (elle peut être plus longue : on lit celle de scenarios.sh).
FILES_REAL="$(grep -E '^FILES=' "$RG/scenarios.sh" | head -1 | sed -E 's/^FILES="(.*)"$/\1/')"
[ -n "$FILES_REAL" ] && FILES="$FILES_REAL"
cat > "$TMP/reglages-run.sh" <<EOS
set -u
for sc in on coupe; do
	OUTR="$TMP/reglages.\$sc.luau"
	{
		if [ "\${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$B/stubs.luau" "$B/ext29.luau" "$B/ext38.luau" "$B/stub-anticheat.luau" "$NOTES/a53-banc/ext51.luau" "$B/ext67.luau"
		(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = \$0; p = root "/" f; rs = RS; RS = "^\$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\\r/, "", c); printf "SOURCES[\\"%s\\"] = [==========[\\n%s\\n]==========]\\n", f, c }'
		cat "$B/features.luau" "$B/pre.on.luau"
		cat "$B/setup.luau" "$NOTES/a53-banc/autres-bancs/compat51.luau" "$B/lib67.luau"
		if [ "\$sc" = "on" ]; then echo "HUD_FIX = true"; else echo "HUD_FIX = false"; fi
		cat "$H/reglages-tests.luau"
	} | tr -d '\\r' > "\$OUTR"
	perl -pi -e 's/volume = self\.Volume \}\)/volume = self.Volume, sound = self })/' "\$OUTR"
	"\$HOME/.rokit/bin/luau.exe" "\$(cygpath -w "\$OUTR")" 2>&1
done
EOS
RGOUT="$(bash "$NOTES/f101-bancs/corrige.sh" hud1612 bash "$TMP/reglages-run.sh" 2>&1)"
# Une sortie par scénario : on lit chaque ligne de bilan.
nsc=0
while IFS= read -r l; do
	case "$l" in
		"scénario hud1612-reglages : "*) nsc=$((nsc + 1)); count "reglages #$nsc" "$l" ;;
	esac
done <<< "$RGOUT"
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$RGOUT"; else printf '%s\n' "$RGOUT" | grep -E "ÉCHEC|ERREUR|rror|attempt to" | head -20 || true; fi
[ "$nsc" = "2" ] || { printf '%s\n' "$RGOUT" | tail -15; echo "  reglages : $nsc scénario(s) terminé(s) sur 2"; failed=$((failed + 1)); }
