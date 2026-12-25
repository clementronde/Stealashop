# E1 à E4 et G3c comparaient le texte entier de 16 modules à une photo du 25/11 : une clé ajoutée depuis (animation, écran) suffisait
# à les rougir. Ici la photo est comparée clé par clé : toute valeur d'avant changée ou retirée échoue, sauf CHANGED (une décision par
# ligne). Une clé neuve ne peut pas changer une valeur d'avant : elle n'est plus un échec. Prix, gains et niveaux : tous exigés.
my $same = <<'LUAU';
local CHANGED = {
	["Config/SkillTree"] = { "%.Icon$" }, -- L-1001 (Clément 22/12) : icônes de la planche Upgrades
	["Config/Leaderboard"] = { "^%.Rows$" }, -- L-793 : 100 lignes
	["Config/WeeklyLeaderboard"] = { "^%.Statue%.Height$" }, -- L-944 (Clément 17/12) : 18 -> 10 studs
	["Config/Chase"] = { "^%.ReturnToShelfAfterCatches$" }, -- 25/12 (Cantin) : 3 -> 0, un objet capturé tombe toujours au sol
	["Config/Admin"] = { "^%.ById%.ResetProfile%.Args$", "^%.Commands%.15%.Args$" }, -- texte d'aide : copie rendue par RESTORE
}
local function flat(text)
	local out, i = {}, 1
	local function read(path)
		local c = string.sub(text, i, i)
		if c == "{" then
			i += 1
			out[path] = "{}"
			while string.sub(text, i, i) ~= "}" do
				local eq = string.find(text, "=", i, true)
				local key = string.sub(text, i, eq - 1)
				i = eq + 1
				read(path .. "." .. key)
				if string.sub(text, i, i) == "," then i += 1 end
			end
			i += 1
		elseif c == '"' then
			local j = i + 1
			while string.sub(text, j, j) ~= '"' do j += if string.sub(text, j, j) == "\\" then 2 else 1 end
			out[path] = string.sub(text, i, j)
			i = j + 1
		else
			local j = string.find(text, "[,}]", i) or (#text + 1)
			out[path] = string.sub(text, i, j - 1)
			i = j
		end
	end
	read("")
	-- Remotes : rangées par nom, pas par numéro (une remote ajoutée décale les suivantes).
	local named = {}
	for key, v in out do
		local n, rest = string.match(key, "^%.List%.(%d+)(.*)$")
		local name = n and out[".List." .. n .. ".Name"]
		if name and (out[".List." .. n .. ".Args"]) then named[".List." .. string.gsub(name, '"', "") .. rest] = v else named[key] = v end
	end
	return named
end
local function known(list, key)
	for _, pattern in list or {} do
		if string.find(key, pattern) then return true end
	end
	return false
end
local function sameAsBefore(path, now, before)
	if now == before then return true end
	local a, b, bad = flat(before), flat(now), {}
	for key, v in a do
		if b[key] ~= v and not known(CHANGED[path], key) then table.insert(bad, `{key} : {v} -> {b[key]}`) end
	end
	table.sort(bad)
	for i = 1, math.min(#bad, 6) do print(`    {path}{bad[i]}`) end
	return #bad == 0
end
LUAU
my $n = 0;
if (index($_, "= avant a486`)") >= 0) {
	$n += s/(?=\n-{60,}\n-- E\. Table 1 : exactement comme avant\n)/\n$same/;
	$n += s/check\(view\(path, get\(path\)\) == REFERENCE\.Prod\[path\], /check(sameAsBefore(path, view(path, get(path)), REFERENCE.Prod[path]), /g;
	$n += s/view\(path, get\(path\), true\) == REFERENCE\.Dev\[path\], /sameAsBefore(path, view(path, get(path), true), REFERENCE.Dev[path]), /g;
	# F31 : Reinforced Door +2 PV par niveau, 40 au plus (Cantin 21/12, Config/SkillTree) ; avant +4, 50 au plus.
	$n += s/(skill\.Id == "GlassThickness" and SkillTree\.ById\.DoorBreaker ~= nil then\n[^\n]*\n[^\n]*)\{ 4, 8, 12, 16, 20 \}, 5/$1\{ 2, 4, 6, 8, 10 }, 5/;
	if ($n == 7) { open(my $o, ">>", $ENV{PATCH_OK}); } else { die "a486.pl modules : $n sur 7\n"; }
}
if (/"H4 colis mis en rayon/) {
	my $c = 0;
	# H4 : ShelfOdds (LuckP3, Cantin 18/12) ; coupé, c'est StockOdds : vérifié en l'appelant. H5 : WithEvent (EventMutations, Cantin
	# 21/12) autour des deux mêmes tirages. H8 : ×3 Luck dit « Better items » (textes conformes aux chances) ; prix et vente exigés.
	$c += s/check\(string\.find\(h, "odds = OpenLuck\.StockOdds\(odds, Rarities\.List, serverLuck\)", 1, true\) ~= nil, /local shelfSame = true\n\tfor _, factor in { 2, 4, 8 } do\n\t\tlocal rarities = get("Config\/Rarities").List\n\t\tlocal base = { Common = 60, Uncommon = 30, Rare = 10 }\n\t\tlocal x, y = L.ShelfOdds(table.clone(base), rarities, factor), L.StockOdds(table.clone(base), rarities, factor)\n\t\tfor id in base do shelfSame = shelfSame and x[id] == y[id] and (id == "Common" or y[id] \/ base[id] > 1) end\n\tend\n\tcheck(shelfSame and string.find(h, "odds = OpenLuck.ShelfOdds(odds, Rarities.List, serverLuck)", 1, true) ~= nil, /;
	$c += s/"return Mutations\.Roll\(random, serverLuck\)", 1, true/"return Mutations.WithEvent(random, Mutations.Roll(random, serverLuck))", 1, true/;
	$c += s/"\\treturn Mutations\.Roll\(random\)\\nend", 1, true/"\\treturn Mutations.WithEvent(random, Mutations.Roll(random))\\nend", 1, true/;
	$c += s/luck3\.Effect == "Rarer boxes for 30 min"/luck3.Effect == "Better items for 30 min"/;
	if ($c == 4) { open(my $o, ">>", $ENV{PATCH_OK}); } else { die "a486.pl chance : $c sur 4\n"; }
}
