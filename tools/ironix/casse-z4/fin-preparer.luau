end)()
local zone=workspace.Map.Zone_4
if next(TAILLES) then
 local list,found={},{}
 for _,shop in zone:GetChildren() do
  local m=shop:FindFirstChild("Maillages")
  if not (m and shop:FindFirstChild("Bounds") and shop:FindFirstChild("Window")) then continue end
  for _,p in m:GetDescendants() do
   if not p:IsA("MeshPart") or p.Transparency>=.995 or p.Position.Y<1.1 then continue end
   local id=p.MeshId:match("%d+$")
   local d=id and TAILLES[id]
   assert(d,"maillage absent de tailles-dev.txt : "..p:GetFullName())
   if found[id] then continue end
   found[id]=true
   table.insert(list,{Name=p.Name,MeshId=p.MeshId,MeshContent=p.MeshContent,Transparency=0,Position=Vector3.new(0,10,0),
    Size=Vector3.new(d[1],d[2],d[3]),MeshSize=Vector3.new(d[4],d[5],d[6]),IsA=function(_,c) return c=="MeshPart" end})
  end
 end
 for id in TAILLES do assert(found[id],"maillage du DEV absent de cette place : "..id) end
 local model={GetDescendants=function() return list end}
 local shop={FindFirstChild=function(_,n) return if n=="Maillages" then model else true end}
 zone={GetChildren=function() return {shop} end}
end
local bag,cellules=preparer(zone)
local entries=#bag:GetChildren()
assert(entries==30 and cellules==1984,`Réexaminer les maillages de cette version : {entries} entrées, {cellules} cellules`)
local data,total={},0
for _,v in bag:GetChildren() do data[v.Name]=v.Value total+=#v.Value end
bag:Destroy()
_G.SAS_SurfacesZ4=data
return `SurfacesZ4 : {entries} entrées, {cellules} cellules, {total} caractères`
