-- L-953 • Données des trois prises V29. Démo seulement, jamais importé par Rendu.
-- La scène pirate, les chemins et la simulation d’échelle restent dans ce fichier.
local cases = table.freeze({
	table.freeze({Id="Z2_TonneauDeRhum", Weight=1.6, Box="Common", Odds=7, Duration=4.00}),
	table.freeze({Id="Z2_Kraken", Weight=500, Box="Rare", Odds=10000, Scale=12, Duration=8.60}),
	table.freeze({Id="Z2_Kraken", Weight=10000, Box="Rare", Odds=32000, Scale=160, Duration=14.40}),
})

local function scene(store, folder, massive)
	local cuts = {}
	local function add(v, d)
		if v:IsA("BasePart") and v.Transparency < 1 and v.Position.Y > 1 then
			table.insert(cuts, {v,d})
		end
	end
	for _, v in store:GetDescendants() do
		if v:IsA("BasePart") then
			if v.Position.Z > -69 or v.Name:find("ENV_Z2") then add(v,15)
			elseif v.Position.Y > 12 or v.Name:find("Lanterne") or v.Name:find("LampeColis") then add(v,25) end
		end
	end
	if massive then
		for _, v in folder.STORE_Z2_NavireNord:GetDescendants() do add(v,103) end
	end
	return cuts
end

local function prepare(number, sounds)
	local case = assert(cases[number], "V29 : choisir 1, 2 ou 3")
	local R=game.ReplicatedStorage
	local S,A=R.Shared,R.Assets
	local I,W,O,M=require(S.Config.Items),require(S.ItemWeight),require(S.ItemOdds),require(S.Config.Mutations)
	-- Match CarryService.scaleVisual and DisplayService.SizeScale without importing server code on the client.
	local WC=require(S.Config.Weight)
	local DS=require(S.Config.DisplaySize)
	local sizes={}
	local medians={}
	local function extent(template)
	 if not template then return 0 end
	 if template:IsA("BasePart") then return template.Transparency<1 and math.max(template.Size.X,template.Size.Y,template.Size.Z) or 0 end
	 if not template:IsA("Model") then return 0 end
	 local origin=template:GetPivot()
	 local low,high=Vector3.one*1e9,-Vector3.one*1e9
	 for _,part in template:GetDescendants() do
	  if part:IsA("BasePart") and part.Transparency<1 then
	   local h=part.Size*.5
	   for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
	    local pos=origin:PointToObjectSpace(part.CFrame*(h*Vector3.new(x,y,z)))
	    low=low:Min(pos) high=high:Max(pos)
	   end end end
	  end
	 end
	 local side=high-low
	 return math.max(0,side.X,side.Y,side.Z)
	end
	local function factor(def)
	 if not DS.Everywhere then return nil end
	 if medians[def.Rarity]==nil then
	  local list={}
	  for _,item in I.ById do
	   if item.Rarity==def.Rarity then
	    local n=extent(A.Items:FindFirstChild(item.Asset,true))
	    sizes[item.Id]=n
	    if n>0 then table.insert(list,n) end
	   end
	  end
	  medians[def.Rarity]=DS.Median(list) or 0
	 end
	 return DS.BaseFactor(def.Rarity,sizes[def.Id],medians[def.Rarity])
	end
	local function itemScale(def,kg,mut)
	 local weight=W.Effective(math.max(WC.Min,kg),mut and mut.Size)
	 local ratio=M.Scale(mut,weight,if WC.HugeSize then WC.CarryMaxScale else nil)
	 local base=factor(def)
	 if base then ratio=math.max(ratio,base*DS.GrowthFor(def.Rarity,weight)) else ratio=math.min(ratio,WC.CarryMaxScale) end
	 return math.abs(ratio-1)<.001 and 1 or ratio
	end
	local folder = workspace.Map.Zone_2.Navires.ENV_Z2_Navire_Maillages
	local store = folder.STORE_Z2_NavireSud
	local shelf
	local shelves = store:FindFirstChild("ShelfBoxes")
	if shelves then
		for _, b in shelves:GetChildren() do
			if b:GetAttribute("BoxRarity") == case.Box and b:FindFirstChild("Lid") and b:FindFirstChild("Body") then
				shelf = b
				break
			end
		end
	end
	shelf = shelf or assert(A.Boxes:FindFirstChild("BOX_Z2_"..case.Box), "V29 : colis pirate absent")
	local win = assert(I.ById[case.Id], "V29 : objet absent du catalogue")
	local zone = 2
	assert(win.Zone == zone and W.IsValidKg(case.Weight), "V29 : cas de référence incompatible")
	assert((shelf:GetAttribute("Zone") or zone) == zone, "V29 : mauvais colis de zone")
	local pool = {}
	local winner = false
	for _, f in I.List do
		if f.Zone == zone and f.DrawWeight > 0 and not f.Exclusive and not f.OutOfDraw and not f.TutorialOnly then
			local odds = O.OneIn(f.Id, nil)
			local model = A.Items:FindFirstChild(f.Asset,true)
			if odds and model then
				table.insert(pool,{Id=f.Id, Rarity=f.Rarity, DisplayName=f.DisplayName, Model=model, Odds=odds})
				if f.Id == case.Id then winner = true end
			end
		end
	end
	assert(winner, "V29 : modèle gagnant indisponible")
	table.sort(pool, function(a,b)
		if a.Odds == b.Odds then return a.Id < b.Id end
		return a.Odds < b.Odds
	end)
	local mut = M.Sanitize({Size=W.SizeMutationFor(case.Weight)})
	local function scaleAt(kg) return itemScale(win,kg,mut) end
	local odds = assert(O.OneIn(case.Id,mut), "V29 : cote de la démo indisponible")
	if odds ~= case.Odds or (case.Scale and math.abs(scaleAt(case.Weight)-case.Scale) > .001) then
		warn("V29 : cote ou échelle différente de la prise, vérifier le catalogue de démo", case.Id, odds, scaleAt(case.Weight))
	end
	if not sounds then
		sounds = {}
		local bank = A:FindFirstChild("Sounds")
		local kit = bank and bank:FindFirstChild("Opening29")
		if kit then
			for _, sound in kit:GetChildren() do
				if sound:IsA("Sound") and sound.SoundId ~= "" then sounds[sound.Name] = sound.SoundId end
			end
		end
	end
	if not next(sounds) then warn("V29 : démo muette, aucun identifiant arcade fourni") end
	local view = {
		parent=workspace, gui=game.Players.LocalPlayer.PlayerGui, camera=assert(workspace.CurrentCamera),
		atmosphere=game.Lighting:FindFirstChildOfClass("Atmosphere"), colors=require(S.Config.Unbox).RevealVfx.WeightColors,
		formatOdds=O.Format, formatWeight=W.Format, mutationLabel=M.Label,
		arcade=require(script.Parent.PartitionArcade), sounds=sounds, cuts=scene(store,folder,case.Weight>=10000),
	}
	local result = {
		ItemId=case.Id, Weight=case.Weight, Mutation=mut, Plan={Steps={}},
		Base=CFrame.new(237,.56,-88)*CFrame.Angles(0,math.pi,0), Store=store, ShelfBox=shelf, Zone=zone,
		Index=pool, Odds=odds, ScaleAt=scaleAt,
	}
	return view, result, folder
end

return table.freeze({cases=cases, prepare=prepare})
