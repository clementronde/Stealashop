# Partie « evenement » de run.sh : harnais a98 (faux Roblox, vrai AdminService), vrai EventService, vrais Config et AdminLists.
partie_evenement() {
	local h="$H/../notes/a98-banc/harness.luau" files m v
	files="shared/ItemWeight.luau server/Services/AdminService.luau server/Services/EventService.luau shared/AdminLists.luau shared/Format.luau shared/Types/Profile.luau shared/Net/Definitions.luau shared/Net/Validate.luau"
	for m in Admin Balance Cosmetics DeepFreeze Features Items LiveEvents Boosts Weight Tools Disguise Monetization Mutations Potions Rarities SkillTree Unbox Upgrades Zones; do files="$files shared/Config/$m.luau"; done
	for v in coupe allume mut; do
		{
			echo "VERBOSE = false"; echo "VARIANTE = \"$v\""; echo "SOURCES = {}"
			sources "$SRC" "$files"
			tr -d '\r' < "$h"; tr -d '\r' < "$H/tests.evenement.luau"
		} > "$T/evenement-$v.luau"
	done
	lancer evenement-coupe; lancer evenement-allume
	lancer evenement-mut && verdict "$([ "$F_LAST" -gt 0 ] && echo vrai || echo faux)" "evenement : mutant vu (format posé même potions coupées : $F_LAST échecs)"
}
