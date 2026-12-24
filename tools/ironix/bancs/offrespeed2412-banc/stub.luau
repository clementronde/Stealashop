---------------------------------------------------------------- ajouts offrespeed2412
-- Le jeu de la passe (GameId), Studio ou serveur publié, et les fenêtres d'achat de gamepass notées (rien n'est acheté).
PROMPTS = {} -- { player, id }
for side, old in table.clone(games) do
	games[side] = setmetatable({
		GameId = OS_GAME,
		GetService = function(_, name)
			if name == "MarketplaceService" then
				return {
					PromptGamePassPurchase = function(_, player, id)
						table.insert(PROMPTS, { player = player, id = id })
					end,
				}
			elseif name == "RunService" and (OS_PASS == "publie" or OS_PASS == "publiecoupe") then
				return setmetatable({ IsStudio = function() return false end }, { __index = old:GetService(name) })
			end
			return old:GetService(name)
		end,
	}, { __index = old })
end
-- Séance neuve du même joueur : modules du client oubliés, écrans et écoutes retirés.
function forgetClient()
	table.clear(caches.client)
	for _, remote in ReplicatedStorage.Remotes:GetChildren() do
		if remote:IsA("RemoteEvent") then
			table.clear(remote.OnClientEvent.handlers)
		end
	end
end
