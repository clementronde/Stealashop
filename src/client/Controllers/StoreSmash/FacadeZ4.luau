-- L-953. Substitution locale temporaire, liée à l'horloge de la séance.
return function(folder,byPart,fracture)
 local surface=require(script.Parent.SurfaceZ4)
 local active={}
 local stopped=false
 local function drop(p)
  local slot=active[p]
  if slot then
   slot.clear()
   if slot.masked then p.Transparency=slot.base end
   active[p]=nil
  end
 end
 local function stop()
  if stopped then return end
  stopped=true
  for p,slot in active do
   slot.clear()
   if slot.masked then p.Transparency=slot.base end
  end
  table.clear(active)
 end

 -- Détacher une facette réelle du panneau, même si le maillage complet mesure 150 studs.
 local function chip(p,cell,hit)
  local tri=cell.tri
  local index,area=0,0
  for i=1,#tri,3 do
   local d=(tri[i+1]-tri[i]):Cross(tri[i+2]-tri[i]).Magnitude
   if d>area then index,area=i,d end
  end
  if area<.05 then return end
  local a,b,c=tri[index],tri[index+1],tri[index+2]
  if (b-a).Magnitude>(c-b).Magnitude then a,c=c,a end
  if (c-a).Magnitude>(c-b).Magnitude then a,b=b,a end
  local z=(c-b).Unit
  local length=(a-b):Dot(z)
  if length<(c-b).Magnitude*.5 then b,c=c,b z=-z length=(a-b):Dot(z) end
  local normal=a-b-z*length
  if normal.Magnitude<.03 then return end
  local y=normal.Unit
  local q=Instance.new("WedgePart")
  q.Name="Face_"..p.Name
  q.Anchored=true q.CanCollide=false q.CanTouch=false q.CanQuery=false
  q.Size=Vector3.new(.23,normal.Magnitude,length)
  q.Color=p.Color q.Material=p.Material
  q.CFrame=p.CFrame*CFrame.fromMatrix((a+b)*.5,y:Cross(z),y,z)
  -- Source temporaire non rendue, seul le clone de Fragments entre dans la scène.
  local tmp=Instance.new("Folder")
  q.Parent=tmp
  fracture({cf=hit.cf,at=hit.at,hits={q},full=false})
  tmp:Destroy()
 end
 local function apply(panels,hit)
  if stopped then return end
  for i,rec in panels do
   local panel=rec.panel
   local p=panel.part
   if not p.Parent then continue end
   local slot=active[p]
   if not slot then
    slot={base=p.Transparency}
    active[p]=slot
    slot.update,slot.clear=surface(folder,p,panel.cells,function()
     if not stopped and p.Parent then
      slot.masked=true
      p.Transparency=1
     end
    end)
   end
   slot.update(panel.removed)
   if hit and i<=2 then chip(p,rec.cell,hit) end
  end
 end
 return apply,stop,drop
end
