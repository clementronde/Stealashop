-- ADAPT L-953 (1) : module du jeu (Shared/StoreSmash/Contacts, lu par StoreSmashService et, par Controllers/StoreSmash/Contacts, par Navire).
-- Copie de tools/clement/ouverture-v29-f27/F27/Contacts.luau (Clément, commit 7d24343a7f41dd031d871fee55f2c0888eba16c5, SHA-256
-- fins de ligne LF 99cbd5fa9866f2e8af725260fdc1e3c9711a426894cc0b1e324f9e5fa888a6ec). Toute ligne hors d'un bloc « ADAPT L-953 »
-- est la sienne (banc l953casse) ; dans un bloc, les lignes « --| » sont les siennes, les autres les remplacent.
--!nocheck
-- FIN ADAPT
-- F16. Read-only spatial index. Include decorative non-query geometry, never other shops.
local V=Vector3.new
local function roots(shop)
 local result={shop}
-- ADAPT L-953 (4) : décor hors du modèle trouvé par un tag et l'attribut StoreId (Config/StoreSmash), plus par les noms en dur de huit magasins
--|  local zone=shop:FindFirstAncestor("Zone_"..shop.Name:sub(8,8))
--|  local id=shop.Name:sub(10)
--|  local function add(o) if o then table.insert(result,o) end end
--|  local function sub(o,key) return o and o:FindFirstChild(key) end
--|  local function prefix(o,key)
--|   if o then for _,p in o:GetChildren() do if p.Name:sub(1,#key)==key then add(p) end end end
--|  end
--|  if id=="Superette" or id=="Kiosque" then
--|   local north=id=="Superette"
--|   add(sub(zone,north and "CoqueNord" or "CoqueSud"))
--|   if north then add(sub(zone,"ChateauDEau")) end
--|   prefix(sub(zone,"Arriere_Magasins"),north and "Flanc_MINIMART_" or "Flanc_KIOSK_")
--|  elseif id=="MagasinNord" or id=="MagasinSud" then
--|   add(sub(sub(zone,"Z3_Symboles"),id:sub(8)))
--|  elseif id=="UfoMart" or id=="Lab51" then
--|   add(sub(sub(zone,"Retouches_02"),"Magasin_"..id))
--|   add(sub(sub(zone,"Retouches_04"),id))
--|   prefix(sub(zone,"Retouches_05"),id.."_Panneau_")
--|  elseif id=="Olympus" or id=="Sparte" then
--|   prefix(sub(sub(zone,"Retouches"),"Facades"),id.."_")
--|   add(sub(sub(zone,"Retouches_03"),id=="Sparte" and "Facade_Sparte" or "Temple_Olympus"))
--|  end
 local cfg=require(game:GetService("ReplicatedStorage").Shared.Config.StoreSmash)
 local id=shop:GetAttribute(cfg.DecorStoreAttribute) or shop.Name
 for _,o in game:GetService("CollectionService"):GetTagged(cfg.DecorTag) do
  if o:GetAttribute(cfg.DecorStoreAttribute)==id and not o:IsDescendantOf(shop) and o:IsDescendantOf(workspace) then table.insert(result,o) end
 end
-- FIN ADAPT
 return result
end
local function extent(cf,h)
 return cf.XVector:Abs()*h.X+cf.YVector:Abs()*h.Y+cf.ZVector:Abs()*h.Z
end
local function apart(d,h) return d.X>h.X or d.Y>h.Y or d.Z>h.Z end
local function intersects(cf,h,e,rec)
 local delta=cf.Position-rec.cf.Position
 if apart(delta:Abs(),e+rec.ext) then return false end
 local rel=rec.cf:ToObjectSpace(cf)
 if apart(rel.Position:Abs(),rec.h+extent(rel,h)) then return false end
 local rev=rel:Inverse()
 if apart(rev.Position:Abs(),h+extent(rev,rec.h)) then return false end
 -- Cross axes of the two boxes complete the separating-axis test.
 for _,a in {Vector3.xAxis,Vector3.yAxis,Vector3.zAxis} do
  for _,b in {rel.XVector,rel.YVector,rel.ZVector} do
   local n=a:Cross(b)
   if math.abs(n:Dot(rel.Position))>n:Abs():Dot(rec.h)+rel:VectorToObjectSpace(n):Abs():Dot(h)+.0001 then return false end
  end
 end
 return true
end
return function(shop)
 local parts,seen={},{}
 local all=roots(shop)
 local function index(o)
  if not o:IsA("BasePart") or seen[o] then return end
  local path=o:GetFullName()
  if path:find("Voisin_Hub_Pierre_80_PanCoupe",1,true) or path:find(".GuardPatrol",1,true) or path:find(".ShelfSlots",1,true) or o==shop.Bounds then return end
  if (o.Name=="Floor" or o.Position.Y<1.1 and (o.Name:lower():find("sol") or path:find(".FloorTiles",1,true) or o.Size.X*o.Size.Z>80)) then return end
  if o.Transparency>=.995 and not (o:FindFirstChildWhichIsA("Decal") or o:FindFirstChildWhichIsA("LayerCollector") or o:FindFirstChildWhichIsA("Light") or o:FindFirstChildWhichIsA("ParticleEmitter",true)) then return end
  seen[o]=true
  local cf,h=o.CFrame,o.Size*.5
  local e=extent(cf,h)
  -- A single hollow hull / facade mesh bounding the entire shop has no solid interior.
  local shell=(o:IsA("MeshPart") or o:IsA("UnionOperation")) and e.X>22 and (e.Z>18 or e.Y>3)
  local skip=shell or o==shop.Window or o:IsDescendantOf(shop.WindowFractured) or o==shop.WindowFractured or o.Name=="Shutter" or o.Name=="Bouchon_Porte"
  table.insert(parts,{o=o,cf=cf,h=h,ext=e,skip=skip})
 end
 for _,root in all do index(root) for _,p in root:GetDescendants() do index(p) end end
 local total=#parts
 local collapsed=false
 local function scan(cf,size)
  if collapsed then return end
  local h=size*.5
  local e=extent(cf,h)
  local p=shop.Bounds.CFrame:PointToObjectSpace(cf.Position)
  local span=extent(shop.Bounds.CFrame:ToObjectSpace(cf),h)
  local full=span.X>=shop.Bounds.Size.X*.5+math.abs(p.X) and span.Y>=shop.Bounds.Size.Y*1.25 and math.abs(p.Z)<shop.Bounds.Size.Z*.5+span.Z and math.abs(p.Y)<shop.Bounds.Size.Y*.5+span.Y
  local hits={}
  for i=#parts,1,-1 do
   local r=parts[i]
   if full or (not r.skip and intersects(cf,h,e,r)) then
    table.insert(hits,r.o)
    parts[i]=parts[#parts] parts[#parts]=nil
   end
  end
  if full then collapsed=true end
  if #hits>0 or full then return {hits=hits,full=full,cf=cf,size=size} end
 end
 return scan,total,all,seen
end
