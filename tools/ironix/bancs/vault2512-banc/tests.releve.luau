--!nocheck
-- Relevé, sans rien vérifier : les attributs Vault* que posent les vrais FortuneTowerService et EventTopService, dans l'ordre, pour un
-- coffre annoncé, posé, puis cassé 20 s plus tard. Rejoué par le banc annonces2512 (partie « coffre ») chez un client. Une ligne
-- « R <s depuis la commande> <nom> <valeur> » ; heures en écart (« @ »), place : « V », retiré : « - ».
advance(1)
local from = Workspace:GetServerTimeNow()
for _, name in { "VaultZone", "VaultPosition", "VaultSpawnedAt", "VaultEndsAt", "VaultHP", "VaultMaxHP" } do
	Workspace:GetAttributeChangedSignal(name):Connect(function()
		local value = Workspace:GetAttribute(name)
		local text = if value == nil then "-" elseif name == "VaultPosition" then "V" elseif string.sub(name, -2) == "At" then `@{value - from}` else tostring(value)
		print(`R {Workspace:GetServerTimeNow() - from} {name} {text}`)
	end)
end
spawnVault()
advance(20)
FT.Force("Open")
flush()
advance(3)
check(true, "relevé fini")
