# Partie gain (sourcée par run.sh) : GainController sur le faux Roblox du banc a422 (comme l816), 6 passes : on/off × bill (billets), fly (case qui vole), plain (ni l'un ni l'autre).
B60="$N/a62-banc/autres-bancs/a60-banc"
A75="$N/a75-banc"
A80="$N/a80-banc"
A422="$N/a422-banc"
for PASS in on off; do
	for VARIANT in bill fly plain; do
		COPY="$TMP/src-gain-$PASS-$VARIANT"
		if [ "$PASS" = "on" ]; then V=true; else V=false; fi
		copy_with "$COPY" "$V" HudFixes1612 HudFixes1612Dev || { echo "  gain $PASS $VARIANT : interrupteurs pas posés"; failed=$((failed + 1)); continue; }
		# CollectCashFlyOff coupé dans toutes les passes : l'avant du lot est « +$X au-dessus du joueur ».
		perl -pi -e 's/^(\t)(CollectCashFlyOff|CollectCashFlyOffDev) = (true|false),/${1}${2} = false,/' "$COPY/shared/Config/Features.luau"
		# Variantes : GainFlyToCounter (billets) coupé pour fly et plain ; CashFly.Enabled allumé pour fly.
		if [ "$VARIANT" != "bill" ]; then
			perl -pi -e 's/^(\t)(GainFlyToCounter|GainFlyToCounterDev) = (true|false),/${1}${2} = false,/' "$COPY/shared/Config/Features.luau"
		fi
		if [ "$VARIANT" = "fly" ]; then
			sed -n 313p "$COPY/shared/Config/UiMotion.luau" | grep -q "Enabled = false" || { echo "  gain : UiMotion.CashFly.Enabled pas à la ligne 313"; failed=$((failed + 1)); continue; }
			perl -pi -e 's/Enabled = false/Enabled = true/ if $. == 313' "$COPY/shared/Config/UiMotion.luau"
		fi
		OUTG="$TMP/gain.$PASS.$VARIANT.luau"
		{
			printf 'GAIN_PASS = "%s"\nGAIN_VARIANT = "%s"\n' "$PASS" "$VARIANT"
			cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau" "$A75/ext-a75.luau" "$A80/ext-a80.luau" "$A422/ext-a401.luau"
			sources "$COPY" shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/GainController.luau client/Controllers/UiFeelController.luau client/Controllers/NotifyController.luau client/Controllers/VfxController.luau client/Controllers/CollectFeelController.luau
			cat "$A422/pre-a401.luau" "$B60/setup.luau" "$B60/setup-a60.luau" "$A75/setup-a75.luau"
			sed -n '/^SOURCES\["stub\/ShelfBoxController"\]/,/^local cash = el/p' "$A422/tests.contact.luau"
			tr -d '\r' < "$H/tests-gain.luau"
		} > "$OUTG"
		perl -pi -e 's/speed = self\.PlaybackSpeed \}/speed = self.PlaybackSpeed, sound = self }/' "$OUTG"
		count "gain $PASS $VARIANT" "$("$LUAU" "$(win "$OUTG")" 2>&1)"
	done
done
