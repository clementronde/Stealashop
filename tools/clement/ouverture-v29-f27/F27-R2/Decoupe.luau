-- L-953. Découpe locale synchrone d'une pièce effectivement touchée.
-- Les maillages conservent leurs proportions. Une face texturée ne répète pas son dessin.
local V,C=Vector3.new,CFrame.new
local function clone(p,board)
 local q=p:Clone()
 if not q then return end
 for _,o in q:GetChildren() do
  if o:IsA("Decal") or o:IsA("SurfaceAppearance") or o:IsA("DataModelMesh") then
   o:ClearAllChildren()
  elseif board and o:IsA("SurfaceGui") then
   o.Adornee=q
   o.Active=false
  else o:Destroy() end
 end
 for _,o in q:GetDescendants() do
  if o:IsA("LuaSourceContainer") or o:IsA("Sound") or o:IsA("ObjectValue") then
   o:Destroy()
  else
   for _,tag in o:GetTags() do o:RemoveTag(tag) end
   if o:IsA("GuiButton") then o.Interactable=false end
  end
 end
 for _,tag in q:GetTags() do q:RemoveTag(tag) end
 q.Anchored=true q.CanTouch=false q.CanQuery=false q.CanCollide=false q.CastShadow=false
 q.LocalTransparencyModifier=0
 q.Name=(board and "EnseigneTombee_" or "Eclat_")..p.Name
 return q
end

return function(p,hit,limit,board)
 local out={}
 if limit<=0 or not p.Parent or not p.Archivable or not p:IsA("BasePart") then return out end
 if p.Transparency>=.995 and not (board and p:FindFirstChildWhichIsA("SurfaceGui")) then return out end
 local size=p.Size
 local longest=math.max(size.X,size.Y,size.Z)
 local block=p:IsA("Part") and p.Shape==Enum.PartType.Block and not p:FindFirstChildWhichIsA("DataModelMesh")
 local plain=block and not board and not p:FindFirstChildWhichIsA("Decal")
 if not board and not plain and longest>25 then return out end
 local axis=if longest==size.X then Vector3.xAxis elseif longest==size.Y then Vector3.yAxis else Vector3.zAxis
 local n=if plain then math.min(limit,math.clamp(math.ceil(longest/7),1,4)) else 1
 local cut=size
 local offset=Vector3.zero
 if plain then
  -- Plaque large : détacher seulement le voisinage du point de contact.
  cut=size:Min(V(13,13,13)+axis*(n*7-13))
  local range=(size-cut)*.5
  offset=p.CFrame:PointToObjectSpace(hit.cf.Position):Max(-range):Min(range)
 end
 for i=1,n do
  local q=clone(p,board)
  if not q then break end
  if plain then
   local length=cut:Dot(axis)/n
   q.Size=cut-axis*((n-1)*length)
   q.CFrame=p.CFrame*C(offset+axis*((i-(n+1)*.5)*length))
  end
  table.insert(out,q)
 end
 return out
end
