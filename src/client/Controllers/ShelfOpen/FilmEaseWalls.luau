--!strict
-- ShelfOpen/FilmEaseWalls (client ; Cantin 18/12, retour de Clément sur le film V29 : « il faut ease in and ease out
-- l'animation […] il faut faire attention qu'entre l'item et la caméra il n'y ait pas de mur qui vienne s'interposer ;
-- si c'est le cas, il faudra le cacher pour l'animation » ; Features.FilmEaseWalls / FilmEaseWallsDev, lu par
-- ShelfOpen/CinemaV29Scene au départ de chaque crochetage V29 et de chaque film V29). Module d'aide (sous-dossier : le
-- Loader ne le démarre pas). Visuel local seulement : rien n'est envoyé au serveur, la map n'est pas modifiée (ni
-- Transparency, ni CanCollide, ni parent), aucune collision touchée. Les mouvements du film (ShelfOpen/V29, de Clément)
-- ne sont pas touchés : seules les transitions de l'hôte, avant et après lui.
--
-- 1. Entrée (In, ApplyIn) : pendant Time s à partir de la première image du crochetage V29 (ou du film quand aucun
--    crochetage ne le précède : tuto, colis offerts), l'image glisse de la caméra du joueur (place et champ de vision au
--    départ) vers celle que le film vient de poser, en Sine InOut. Le film avance à son heure : durées, révélation, casse
--    et sons inchangés. Après un crochetage V29, le film part du plan du crochetage, sans fondu (même plan, Raccord.md).
-- 2. Sortie (Out) : à la fin normale du film, l'image glisse en Time s du dernier plan du film vers la caméra du jeu, que
--    le joueur reprend tout de suite. Pour que la caméra du jeu ne prenne pas le mélange pour sa propre direction, son
--    CFrame à elle lui est remis juste avant qu'elle calcule (priorité Camera − 1) ; le mélange est écrit après elle et
--    après CameraWallController (Camera + 3) ; même principe que le retour au jeu f70c4 de RevealController. Tant que la
--    caméra n'est pas rendue (RevealController la rend dans la même image ou la suivante), le dernier plan est gardé, au
--    plus HoldMax s. Une autre caméra scriptée qui la prend, la mort, le départ, une nouvelle ouverture (Cancel) : fin
--    tout de suite, la caméra du jeu telle quelle. Arrêt, annulation ou erreur du film : coupe sèche, comme avant.
-- 3. Murs (Walls, Clear, Release) : à chaque image du crochetage, du film et du retour, ce qui coupe la vue entre la
--    caméra montrée et ce qu'elle filme (le point visé sur son axe à la profondeur du colis, le colis, le milieu de
--    l'objet ; au retour, la tête du perso) est caché chez ce client par UI/LocalHide (une clé par séance : valeur d'avant
--    remise exactement à la fin, même si un autre système cache la même pièce). Deux recherches par ligne : un lancer de
--    rayon (au plus MaxHits pièces, toute la map) et, pour la zone du magasin de l'ouverture (dossier de la zone sous la
--    map, collines et décor hors du magasin compris), un test de segment contre les pièces
--    visibles mesurées une fois par séance (beaucoup de murs des zones 2 et 4 ont CanQuery coupé : le rayon ne les voit
--    pas). Jamais cachés : les exclus de la séance (scène du film, colis du rayon), les persos et PNJ (modèle avec un
--    Humanoid), les dossiers de la casse (StoreSmash_<id> : débris et ouvriers), une pièce déjà transparente
--    (Transparency ≥ SeeThrough) ou déjà cachée en local par un autre système, et ce que `skip` réserve (les meubles de
--    Reveal/HideShelves pendant le film). Au plus MaxParts pièces par séance ; une pièce cachée le reste jusqu'à la fin
--    de la séance (pas de clignotement). Ses décalques et textures directs sont cachés avec elle.
--
-- API : Enabled() ; Ease(u) ; Blend(fromCF, fromFov, toCF, toFov, t) ; In(camera) → Entry ; ApplyIn(entry, camera, t) ;
-- Walls(spec) → Walls ; Clear(walls, from, targets) ; Release(walls) ; Out(spec) → boolean ; Cancel() ;
-- Before() et After(dt) (les deux pas du retour, branchés sur le rendu ; un banc les appelle lui-même) ; GetState().

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")

