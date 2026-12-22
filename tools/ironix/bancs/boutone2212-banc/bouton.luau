---------------------------------------------------------------- banc boutone2212 (22/12)
local ON = MODE == "on"
print(`== Banc boutone2212 ({MODE})`)
do
	local key = "shared/Config/Features.luau"
	local src = SOURCES[key]
	assert(string.find(src, "\tPromptDynamic = false,\n", 1, true) and string.find(src, "\tPromptDynamicDev = true,\n", 1, true), "interrupteurs absents")
	if ON then
		SOURCES[key] = string.gsub(src, "\tPromptDynamic = false,\n", "\tPromptDynamic = true,\n")
	end
end
GuiServiceStub.GetGuiInset = function()
	return Vector2.new(0, 58), Vector2.new(0, 0)
end

-- Instances : TextBounds (un demi-TextSize par lettre), Changed des invites, Destroying, appuis comptés.
local HOLDS = { Begin = 0, End = 0 }
do
	local index, newindex = InstanceMT.__index, InstanceMT.__newindex
	local destroy = index(new("Folder"), "Destroy")
	InstanceMT.__index = function(self, key)
		local class = rawget(self, "_class")
		if key == "TextBounds" then
			return Vector2.new(#self.Text * self.TextSize * 0.5, self.TextSize)
		elseif key == "Destroy" then
			return function(target)
				for _, d in target:GetDescendants() do
					d.Destroying:Fire()
				end
				target.Destroying:Fire()
				destroy(target)
			end
		elseif class == "ProximityPrompt" and key == "InputHoldBegin" then
			return function() HOLDS.Begin += 1 end
		elseif class == "ProximityPrompt" and key == "InputHoldEnd" then
			return function() HOLDS.End += 1 end
		end
		return index(self, key)
	end
	InstanceMT.__newindex = function(self, key, value)
		newindex(self, key, value)
		if rawget(self, "_class") == "ProximityPrompt" and key ~= "Parent" then
			self.Changed:Fire(key)
		end
	end
end

local ROOTS = { shared = { ReplicatedStorage, "Shared" }, client = { StarterPlayerScripts, "Client" } }
local MODULES, keys = {}, {}
for key in SOURCES do
	table.insert(keys, key)
end
table.sort(keys, function(a, b) return a < b end)
for _, key in keys do
	local parts = string.split(key, "/")
	local current = ROOTS[parts[1]][1]
	current = current:FindFirstChild(ROOTS[parts[1]][2]) or folder(current, ROOTS[parts[1]][2])
	for i = 2, #parts - 1 do
		current = current:FindFirstChild(parts[i]) or folder(current, parts[i])
	end
	MODULES[key] = moduleScript(current, (string.gsub(parts[#parts], "%.luau$", "")), key)
end

---------------------------------------------------------------- monde
local terrain = new("Terrain", { Name = "Terrain" }, Workspace)
-- Écran 1000 × 600, 40 px par stud, centre de l'écran sur (0, 3) du monde.
local CAMERA = { ViewportSize = Vector2.new(1000, 600), Z = 10 }
function CAMERA.WorldToViewportPoint(self, p)
	return Vector3.new(500 + p.X * 40, 300 - (p.Y - 3) * 40, self.Z), self.Z > 0
end
rawget(Workspace, "_props").CurrentCamera = CAMERA
local ui = folder(folder(ReplicatedStorage, "Assets"), "UI")
local player = new("Player", { Name = "Ironix", UserId = 1 }, Players)
Players.LocalPlayer = player
local playerGui = new("PlayerGui", { Name = "PlayerGui" }, player)
local character = new("Model", { Name = "Ironix" }, Workspace)
local root = new("Part", { Name = "HumanoidRootPart", Size = Vector3.new(2, 2, 1) }, character)
player.Character = character
local function stand(x, y, z)
	root.CFrame = CFrame.new(x, y, z)
end
local TOUCH, KEYS, PAD = Enum.ProximityPromptInputType.Touch, Enum.ProximityPromptInputType.Keyboard, Enum.ProximityPromptInputType.Gamepad
local NATIVE = 0 -- invites que Roblox dessinerait lui-même
local function show(prompt, inputType)
	if prompt.Style ~= Enum.ProximityPromptStyle.Custom then
		NATIVE += 1
	end
	PPS.PromptShown:Fire(prompt, inputType or KEYS)
end
local function hide(prompt)
	PPS.PromptHidden:Fire(prompt)
end
local function guis()
	local holder = playerGui:FindFirstChild("ProximityPrompts")
	return if holder then holder:GetChildren() else {}
end
local function anchors()
	return #terrain:GetChildren()
end
local function same(a, b, eps)
	return a ~= nil and (a - b).Magnitude <= (eps or 1e-3)
end
local function opacity(gui) -- celle de la touche (jamais cachée pendant l'appui)
	return 1 - gui:FindFirstChild("Key", true).TextTransparency
end
local function rectOf(gui) -- rectangle à l'écran (px), comme le moteur
	local at = CAMERA:WorldToViewportPoint(gui.Adornee.Position)
	local w, h = gui.Size.X.Offset, gui.Size.Y.Offset
	local x, y = at.X + gui.SizeOffset.X * w, at.Y - gui.SizeOffset.Y * h
	return x - w / 2, y - h / 2, x + w / 2, y + h / 2
end

-- Colis du rayon : invite sur ShelfSlot_01 (0 ; 1,875 ; 0), colis de 2,6 × 1,5 × 1,8 posé dessus (mesures de la place).
local store = new("Model", { Name = "STORE_Z1_Kiosque" }, Workspace)
local shelf = new("Part", { Name = "Place_106", Size = Vector3.new(6, 0.5, 6), CFrame = CFrame.new(0, 1.625, 0) }, store)
local slot = new("Attachment", { Name = "ShelfSlot_01", Position = Vector3.new(0, 0.25, 0) }, shelf)
local box = new("Model", { Name = "BOX_Common" }, store)
new("Part", { Name = "Body", Size = Vector3.new(2.6, 1.5, 1.8), CFrame = CFrame.new(0, 2.625, 0) }, box)
box.WorldPivot = CFrame.new(0, 1.875, 0)
addTag(box, "ShelfBox")
local function newPrompt(parent, props)
	local prompt = new("ProximityPrompt", props or {})
	prompt.Parent = parent
	return prompt
end
local open = newPrompt(slot, { Name = "GrabPrompt", ActionText = "Open", ObjectText = "Common Box", HoldDuration = 1, MaxActivationDistance = 20 })

local controller = requireModule(MODULES["client/Controllers/PromptDynamicController.luau"], "client")
controller.Start()
stand(0, 3, 6)
local late = newPrompt(new("Part", { Name = "Counter", Size = Vector3.new(4, 3, 2), CFrame = CFrame.new(20, 1.5, 0) }, Workspace), { Name = "WeaponShopPrompt", ActionText = "Shop", MaxActivationDistance = 20 })

if not ON then
	print("\n== Coupé : les invites de Roblox, exactement comme avant")
	check(open.Style == Enum.ProximityPromptStyle.Default and late.Style == Enum.ProximityPromptStyle.Default, "style des invites jamais touché")
	show(open)
	show(late, TOUCH)
	step(0.5)
	check(NATIVE == 2, "les deux invites dessinées par Roblox")
	check(#guis() == 0 and playerGui:FindFirstChild("ProximityPrompts") == nil, "aucun dessin du code")
	check(anchors() == 0, "aucun point d'accroche dans Workspace.Terrain")
	check(#HEARTBEAT.handlers == 0 and #PPS.PromptShown.handlers == 0 and #Workspace.DescendantAdded.handlers == 0, "aucune connexion")
	summary()
	return
end

print("\n== 1. Prise en charge")
check(open.Style == Enum.ProximityPromptStyle.Custom, "invite déjà là : style Custom")
check(late.Style == Enum.ProximityPromptStyle.Custom, "invite créée plus tard : style Custom")
check(open.MaxActivationDistance == 20 and open.HoldDuration == 1 and open.Enabled == true and open.Parent == slot, "portée, maintien, Enabled et place de l'invite inchangés")
check(#HEARTBEAT.handlers == 0, "aucune invite montrée : rien par image")

print("\n== 2. Le colis du rayon : point le plus proche, rejoint en douceur")
show(open)
step(1 / 60)
local gui = guis()[1]
check(NATIVE == 0 and #guis() == 1 and #HEARTBEAT.handlers == 1, "une invite, une seule fonction par image")
check(same(gui.Adornee.Position, Vector3.new(0, 3, 0.9)), `devant le colis, à hauteur du joueur (lu {gui.Adornee.Position})`)
check(gui.AlwaysOnTop == true and gui.Name == "Prompt", "devant tout le décor")
check(gui:FindFirstChild("Action", true).Text == "Open" and gui:FindFirstChild("Object", true).Text == "Common Box" and gui:FindFirstChild("Key", true).Text == "E", "Open, Common Box, E")
stand(6, 3, 0)
step(1 / 60)
check(gui.Adornee.Position.X > 0 and gui.Adornee.Position.X < 1.29, "joueur de l'autre côté : elle glisse")
step(0.12)
check((gui.Adornee.Position - Vector3.new(1.3, 3, 0)).Magnitude < 0.1, "au nouveau point en 0,12 s environ")
step(1)
check(same(gui.Adornee.Position, Vector3.new(1.3, 3, 0)), "exactement sur le côté du colis")
box:PivotTo(CFrame.new(0, 1.875, -1))
step(1)
check(same(gui.Adornee.Position, Vector3.new(1.3, 3, -0.1)), `colis déplacé : elle suit (lu {gui.Adornee.Position})`)
box:PivotTo(CFrame.new(0, 1.875, 0))

print("\n== 3. Taille et opacité selon la distance (portée 20 : 8, 14, 20 studs)")
local function at(d, height, alpha, label)
	stand(d, 1.875, 0)
	step(0.5)
	check(near(gui.Size.Y.Offset, height, 0.01) and near(opacity(gui), alpha, 0.006), `{label} : {height} px, opacité {alpha} (lu {gui.Size.Y.Offset}, {opacity(gui)})`)
end
at(5, 72, 1, "5 studs")
at(8, 72, 1, "8 studs")
at(11, 61.2, 0.875, "11 studs")
at(14, 50.4, 0.75, "14 studs")
at(17, 44, 0.55, "17 studs (jamais moins de 44 px)")
at(20, 44, 0.35, "20 studs")
check(gui:FindFirstChild("Object", true).TextSize == 11, "texte jamais sous 11 px")
open.MaxActivationDistance = 7.5
at(3, 72, 1, "portée 7,5 : 3 studs")
at(5.25, 50.4, 0.75, "portée 7,5 : 5,25 studs")
at(7.5, 44, 0.35, "portée 7,5 : au bout")
open.MaxActivationDistance = 20
stand(0, 3, 6)
step(0.5)
-- 72 (touche) + « Common Box » 10 lettres × 7 px + 15 de marge.
check(near(gui.Size.X.Offset, 157, 0.01), `largeur d'après le texte : 157 px (lu {gui.Size.X.Offset})`)

print("\n== 4. Maintien")
open.PromptButtonHoldBegan:Fire()
step(0.25)
local ringR = gui:FindFirstChild("RingRight", true).Ring
local ringL = gui:FindFirstChild("RingLeft", true).Ring
check(ringR.Visible and not ringL.Visible and near(ringR.UIGradient.Rotation, 90, 1), `quart du maintien : anneau à 90° (lu {ringR.UIGradient.Rotation})`)
check(near(gui:FindFirstChild("Action", true).TextTransparency, 1, 1e-6) and opacity(gui) > 0.99, "pendant l'appui : le texte s'efface, la touche reste (comme Roblox)")
step(0.5)
check(ringL.Visible and near(ringL.UIGradient.Rotation, 270, 1), "trois quarts : 270°")
open.PromptButtonHoldEnded:Fire()
step(0.55)
check(not ringR.Visible and not ringL.Visible and near(gui:FindFirstChild("Action", true).TextTransparency, 0, 1e-6), "relâchée : anneau vide, texte revenu")
open.Triggered:Fire()
step(0.2)
check(near(opacity(gui), 0, 1e-6), "déclenchée, touche tenue : cachée")
open.TriggerEnded:Fire()
step(0.15)
check(opacity(gui) > 0.99, "touche lâchée : revenue")
open.ActionText = "Smash it"
open.ObjectText = ""
step(1 / 30)
check(gui:FindFirstChild("Action", true).Text == "Smash it" and gui:FindFirstChild("Object", true).Visible == false, "textes changés en route")

print("\n== 5. Sortie, retour, fin")
hide(open)
step(0.09)
check(#guis() == 1 and opacity(gui) > 0.4 and opacity(gui) < 0.6, `à mi-sortie (0,09 s) : la moitié (lu {opacity(gui)})`)
show(open)
step(1 / 60)
gui = guis()[1]
check(#guis() == 1 and opacity(gui) > 0.4, "montrée de nouveau pendant la sortie : pas de clignotement")
step(0.2)
check(opacity(gui) > 0.99, "entrée en 0,10 s")
hide(open)
step(0.25)
check(#guis() == 0 and anchors() == 0 and #HEARTBEAT.handlers == 0, "sortie : tout est retiré, plus rien par image")

print("\n== 6. Doigt, manette, clic")
show(open, TOUCH)
step(0.2)
gui = guis()[1]
local hit = gui:FindFirstChild("Hit")
local finger = { UserInputType = Enum.UserInputType.Touch, UserInputState = Enum.UserInputState.Begin }
check(hit ~= nil and gui.Active == true and gui:FindFirstChild("KeyIcon", true).Visible and not gui:FindFirstChild("Key", true).Visible, "au doigt : toute l'invite s'appuie, icône du doigt")
hit.InputBegan:Fire(finger)
check(HOLDS.Begin == 1 and HOLDS.End == 0, "doigt posé : InputHoldBegin")
hit.InputEnded:Fire(finger)
check(HOLDS.Begin == 1 and HOLDS.End == 1, "doigt levé : InputHoldEnd")
hit.InputBegan:Fire(finger)
hide(open)
check(HOLDS.Begin == 2 and HOLDS.End == 2, "cachée pendant l'appui : appui relâché, une fois")
step(0.3)
show(open, PAD)
step(0.1)
gui = guis()[1]
check(gui:FindFirstChild("KeyIcon", true).Image == "img/ButtonX" and gui:FindFirstChild("Hit") == nil, "manette : son bouton, rien à cliquer")
hide(open)
step(0.3)
late.ClickablePrompt = true
stand(20, 1.5, 4)
show(late)
step(0.1)
local counter = guis()[1]
check(counter ~= nil and counter:FindFirstChild("Hit") ~= nil, "ClickablePrompt : cliquable au clavier")
check(counter ~= nil and same(counter.Adornee.Position, Vector3.new(20, 1.5, 1)), "comptoir : devant sa pièce")
if counter == nil then
	summary() -- la suite a besoin des invites créées en route
	return
end
hide(late)
step(0.3)

print("\n== 7. Un objet, plusieurs invites (« Take » et le crochetage dessous)")
local item = new("Model", { Name = "ITM_Test" }, Workspace)
item:SetAttribute("ItemId", "Test")
local body = new("Part", { Name = "Body", Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(0, 3, 0) }, item)
new("Part", { Name = "Top", Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(0, 5, 0) }, item)
item.PrimaryPart = body
local point = new("Attachment", { Name = "PromptPoint" }, body)
local take = newPrompt(point, { ActionText = "Take", MaxActivationDistance = 20 })
local pick = newPrompt(body, { ActionText = "Lockpick", KeyboardKeyCode = Enum.KeyCode.F, UIOffset = Vector2.new(0, -72), MaxActivationDistance = 20 })
stand(0, 4.5, 5)
show(take)
show(pick)
step(0.3)
local a, b = guis()[1], guis()[2]
check(a.Adornee == b.Adornee and same(a.Adornee.Position, Vector3.new(0, 4.5, 1)), "un seul point, sur la boîte de tout l'objet")
local _, _, _, aBottom = rectOf(a)
local _, bTop = rectOf(b)
check(near(bTop, aBottom, 0.01), `crochetage juste sous « Take », sans le couvrir (lu {bTop}, {aBottom})`)
stand(0, 4.5, 16)
step(0.5)
_, _, _, aBottom = rectOf(a)
_, bTop = rectOf(b)
check(a.Size.Y.Offset < 60 and near(bTop, aBottom, 0.01), "pareil de loin, plus petites")

print("\n== 8. Bords de l'écran")
stand(0, 4.5, 5)
item:PivotTo(CFrame.new(-12.4, -8, 0))
step(1)
local x0 = math.min((rectOf(a)), (rectOf(b)))
local _, _, _, y1 = rectOf(b)
check(near(x0, 12, 0.05) and near(y1, 588, 0.05), `coin bas gauche : à 12 px des bords (lu {x0}, {y1})`)
_, _, _, aBottom = rectOf(a)
_, bTop = rectOf(b)
check(near(bTop, aBottom, 0.05), "les deux toujours l'une sous l'autre")
CAMERA.Z = -5
step(0.5)
check(near(a.SizeOffset.Y, 0, 0.01), "derrière la caméra : aucun écart")
CAMERA.Z = 10
hide(take)
hide(pick)
step(0.3)
check(#guis() == 0 and anchors() == 0, "les deux parties")

print("\n== 9. Anneau « HOLD » du tuto (écran au-dessus du monde)")
stand(0, 3, 6)
local gesture = new("ScreenGui", { Name = "UI_TutorialGesture", Enabled = true }, playerGui)
local froot = new("Frame", { Name = "Root" }, gesture)
-- Centre du colis à l'écran : (500 ; 315). Anneau de 104 px, main du clavier de 136 px (parts réelles de l'écran, 600 px de haut).
local ring = new("ImageLabel", { Name = "HoldRing" }, froot)
ring.AbsolutePosition, ring.AbsoluteSize = Vector2.new(448, 263 - 58), Vector2.new(104, 104)
local cursor = new("ImageLabel", { Name = "Cursor" }, froot)
cursor.AbsolutePosition, cursor.AbsoluteSize = Vector2.new(440, 276 - 58), Vector2.new(136, 136)
show(open)
step(0.3)
gui = guis()[1]
local _, _, _, bottom = rectOf(gui)
check(near(bottom, 255, 0.05), `clavier : au-dessus de l'anneau, 8 px d'écart (bas à {bottom}, anneau à 263)`)
ring.Visible = false
step(1)
_, _, _, bottom = rectOf(gui)
check(near(bottom, 336, 0.05), `anneau parti : de retour sur le colis (bas à {bottom})`)
ring.Visible = true
hide(open)
step(0.3)
show(open, TOUCH)
step(0.3)
gui = guis()[1]
_, _, _, bottom = rectOf(gui)
check(near(bottom, 336, 0.05), "au doigt : sous le doigt montré, pas déplacée")
gesture.Enabled = false
hide(open)
step(0.3)

print("\n== 10. Objet trop grand, présentoir, invite détruite, réapparition")
local wall = new("Part", { Name = "Wall", Size = Vector3.new(60, 20, 1), CFrame = CFrame.new(0, 10, -4) }, Workspace)
local far = newPrompt(wall, { MaxActivationDistance = 20 })
show(far)
step(0.1)
check(same(guis()[1].Adornee.Position, Vector3.new(0, 10, -4)), "façade de 60 studs : à son point d'origine")
wall:Destroy()
hide(far)
step(0.3)
check(#guis() == 0 and anchors() == 0, "objet détruit : tout est retiré")
local stand1 = new("Attachment", { Name = "DisplaySlot_01", Position = Vector3.new(2, 0.25, 0) }, shelf)
local place = newPrompt(stand1, { MaxActivationDistance = 20 })
show(place)
step(0.1)
check(same(guis()[1].Adornee.Position, Vector3.new(2, 1.875, 0)), "point posé exprès (présentoir) : gardé")
hide(place)
step(0.3)
show(open)
step(0.1)
open.PromptButtonHoldBegan:Fire()
step(0.2)
player.Character = nil
step(0.2)
check(#guis() == 1, "réapparition : sans personnage, pas d'erreur")
player.Character = character
open:Destroy()
step(0.3)
check(#guis() == 0 and anchors() == 0 and #HEARTBEAT.handlers == 0, "invite détruite pendant le maintien : tout est retiré")

print("\n== 11. Modèle BB_Prompt de Clément")
local bb = new("BillboardGui", { Name = "BB_Prompt", Size = UDim2.fromOffset(240, 90) }, ui)
local card = new("Frame", { Name = "Card", BackgroundTransparency = 0.5 }, bb)
new("TextLabel", { Name = "Key" }, card)
local holdBar = new("Frame", { Name = "HoldBar" }, card)
new("Frame", { Name = "HoldFill", Size = UDim2.fromScale(1, 1) }, holdBar)
local steal = newPrompt(body, { ActionText = "Steal", ObjectText = "Crown", HoldDuration = 2, MaxActivationDistance = 20 })
item:PivotTo(CFrame.new(0, 3, 0))
stand(0, 3, 5)
show(steal)
step(0.2)
check(guis()[1].Size.Y.Offset == 72, "sans Action : l'aspect de Roblox")
hide(steal)
step(0.3)
new("TextLabel", { Name = "Action" }, card)
show(steal)
step(0.2)
gui = guis()[1]
check(gui ~= bb and gui.Size.X.Offset == 240 and gui.Size.Y.Offset == 90 and gui.Card.Action.Text == "Steal" and gui.Card.Key.Text == "E", "copie de son modèle, à sa taille, textes écrits")
check(near(gui.Card.BackgroundTransparency, 0.5, 1e-6) and gui.Card.HoldBar.Visible == true, "sa transparence, sa barre de maintien")
steal.PromptButtonHoldBegan:Fire()
step(1)
check(near(gui.Card.HoldBar.HoldFill.Size.X.Scale, 0.5, 0.02), "HoldFill à la moitié après la moitié du maintien")
steal.PromptButtonHoldEnded:Fire()
stand(0, 3, 20)
step(1)
check(near(gui.Size.Y.Offset, 44, 0.01) and near(gui.Size.X.Offset, 117.333, 0.01) and near(gui.Card.HoldBar.HoldFill.Size.X.Scale, 0, 1e-6), "de loin : 44 px de haut, proportions gardées ; barre vidée")
steal.HoldDuration = 0
step(1 / 30)
check(gui.Card.HoldBar.Visible == false and bb.Card.Action.Text ~= "Steal", "sans maintien : barre cachée ; son modèle jamais modifié")
hide(steal)
step(0.3)
check(NATIVE == 0, "aucune invite dessinée deux fois")
check(not logHas("", "WARN", "client"), "aucun avertissement")
summary()
