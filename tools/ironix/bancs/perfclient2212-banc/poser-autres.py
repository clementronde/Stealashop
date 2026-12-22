# Lot perf-client (22/12) : pose les corrections proposées dans les fichiers des autres lots (voir
# agents-rapport/perf-client-2212.md). À lancer par le chef code à la racine du dépôt :
#   python tools/ironix/bancs/perfclient2212-banc/poser-autres.py
# Rien n'est écrit si un seul des textes attendus manque (fichier changé depuis). Fins de ligne CRLF gardées.
import io
A_ECRIRE = {}
C='src/client/Controllers/'
def ed(path, pairs):
    s=io.open(path,encoding='utf-8',newline='').read(); crlf='\r\n' in s
    s=s.replace('\r\n','\n')
    for a,b in pairs:
        assert s.count(a)==1,(path,a[:70],s.count(a)); s=s.replace(a,b)
    A_ECRIRE[path] = s.replace('\n','\r\n') if crlf else s
ed('src/shared/PerfLite.luau',[
("--   PerfLite.Hidden(on,","--   PerfLite.Scan(selector) -> { Instance }             instances du Workspace par QueryDescendants (ClientScanQuery)\n--   PerfLite.Hidden(on,"),
("-- Sphère (centre dans le repère",'''-- Lot perf-client (Cantin 22/12, Features.ClientScanQuery) : recherche dans toute la map faite par le moteur ; coupé ou
-- méthode absente : GetDescendants, comme avant. L'appelant refait toujours son propre test.
local scanOn: (() -> boolean)? = nil
function PerfLite.Scan(selector: string): { Instance }
	local read = scanOn or PerfLite.Watch("ClientScanQuery")
	scanOn = read
	if read() then
		local ok, found = pcall(function(): any
			return (workspace :: any):QueryDescendants(selector)
		end)
		if ok and type(found) == "table" then
			return found
		end
	end
	return workspace:GetDescendants()
end

-- Sphère (centre dans le repère''')])
def scan(f,shared,sel,call):
    ed(C+f,[('	for _, descendant in Workspace:GetDescendants() do\n		'+call,'''	-- Lot perf-client (22/12, ClientScanQuery) : recherche par le moteur ; PerfLite absent : toute la map, comme avant.
	local okScan, scanned = pcall(function(): any
		return (require((%s :: any):FindFirstChild("PerfLite")) :: any).Scan(%s)
	end)
	for _, descendant in (if okScan and type(scanned) == "table" then scanned else Workspace:GetDescendants()) :: { Instance } do
		%s'''%(shared,sel,call))])
scan('AmbienceController.luau','Shared','"Sound"','track(descendant)')
scan('PromptDynamicController.luau','Shared','"ProximityPrompt"','adopt(descendant)')
scan('ShelfBoxController.luau','ReplicatedStorage.Shared','"Highlight"','trackOutline(descendant)')
scan('OutlineController.luau','Shared','`Model, Highlight, #{WINDOW_NAME}, #{PLOT_DOOR_NAME}`','consider(descendant)')
ed(C+'RailAlertController.luau',[('''local function inventoryPending(now: number): boolean
	local inventory = InventoryState.Decode(localPlayer:GetAttribute(InventoryState.Attribute))
	for _, item in inventory.Items do
		if item.AntiTheft == true and item.Slot == nil then
			return true -- à poser au sol de sa boutique
		end
	end
''','''-- Lot perf-client (22/12, ClientRepeatLite) : inventaire relu seulement quand son texte change (refresh passe à chaque
-- changement d'attribut du joueur : vitesse, argent…).
local repeatLite: () -> boolean = function(): boolean
	return false
end
pcall(function()
	repeatLite = (require((Shared :: any):FindFirstChild("PerfLite")) :: any).Watch("ClientRepeatLite")
end)
local seenText: any = nil
local seenPending: boolean? = nil

-- Un objet sous antivol à poser au sol de sa boutique ?
local function antiTheftPending(): boolean
	local text = localPlayer:GetAttribute(InventoryState.Attribute)
	local known = seenPending
	if known ~= nil and text == seenText and repeatLite() then
		return known
	end
	local pending = false
	for _, item in InventoryState.Decode(text).Items do
		if item.AntiTheft == true and item.Slot == nil then
			pending = true
			break
		end
	end
	seenText, seenPending = text, pending
	return pending
end

local function inventoryPending(now: number): boolean
	if antiTheftPending() then
		return true
	end
''')])
ed(C+'CameraWallController.luau',[('''	local function step()
		local camera = Workspace.CurrentCamera
''','''	-- Lot perf-client (22/12, ClientRepeatLite) : filtre du premier rayon écrit seulement quand le personnage change.
	local repeatLite: () -> boolean = function(): boolean
		return false
	end
	pcall(function()
		repeatLite = (require((Shared :: any):FindFirstChild("PerfLite")) :: any).Watch("ClientRepeatLite")
	end)
	local filterReady = false -- le filtre écrit est celui du seul `filterOf`
	local filterOf: Instance? = nil

	local function step()
		local camera = Workspace.CurrentCamera
'''),('''			local filter = table.clone(base)
			for _, instance in ignored do
				table.insert(filter, instance)
			end
			params.FilterDescendantsInstances = filter
''','''			if not (repeatLite() and #ignored == 0 and filterReady and filterOf == character) then
				local filter = table.clone(base)
				for _, instance in ignored do
					table.insert(filter, instance)
				end
				params.FilterDescendantsInstances = filter
				filterReady, filterOf = #ignored == 0, character
			end
''')])

for path, texte in A_ECRIRE.items():
    io.open(path,'w',encoding='utf-8',newline='').write(texte)
print(len(A_ECRIRE), 'fichiers écrits')
