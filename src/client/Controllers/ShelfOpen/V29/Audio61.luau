--!strict
-- L-953 / V29-Selection. Un routeur par ouverture, uniquement en DEV.
local function bind(universeId: number, folder: Instance?)
 if universeId ~= 10774974820 or not folder or not folder:IsA("Folder") or folder.Name ~= "SAS61AudioDev" then return nil end
 local ids: {[string]: string} = {}
 local seen: {[string]: boolean} = {}
 for _, key in {"I26_1","I26_2","I26_3","I26_4","I26_5","I26_6","I26_7","I26_8","I26_9","Common","Uncommon","Rare","Epic","Legendary","Mythic","Secret"} do
  local value = folder:GetAttribute(key)
  if type(value) ~= "string" or not string.match(value, "^rbxassetid://[1-9]%d*$") or seen[value] then return nil end
  ids[key] = value
  seen[value] = true
 end
 local Audio: any = {}
Audio.ids = table.freeze(ids)

function Audio.route(universe: number, enabled: boolean, result: any, rarity: string, ready: (string) -> boolean)
 if universe ~= 10774974820 or not enabled then return nil end
 local rank = 0
 local found = false
 for _, entry in result.Index do
  if entry.Zone == nil or entry.Zone == result.Zone then
   rank += 1
   if entry.Id == result.ItemId then
    found = true
    break
   end
  end
 end
 if not found then return nil end
 local count = math.clamp(rank, 4, if result.Weight >= 10 then 9 else 5)
 -- Décider au premier cran, puis garder le même timbre jusqu’au dernier.
 local spin: boolean? = nil
 local prize: string? = ids[rarity]
 local i = 0
 return function(name: string, original: string, gain: number): (string, number, number)
  if string.match(name, "^Roll[0-8]$") and i < count then
   if spin == nil then
    spin = true
    for j = 1, count do
     if not ready(ids["I26_" .. j]) then spin = false break end
    end
   end
   if not spin then return original, gain, 1 end
   -- La partition courte peut répéter Roll3. Les WAV sont précalés pour neuf crans.
   i += 1
   local src, dst = (i - 1) / 8, (i - 1) / (count - 1)
   return ids["I26_" .. i], 0.7 * 0.78 * (0.8 + 0.2 * dst) / (0.8 + 0.2 * src), 2 ^ (1.8 * (dst - src) / 12)
  end
  if name == "Prize" and prize and ready(prize) then return prize, gain, 1 end
  return original, gain, 1
 end
end

return table.freeze(Audio)
end

return table.freeze({bind = bind})
