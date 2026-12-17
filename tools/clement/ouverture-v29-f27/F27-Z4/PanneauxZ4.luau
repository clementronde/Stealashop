-- Client et serveur. Les mêmes cellules sont sondées dans le repère du vrai maillage.
-- Aucune instance de collision ajoutée à Workspace. Les faces ouvertes restent ouvertes.
local V=Vector3.new
local function apart(p,h)
 return math.abs(p.X)>h.X or math.abs(p.Y)>h.Y or math.abs(p.Z)>h.Z
end
local function bounds(cf,h)
 return cf.XVector:Abs()*h.X+cf.YVector:Abs()*h.Y+cf.ZVector:Abs()*h.Z
end
local function separated(a,b,c,h,n)
 local d=h:Dot(n:Abs())
 local u,v,w=n:Dot(a),n:Dot(b),n:Dot(c)
 return math.min(u,v,w)>d or math.max(u,v,w)<-d
end
local function edge(a,b,c,h,e)
 return separated(a,b,c,h,V(0,e.Z,-e.Y)) or separated(a,b,c,h,V(-e.Z,0,e.X))
  or separated(a,b,c,h,V(e.Y,-e.X,0))
end
local function intersects(cell,rel,h)
 local tri=cell.tri
 for i=1,#tri,3 do
  local a,b,c=rel*tri[i],rel*tri[i+1],rel*tri[i+2]
  local lo=a:Min(b):Min(c)
  local hi=a:Max(b):Max(c)
  if lo.X>h.X or lo.Y>h.Y or lo.Z>h.Z or hi.X< -h.X or hi.Y< -h.Y or hi.Z< -h.Z then continue end
  if separated(a,b,c,h,(b-a):Cross(c-a)) then continue end
  if edge(a,b,c,h,b-a) or edge(a,b,c,h,c-b) or edge(a,b,c,h,a-c) then continue end
  return true
 end
 return false
end

local function decode(data,size)
 local enc=game:GetService("EncodingService")
 local buf=enc:DecompressBuffer(enc:Base64Decode(buffer.fromstring(data)),Enum.CompressionAlgorithm.Zstd)
 local out={}
 local at=0
 while at<buffer.len(buf) do
  local key=buffer.readu32(buf,at)
  local count=3*buffer.readu32(buf,at+4)
  at+=8
  assert(count>0 and at+6*count<=buffer.len(buf),"PanneauxZ4 données tronquées")
  local tri=table.create(count)
  local low,high=V(1e6,1e6,1e6),V(-1e6,-1e6,-1e6)
  for i=1,count do
   local p=V(buffer.readu16(buf,at),buffer.readu16(buf,at+2),buffer.readu16(buf,at+4))
   at+=6
   p=(p/65535-V(.5,.5,.5))*size
   tri[i]=p low=low:Min(p) high=high:Max(p)
  end
  table.insert(out,{id=tostring(key),tri=tri,center=(low+high)*.5,h=(high-low)*.5})
 end
 return out
end

-- Envelopper le scan R2 et renvoyer les mêmes quatre valeurs, plus les groupes visuels.
return function(shop,bag,scan,total,roots,indexed)
 if not shop:FindFirstAncestor("Zone_4") then return scan,total,roots,indexed end
 assert(bag and bag.Name=="SurfacesZ4","SurfacesZ4 absentes")
 local list,byPart={},{}
 local function probe(panel,cf,h)
   local p=panel.part
   if not p.Parent then return end
   local localBox=p.CFrame:ToObjectSpace(cf)
   local reach=bounds(localBox,h)
   if apart(localBox.Position,p.Size*.5+reach) then return end
   local rel=localBox:Inverse()
   local first
   for _,cell in panel.cells do
    if panel.removed[cell.id] or apart(localBox.Position-cell.center,reach+cell.h) then continue end
    if intersects(cell,rel,h) then
     panel.removed[cell.id]=true
     first=first or cell
    end
   end
   return first
 end
 local function refresh(history,delivered,drop)
  local model=shop:FindFirstChild("Maillages")
  local replay={}
  for i=#list,1,-1 do
   local p=list[i].part
   if not model or not p:IsDescendantOf(model) then
    byPart[p]=nil indexed[p]=nil
    if drop then drop(p) end
    table.remove(list,i)
   end
  end
  if not model then return replay end
  local dirty=false
  for _,p in model:GetDescendants() do
   if not p:IsA("MeshPart") or byPart[p] then continue end
   local id=p.MeshId:match("%d+$")
   local data=id and bag:FindFirstChild(id)
   if not data then
    if p.Position.Y>=1.1 and p.Transparency<.995 and id then error("SurfacesZ4 manquantes : "..p.Name) end
    continue
   end
   local panel={part=p,cells=decode(data.Value,p.Size),removed={},key=id}
   byPart[p]=panel
   indexed[p]=true
   table.insert(list,panel)
   dirty=true
   local latest
   for i=1,delivered or 0 do
    local hit=history[i]
    if hit.full then latest={panel=panel,full=true} break end
    local cell=probe(panel,hit.cf,hit.size*.5+V(.003,.003,.003))
    if cell then latest={panel=panel,cell=cell} end
   end
   if latest then table.insert(replay,latest) end
  end
  if dirty then table.sort(list,function(a,b) return a.key<b.key end) end
  return replay
 end
 refresh()
 local ended=false
 local function resolve(cf,size,forceFull)
  if ended then return end
  local hit=scan(cf,size,forceFull)
  if hit and hit.full then ended=true return hit end
  local hits,panels={},{}
  if hit then
   for _,p in hit.hits do if not byPart[p] then table.insert(hits,p) end end
  end
  local h=size*.5+V(.003,.003,.003)
  for _,panel in list do
   local first=probe(panel,cf,h)
   if first then
    table.insert(hits,panel.part)
    table.insert(panels,{panel=panel,cell=first})
   end
  end
  if #hits>0 then return {hits=hits,panels=panels,full=false,cf=cf,size=size} end
 end
 return resolve,total,roots,indexed,byPart,refresh
end
