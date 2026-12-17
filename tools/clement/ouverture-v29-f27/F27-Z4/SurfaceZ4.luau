-- L-953. Triangles locaux en studs. Une session, une source, aucune écriture sur la coque.
-- Construire avant son masquage. L'appelant garde la main sur le retour de l'original.
local function wedge(a,b,c,emit)
 local ab,ac,bc=b-a,c-a,c-b
 if ab.Magnitude>bc.Magnitude and ab.Magnitude>=ac.Magnitude then
  a,c=c,a
 elseif ac.Magnitude>bc.Magnitude then
  a,b=b,a
 end
 local axis=c-b
 local span=axis.Magnitude
 if span<.001 then return end
 local z=axis/span
 local t=math.clamp((a-b):Dot(z),0,span)
 local height=a-(b+z*t)
 local h=height.Magnitude
 if h<.001 then return end
 local y=height/h
 local x=y:Cross(z)
 -- Le dos (+Z) est le côté haut du prisme. Les deux dos se rejoignent au pied.
 if t>=.001 then emit(CFrame.fromMatrix((a+b)*.5,x,y,z),h,t) end
 if span-t>=.001 then emit(CFrame.fromMatrix((a+c)*.5,-x,y,-z),h,span-t) end
end

-- Limite commune à toutes les façades du client, y compris si plusieurs sessions démarrent.
local spent,resetPending=0,false
local function reserve(cost)
 if spent+cost>192 then return false end
 if not resetPending then
  resetPending=true
  task.defer(function()
   task.wait()
   spent=0
   resetPending=false
  end)
 end
 spent+=cost
 return true
end

