# Partie « vitrine » de run.sh : harnais de la boutique Robux (a39, a208, réglages de boutiquev26), vrais HudController et
# RobuxShopController. RobuxShop allumé (fichier) ou coupé (ce que fait la clé Feature_RobuxShop = false du Creator Hub, coupe-circuit
# des achats sans republier : Shared/LiveFeatures), avec RobuxShopPreview allumé (fichier) ou coupé (= interrupteur retiré).
partie_vitrine() {
	local a39="$NOTES/a164-banc/autres-bancs/a39-banc" v
	for v in allumee-avec allumee-sans coupee-avec coupee-sans; do
		{
			printf -- '--!nocheck\nBV26_PASS = "on"\nVARIANTE = "%s"\n' "$v"
			cat "$a39/stubs.luau" "$a39/ext29.luau" "$a39/ext38.luau"
			sources "$SRC" "shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/RobuxShopController.luau"
			cat "$NOTES/a208-banc/common.luau"
			tr -d '\r' < "$H/../boutiquev26-banc/pre.luau"
			cat <<'L'
do
	local F = "shared/Config/Features.luau"
	local function poser(name, value)
		local text, n = string.gsub(SOURCES[F], "\n\t" .. name .. " = %a+,", "\n\t" .. name .. " = " .. tostring(value) .. ",")
		assert(n == 1, name .. " introuvable dans Features")
		SOURCES[F] = text
	end
	poser("RobuxShop", string.find(VARIANTE, "allumee", 1, true) ~= nil)
	poser("RobuxShopPreview", string.find(VARIANTE, "avec", 1, true) ~= nil)
end
L
			cat "$a39/setup.luau"
			tr -d '\r' < "$H/tests.vitrine.luau"
		} > "$T/vitrine-$v.luau"
		perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$T/vitrine-$v.luau" || { verdict faux "vitrine : uis.pl en échec"; return; }
		lancer "vitrine-$v" || return
		grep "^TRACE" "$T/vitrine-$v.txt" | sort > "$T/vitrine-$v.trace"
	done
	echo "  traces : $(wc -l < "$T/vitrine-allumee-avec.trace") propriétés d'écran relevées"
	verdict "$([ "$(wc -l < "$T/vitrine-allumee-avec.trace")" -gt 300 ] && echo vrai || echo faux)" "vitrine : la trace n'est pas vide"
	verdict "$(cmp -s "$T/vitrine-allumee-avec.trace" "$T/vitrine-allumee-sans.trace" && echo vrai || echo faux)" "vitrine : boutique allumée, RobuxShopPreview ne change rien"
	verdict "$(cmp -s "$T/vitrine-coupee-avec.trace" "$T/vitrine-coupee-sans.trace" && echo faux || echo vrai)" "vitrine : boutique coupée, RobuxShopPreview change l'écran (chemin vivant : interrupteur gardé)"
}
