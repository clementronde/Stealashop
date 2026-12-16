# Partie bulle (sourcée par run.sh) : vrai BubbleController sur le faux Roblox du banc a39, comme l914.
A39="$NOTES/a164-banc/autres-bancs/a39-banc"
for sc in on coupe; do
	OUTB="$TMP/bulle.$sc.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau"
		sources "$SRC" shared client/Controllers/BubbleController.luau
		cat "$NOTES/a208-banc/common.luau"
		echo "VARIANTE = \"$sc\""
		tr -d '\r' < "$H/bulle-pre.luau"
		cat "$A39/setup.luau"
		tr -d '\r' < "$H/bulle-tests.luau"
	} > "$OUTB"
	count "bulle $sc" "$("$LUAU" "$(win "$OUTB")" 2>&1)"
done