return function(parent,source,cells,onReady)
 local cf=source.CFrame
 local alpha=source.Transparency
 local name="Surface_"..source.Name
 local color,material,variant=source.Color,source.Material,source.MaterialVariant
 local closed,requested,ready,building=false,false,false,false
 local removed={}
 local root=Instance.new("Folder")
 root.Name=name
 local panels={}
 local mesh,part
 local faceIds={}
 local function dress(p)
  p.Anchored=true
  p.CanCollide=false
  p.CanTouch=false
  p.CanQuery=false
  p.CastShadow=false
  p.Color=color
  p.Material=material
  p.MaterialVariant=variant
  p.Transparency=alpha
 end

 local function reveal()
  if closed or ready then return end
  root.Parent=parent
  ready=true
  if onReady then onReady() end
 end
 -- En l'absence des API de maillage, borner la dépense sur les grandes peaux.
 -- Une plaquette orientée selon la plus grande face de chaque cellule.
 local function plate(tri,panel)
  local best,origin,x,y,z=0
  for i=1,#tri,3 do
   local a,b,c=tri[i],tri[i+1],tri[i+2]
   local u=b-a
   local n=u:Cross(c-a)
   if n.Magnitude>best then
    best=n.Magnitude
    origin=a x=u.Unit z=n.Unit y=z:Cross(x)
   end
  end
  if best<=1e-6 then return end
  local basis=CFrame.fromMatrix(origin,x,y,z)
  local lo,hi=Vector3.one*1e6,-Vector3.one*1e6
  for _,v in tri do
   local q=basis:PointToObjectSpace(v)
   lo=lo:Min(q) hi=hi:Max(q)
  end
  local p=Instance.new("Part")
  dress(p)
  local sz=hi-lo
  p.Size=Vector3.new(sz.X,sz.Y,math.clamp(sz.Z,.04,.45))
  p.CFrame=cf*basis*CFrame.new((lo+hi)*.5)
  p.Parent=panel
 end
 local function makePanel(cell)
  local panel=Instance.new("Folder")
  panel.Name=tostring(cell.id)
  panels[cell.id]=panel
  local function emit(localCF,h,d)
   local p=Instance.new("WedgePart")
   dress(p)
   p.Size=Vector3.new(.003,h,d)
   p.CFrame=cf*localCF
   p.Parent=panel
  end
  local tri=cell.tri
  if #cells>48 or #tri>18 then
   while not reserve(1) do
    task.wait()
    if closed or part or removed[cell.id] or panels[cell.id]~=panel then return end
   end
   plate(tri,panel)
   panel.Parent=root
   return
  end
  for i=1,#tri,3 do
   while not reserve(2) do
    task.wait()
    if closed or part or removed[cell.id] or panels[cell.id]~=panel then return end
   end
   wedge(tri[i],tri[i+1],tri[i+2],emit)
  end
  panel.Parent=root
 end
 local function releasePanels()
  for _,p in panels do p:Destroy() end
  table.clear(panels)
 end
 local function fallback()
  for _,cell in cells do
   local p=panels[cell.id]
   if removed[cell.id] and p then p:Destroy() panels[cell.id]=nil end
  end
  if building then return end
  building=true
  task.defer(function()
   repeat
    local missing=false
    for _,cell in cells do
     if closed or part then building=false return end
     if not removed[cell.id] and not panels[cell.id] then
      makePanel(cell)
      missing=true
     end
    end
   until not missing
   building=false
   if not closed and not part then reveal() end
  end)
 end
 local function releaseMesh()
  if part then part:Destroy() part=nil end
  if mesh then mesh:Destroy() mesh=nil end
  table.clear(faceIds)
 end
 local function syncFaces()
  for _,cell in cells do
   local ids=faceIds[cell.id]
   if removed[cell.id] then
    if ids then
     for _,id in ids do mesh:RemoveFace(id) end
     faceIds[cell.id]=nil
    end
   elseif not ids then
    -- Un panneau déjà enlevé revient : reconstituer selon le nouvel état complet.
    return false
   end
  end
  part.Parent=root
  releasePanels()
  return true
 end
 local preparing=true
 local function render()
  if part then
   local ok,done=pcall(syncFaces)
   if ok and done then reveal() return end
   releaseMesh()
  end
  if not preparing then fallback() end
 end
 local function prepare()
  if closed or #cells==0 then return end
  local assets=game:GetService("AssetService")
  mesh=assets:CreateEditableMesh()
  if not mesh then return end
  local lo,hi=Vector3.one*math.huge,-Vector3.one*math.huge
  for _,cell in cells do
   for _,v in cell.tri do lo=lo:Min(v) hi=hi:Max(v) end
  end
  if lo.X>hi.X then releaseMesh() return end
  local center=(lo+hi)*.5
  local count=0
  for _,cell in cells do
   local ids={}
   faceIds[cell.id]=ids
   local tri=cell.tri
   for i=1,#tri,3 do
    local a,b,c=tri[i]-center,tri[i+1]-center,tri[i+2]-center
    if (b-a):Cross(c-a).Magnitude<1e-6 then continue end
    -- Aucun sommet partagé entre faces : conserver les facettes du modèle.
    table.insert(ids,mesh:AddTriangle(mesh:AddVertex(a),mesh:AddVertex(b),mesh:AddVertex(c)))
    count+=1
    if count%512==0 then
     task.wait()
     if closed then return end
    end
   end
  end
  if count==0 then releaseMesh() return end
  local built=assets:CreateMeshPartAsync(Content.fromObject(mesh),{
   CollisionFidelity=Enum.CollisionFidelity.Box
  })
  if closed then built:Destroy() return end
  part=built
  dress(part)
  part.CastShadow=source.CastShadow
  part.Name=name
  part.CFrame=cf*CFrame.new(center)
 end
 task.defer(function()
  local ok=pcall(prepare)
  preparing=false
  if closed then return end
  if not ok then releaseMesh() end
  if requested then render() end
 end)
 local function update(state)
  if closed then return end
  requested=true
  removed=table.clone(state)
  render()
 end
 local function clear()
  if closed then return end
  closed=true
  releaseMesh()
  releasePanels()
  root:Destroy()
 end
 return update,clear
end
