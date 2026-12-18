local RESTORE=false -- true pour restaurer après vérification
assert(game.PlaceId==97573431489081 and game.GameId==10779757060 and not game:GetService("RunService"):IsRunning())
local box=game.ServerStorage.L976_LAB_374
local proto=box._PROTO_VFX011_ASTRA
assert(not workspace:FindFirstChild(proto.Name))
local json=""
for j=1,1000000,100000 do local v=box:FindFirstChild("Originals"..tostring(j)) if not v then break end json..=v.Value end
local rows=game:GetService("HttpService"):JSONDecode(json)
local lookup={}
for _,r in rows do lookup[r[1]]=r end
local count=0
for _,x in workspace.Map:GetDescendants() do
 local gui=x:IsA("SurfaceGui")
 if (gui and x.Parent:IsA("BasePart")) or x:IsA("Part") then
  local code=x:GetFullName().."@"..tostring((if gui then x.Parent else x).Position)
  local r=lookup[code]
  if r and not (r[2]=="ornament" and x.Name=="Gold" and x.Size.Magnitude>=1.6) then
   assert(not r[3] and (if gui then x.MaxDistance==tonumber(r[2]) else not x.CastShadow),code)
   r[3]=x count+=1
  end
 end
end
assert(count==#rows)
if RESTORE then
 for _,r in rows do if tonumber(r[2]) then r[3].MaxDistance=0 else r[3].CastShadow=true end end
 proto.Parent=workspace
 box.Parent=nil
end
return count