-- UI/LocalHide (arbitre unique de LocalTransparencyModifier) ; absent : aucun mur caché.
local LocalHide: any = (function(): any
	local folder = script.Parent.Parent:FindFirstChild("UI")
	local module = if folder then folder:FindFirstChild("LocalHide") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local FilmEaseWalls = {}

FilmEaseWalls.Time = 0.35 -- V0 (brief du 18/12) : s de chaque fondu, entrée et sortie
FilmEaseWalls.HoldMax = 0.5 -- s au plus à garder le dernier plan en attendant que la caméra du jeu soit rendue
FilmEaseWalls.SeeThrough = 0.5 -- Transparency à partir de laquelle une pièce ne cache pas la vue
FilmEaseWalls.MaxParts = 40 -- pièces cachées au plus par séance
FilmEaseWalls.MaxHits = 6 -- pièces traversées au plus par lancer de rayon
FilmEaseWalls.Smash = "StoreSmash_" -- préfixe des dossiers de la casse (StoreSmashController)

-- Interrupteur FilmEaseWalls (ou FilmEaseWallsDev dans le jeu DEV, Config/ProductIds.IsDev), lu maintenant.
function FilmEaseWalls.Enabled(): boolean
	local ok, on = pcall(function(): boolean
		local features = require(Config:WaitForChild("Features")) :: any
		if features.FilmEaseWalls == true then
			return true
		end
		if features.FilmEaseWallsDev ~= true then
			return false
		end
		local ids = Config:FindFirstChild("ProductIds")
		return ids ~= nil and ids:IsA("ModuleScript") and (require(ids :: any) :: any).IsDev == true
	end)
	return ok and on == true
end

-- Courbe Sine InOut, u de 0 à 1 (borné).
function FilmEaseWalls.Ease(u: number): number
	local x = math.clamp(u, 0, 1)
	return 0.5 - 0.5 * math.cos(math.pi * x)
end

-- Image d'un fondu commencé il y a `t` s : de (fromCF, fromFov) vers (toCF, toFov).
function FilmEaseWalls.Blend(fromCF: CFrame, fromFov: number, toCF: CFrame, toFov: number, t: number): (CFrame, number)
	local e = FilmEaseWalls.Ease(if FilmEaseWalls.Time > 0 then t / FilmEaseWalls.Time else 1)
	return fromCF:Lerp(toCF, e), fromFov + (toFov - fromFov) * e
end

-- Entrée -------------------------------------------------------------------------------------------------------------

export type Entry = { from: CFrame, fov: number }

-- La caméra du joueur au départ (avant la première image du film).
function FilmEaseWalls.In(camera: Camera): Entry
	return { from = camera.CFrame, fov = camera.FieldOfView }
end

-- Après l'image du film à `t` s : l'image montrée glisse de la caméra du départ vers celle du film.
function FilmEaseWalls.ApplyIn(entry: Entry, camera: Camera, t: number)
	if t >= FilmEaseWalls.Time then
		return
	end
	local cf, fov = FilmEaseWalls.Blend(entry.from, entry.fov, camera.CFrame, camera.FieldOfView, t)
	camera.CFrame = cf
	camera.FieldOfView = fov
end

-- Murs ---------------------------------------------------------------------------------------------------------------

type Candidate = { part: BasePart, x0: number, y0: number, z0: number, x1: number, y1: number, z1: number }

export type Walls = {
	key: string,
	store: Instance?,
	exclude: { Instance },
	excludeSet: { [Instance]: boolean },
	skip: ((BasePart) -> boolean)?,
	extraSet: { [Instance]: boolean }, -- exclus de cette image (Clear : `extra`)
	candidates: { Candidate }?,
	held: { [BasePart]: boolean },
	heldList: { Instance },
	decals: { [Instance]: number },
	count: number,
	released: boolean,
	keep: boolean, -- la sortie en fondu reprend la séance (le film ne la rend pas à sa fermeture)
}

local serial = 0

-- spec : store (le magasin de l'ouverture : les pièces visibles de sa zone sont testées même sans CanQuery ; nil : rayon seul),
-- exclude (jamais cachés : scène du film, colis du rayon…), skip (pièce laissée à un autre système, les meubles).
function FilmEaseWalls.Walls(spec: { store: Instance?, exclude: { Instance? }?, skip: ((BasePart) -> boolean)? }): Walls
	serial += 1
	local exclude: { Instance } = {}
	local excludeSet: { [Instance]: boolean } = {}
	local given: { Instance? }? = spec.exclude
	if given ~= nil then
		for _, inst in given do
			if typeof(inst) == "Instance" then
				table.insert(exclude, inst :: Instance)
				excludeSet[inst :: Instance] = true
			end
		end
	end
	return {
		key = `FilmEaseWalls#{serial}`,
		store = spec.store,
		exclude = exclude,
		excludeSet = excludeSet,
		skip = spec.skip,
		extraSet = {},
		candidates = nil,
		held = {},
		heldList = {},
		decals = {},
		count = 0,
		released = false,
		keep = false,
	}
end

-- `inst` ou un de ses parents est exclu, dans un perso ou un PNJ, ou dans un dossier de la casse.
local function guarded(walls: Walls, inst: Instance): boolean
	local at: Instance? = inst
	while at ~= nil and at ~= Workspace do
		if walls.excludeSet[at] or walls.extraSet[at] then
			return true
		end
		if at:IsA("Model") and at:FindFirstChildOfClass("Humanoid") ~= nil then
			return true
		end
		if string.sub(at.Name, 1, #FilmEaseWalls.Smash) == FilmEaseWalls.Smash then
			return true
		end
		at = at.Parent
	end
	return false
end

-- Une pièce touchée cache-t-elle la vue (et peut-elle être cachée par cette séance) ?
local function blocks(walls: Walls, inst: Instance): boolean
	if not inst:IsA("BasePart") or inst:IsA("Terrain") then
		return false
	end
	local part = inst :: BasePart
	if walls.held[part] or part.Transparency >= FilmEaseWalls.SeeThrough or part.LocalTransparencyModifier > 0 then
		return false -- déjà cachée (par cette séance ou par un autre système), ou transparente
	end
	if guarded(walls, part) then
		return false
	end
	local skip = walls.skip
	if skip ~= nil then
		local ok, skipped = pcall(skip, part)
		if not ok or skipped == true then
			return false
		end
	end
	return true
end

local function hide(walls: Walls, part: BasePart)
	if walls.count >= FilmEaseWalls.MaxParts then
		return
	end
	walls.held[part] = true
	table.insert(walls.heldList, part)
	walls.count += 1
	pcall(LocalHide.Hide, walls.key, part)
	for _, child in part:GetChildren() do
		if child:IsA("Decal") and walls.decals[child] == nil then -- Decal : Texture comprise
			local decal = child :: Decal
			if decal.LocalTransparencyModifier < 1 then
				walls.decals[decal] = decal.LocalTransparencyModifier
				decal.LocalTransparencyModifier = 1
			end
		end
	end
end

-- Boîte alignée sur les axes du monde d'une pièce.
local function boxOf(part: BasePart): Candidate
	local cf = part.CFrame
	local size = part.Size
	local p, r, u, l = cf.Position, cf.RightVector, cf.UpVector, cf.LookVector
	local hx = (math.abs(r.X) * size.X + math.abs(u.X) * size.Y + math.abs(l.X) * size.Z) / 2
	local hy = (math.abs(r.Y) * size.X + math.abs(u.Y) * size.Y + math.abs(l.Y) * size.Z) / 2
	local hz = (math.abs(r.Z) * size.X + math.abs(u.Z) * size.Y + math.abs(l.Z) * size.Z) / 2
	return { part = part, x0 = p.X - hx, y0 = p.Y - hy, z0 = p.Z - hz, x1 = p.X + hx, y1 = p.Y + hy, z1 = p.Z + hz }
end

-- Cantin 18/12 (vidéo, film V29 au fond de STORE_Z6_Sparte) : la caméra du film recule à travers le mur du fond et
-- entre dans les collines de Map/Zone_6/Retouches_03 (Cotes, CanQuery coupé), hors du modèle du magasin : ni le rayon ni
-- le magasin seul ne les voyaient. Le test de segment porte donc sur toute la zone qui contient le magasin : son ancêtre
-- juste sous le dossier de la map (Map/Zone_6, Map/Zone_2 pour un navire), le magasin lui-même s'il est posé plus haut.
local function areaOf(store: Instance): Instance
	local at = store
	while true do
		local parent = at.Parent
		local above = if parent ~= nil then parent.Parent else nil
		if parent == nil or parent == Workspace or above == nil or above == Workspace then
			return at
		end
		at = parent
	end
end

-- Les pièces visibles de la zone du magasin, mesurées une fois par séance (la map ne bouge pas pendant le film).
local function candidatesOf(walls: Walls): { Candidate }
	local list = walls.candidates
	if list ~= nil then
		return list
	end
	local found: { Candidate } = {}
	local store = walls.store
	if store ~= nil then
		pcall(function()
			for _, d in areaOf(store):GetDescendants() do
				if d:IsA("BasePart") and (d :: BasePart).Transparency < FilmEaseWalls.SeeThrough and not guarded(walls, d) then
					table.insert(found, boxOf(d :: BasePart))
				end
			end
		end)
	end
	walls.candidates = found
	return found
end

-- Le segment from → from + offset (sans son bout) traverse-t-il la pièce (pavé orienté) ?
local function crosses(part: BasePart, from: Vector3, offset: Vector3): boolean
	local o = part.CFrame:PointToObjectSpace(from)
	local d = part.CFrame:VectorToObjectSpace(offset)
	local h = part.Size / 2
	local t0, t1 = 0, 0.999
	for _, axis in { "X", "Y", "Z" } do
		local oa: number, da: number, ha: number = (o :: any)[axis], (d :: any)[axis], (h :: any)[axis]
		if math.abs(da) < 1e-9 then
			if oa < -ha or oa > ha then
				return false
			end
		else
			local a, b = (-ha - oa) / da, (ha - oa) / da
			if a > b then
				a, b = b, a
			end
			t0, t1 = math.max(t0, a), math.min(t1, b)
			if t0 > t1 then
				return false
			end
		end
	end
	return true
end

-- Cache ce qui coupe la vue de `from` (caméra montrée) vers chacun des `targets`. extra : exclus pour cette image
-- seulement (les meubles et le décor que Reveal/HideShelves tient en ce moment).
function FilmEaseWalls.Clear(walls: Walls, from: Vector3, targets: { Vector3 }, extra: { Instance }?)
	if walls.released or LocalHide == nil or walls.count >= FilmEaseWalls.MaxParts then
		return
	end
	local ignore: { Instance } = table.clone(walls.exclude)
	table.clear(walls.extraSet)
	if extra ~= nil then
		for _, inst in extra do
			walls.extraSet[inst] = true
			table.insert(ignore, inst)
		end
	end
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	for _, target in targets do
		local offset = target - from
		if offset.Magnitude < 0.05 then
			continue
		end
		-- Rayon : les pièces interrogeables de toute la map, au plus MaxHits traversées.
		local skipped = table.clone(ignore)
		table.move(walls.heldList, 1, #walls.heldList, #skipped + 1, skipped)
		for _ = 1, FilmEaseWalls.MaxHits do
			local ok, hit = pcall(function(): RaycastResult?
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = skipped
				return Workspace:Raycast(from, offset, params)
			end)
			if not ok or hit == nil then
				break
			end
			local inst = (hit :: RaycastResult).Instance
			local model = inst:FindFirstAncestorWhichIsA("Model")
			while model ~= nil and model:FindFirstChildOfClass("Humanoid") == nil do
				model = model:FindFirstAncestorWhichIsA("Model")
			end
			table.insert(skipped, model or inst) -- perso ou PNJ : tout le modèle est traversé
			if model == nil and blocks(walls, inst) then
				hide(walls, inst :: BasePart)
			end
		end
	end
	-- Zone du magasin : ses pièces visibles, CanQuery coupé ou non. Une pièce hors de la boîte qui contient tous les
	-- segments est écartée d'un seul test (des milliers de pièces par zone) ; sinon la boîte de chaque segment, puis le pavé.
	local candidates = candidatesOf(walls)
	if #candidates == 0 then
		return
	end
	local lo, hi = from, from
	for _, target in targets do
		lo = Vector3.new(math.min(lo.X, target.X), math.min(lo.Y, target.Y), math.min(lo.Z, target.Z))
		hi = Vector3.new(math.max(hi.X, target.X), math.max(hi.Y, target.Y), math.max(hi.Z, target.Z))
	end
	for _, c in candidates do
		if c.x0 > hi.X or c.x1 < lo.X or c.y0 > hi.Y or c.y1 < lo.Y or c.z0 > hi.Z or c.z1 < lo.Z then
			continue
		end
		local part = c.part
		for _, target in targets do
			local offset = target - from
			if walls.held[part] or offset.Magnitude < 0.05 then
				continue
			end
			if c.x0 <= math.max(from.X, target.X) and c.x1 >= math.min(from.X, target.X)
				and c.y0 <= math.max(from.Y, target.Y) and c.y1 >= math.min(from.Y, target.Y)
				and c.z0 <= math.max(from.Z, target.Z) and c.z1 >= math.min(from.Z, target.Z)
				and part.Parent ~= nil and crosses(part, from, offset) and blocks(walls, part)
			then
				hide(walls, part)
			end
		end
	end
end

-- Fin de la séance : chaque pièce et chaque décalque reprend sa valeur d'avant (idempotent).
function FilmEaseWalls.Release(walls: Walls)
	if walls.released then
		return
	end
	walls.released = true
	if LocalHide ~= nil then
		pcall(LocalHide.ShowAll, walls.key)
	end
	for decal, saved in walls.decals do
		pcall(function()
			if decal.Parent ~= nil and (decal :: any).LocalTransparencyModifier == 1 then
				(decal :: any).LocalTransparencyModifier = saved
			end
		end)
	end
	table.clear(walls.decals)
	table.clear(walls.held)
	table.clear(walls.heldList)
	walls.count = 0
end

-- Sortie -------------------------------------------------------------------------------------------------------------

type Out = {
	camera: Camera,
	from: CFrame, -- dernier plan du film
	fov: number,
	home: CFrame, -- caméra du joueur rendue par le film (celle d'avant lui)
	homeFov: number,
	own: CFrame?, -- ce que la caméra du jeu a calculé à la dernière image
	ownFov: number?,
	given: boolean, -- caméra du jeu rendue (plus Scriptable)
	t: number,
	wait: number,
	walls: Walls?,
	connections: { RBXScriptConnection },
}

local BEFORE = "FilmEaseOutBefore"
local AFTER = "FilmEaseOutAfter"
local current: Out? = nil

local function headPosition(): Vector3?
	local character = Players.LocalPlayer and Players.LocalPlayer.Character
	local head = if character then character:FindFirstChild("Head") else nil
	return if head and head:IsA("BasePart") then head.Position else nil
end

-- Fin du retour. write : la caméra reçoit la dernière image de la caméra du jeu (rendue) ou la caméra d'avant le film
-- (pas encore rendue) ; sinon (une autre caméra scriptée a pris la main) rien n'est écrit.
local function stop(write: boolean)
	local out = current
	if out == nil then
		return
	end
	current = nil
	pcall(RunService.UnbindFromRenderStep, RunService, BEFORE)
	pcall(RunService.UnbindFromRenderStep, RunService, AFTER)
	for _, connection in out.connections do
		connection:Disconnect()
	end
	if write then
		pcall(function()
			local camera = out.camera
			if out.given then
				camera.CFrame = out.own or out.home
				camera.FieldOfView = out.ownFov or out.homeFov
			else
				camera.CFrame = out.home
				camera.FieldOfView = out.homeFov
			end
		end)
	end
	if out.walls then
		FilmEaseWalls.Release(out.walls)
	end
end

-- Avant la caméra du jeu : son CFrame et son champ de vision à elle (sinon elle partirait du mélange).
function FilmEaseWalls.Before()
	local out = current
	if out == nil then
		return
	end
	local camera = out.camera
	if camera.CameraType == Enum.CameraType.Scriptable then
		return -- pas encore rendue (ou reprise : After décide)
	end
	out.given = true
	camera.CFrame = out.own or out.home
	camera.FieldOfView = out.ownFov or out.homeFov
end

-- Après la caméra du jeu : le mélange du dernier plan vers elle.
function FilmEaseWalls.After(dt: number)
	local out = current
	if out == nil then
		return
	end
	local camera = out.camera
	if Workspace.CurrentCamera ~= camera then
		stop(false)
		return
	end
	if camera.CameraType == Enum.CameraType.Scriptable then
		if out.given then
			stop(false) -- une autre cinématique a pris la caméra : elle décide
			return
		end
		out.wait += dt
		if out.wait > FilmEaseWalls.HoldMax then
			stop(true)
			return
		end
		camera.CFrame = out.from -- le dernier plan, en attendant que la caméra du jeu soit rendue
		camera.FieldOfView = out.fov
		return
	end
	out.given = true
	out.t += dt
	out.own = camera.CFrame
	out.ownFov = camera.FieldOfView
	if out.t >= FilmEaseWalls.Time then
		stop(true)
		return
	end
	local cf, fov = FilmEaseWalls.Blend(out.from, out.fov, camera.CFrame, camera.FieldOfView, out.t)
	camera.CFrame = cf
	camera.FieldOfView = fov
	local walls = out.walls
	local head = headPosition()
	if walls and head then
		FilmEaseWalls.Clear(walls, cf.Position, { head })
	end
end

-- Le film vient de finir (fermé : caméra d'avant rendue) : le retour en fondu commence. spec.walls : la séance de murs
-- du film, gardée jusqu'à la fin du retour. false : pas de retour (caméra d'avant posée, murs rendus), la coupe d'avant.
function FilmEaseWalls.Out(spec: { camera: Camera, from: CFrame, fov: number, home: CFrame, homeFov: number, walls: Walls? }): boolean
	stop(true)
	local out: Out = {
		camera = spec.camera,
		from = spec.from,
		fov = spec.fov,
		home = spec.home,
		homeFov = spec.homeFov,
		own = nil,
		ownFov = nil,
		given = false,
		t = 0,
		wait = 0,
		walls = spec.walls,
		connections = {},
	}
	current = out
	local ok = pcall(function()
		local base: number = Enum.RenderPriority.Camera.Value
		RunService:BindToRenderStep(BEFORE, base - 1, function()
			if not pcall(FilmEaseWalls.Before) then
				stop(true)
			end
		end)
		RunService:BindToRenderStep(AFTER, base + 3, function(dt: number)
			if not pcall(FilmEaseWalls.After, dt) then
				stop(true)
			end
		end)
	end)
	if not ok then
		stop(true)
		return false
	end
	pcall(function()
		local player = Players.LocalPlayer
		table.insert(out.connections, player.CharacterRemoving:Connect(function()
			stop(true)
		end))
		local humanoid = if player.Character then player.Character:FindFirstChildOfClass("Humanoid") else nil
		if humanoid then
			table.insert(out.connections, humanoid.Died:Connect(function()
				stop(true)
			end))
		end
	end)
	-- Cette image montre encore le dernier plan (le film vient de rendre la caméra d'avant).
	pcall(function()
		spec.camera.CFrame = spec.from
		spec.camera.FieldOfView = spec.fov
	end)
	return true
end

-- Fin tout de suite d'un retour en cours (nouvelle ouverture) : la caméra du jeu telle quelle.
function FilmEaseWalls.Cancel()
	stop(true)
end

-- État pour un banc ou la barre de commande.
function FilmEaseWalls.GetState(): { [string]: any }
	local out = current
	return {
		Active = out ~= nil,
		Given = if out then out.given else nil,
		T = if out then out.t else nil,
		Holding = if out and out.walls then out.walls.count else nil,
	}
end

return FilmEaseWalls
