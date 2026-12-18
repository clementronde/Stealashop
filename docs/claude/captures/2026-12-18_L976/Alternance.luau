local map=workspace.Map
local walls={Vitre=true,Vitre_Arc=true,Tableau=true,Tableau_Arc=true,Cle=true,Meneau=true,Store=true,Jambage=true,Appui=true,Linteau=true}
local function category(x)
 if not x:IsA("Part") or not x.Anchored or x.Transparency~=0 or x.CastShadow or #x:GetTags()>0 then return end
 local s=x.Size
 if x:IsDescendantOf(map.Hub.Garden) then
  if x.Name=="Fence" and s.Magnitude<3 then return "fence" end
  if x.Name=="Trunk" and s.Magnitude<3 and x.Parent.Name=="ENV_Nature_Tree_Oak" and x.Position.Y>x.Parent:GetPivot().Position.Y+1 then return "branch" end
  if x.Name=="Petals" or (x.Name=="Gold" and s.Magnitude<1.6) then return "ornament" end
 elseif x:IsDescendantOf(map.Zone_1.CoqueSud) or x:IsDescendantOf(map.Zone_1.CoqueNord) then
  if walls[x.Name] and math.min(s.X,s.Y,s.Z)<.46 and s.Magnitude<4 then return "front" end
 elseif x:IsDescendantOf(map.Hub.Shops) and x.Name=="GoldEdge" and s.Magnitude<1.7 then return "edging" end
end
local function limit(x)
 if not x:IsA("SurfaceGui") then return end
 if x.Name=="Ring" and x.MaxDistance==240 then return 240 end
 if x.Name:match("^LabelGui_") and x.MaxDistance==160 then return 160 end
 if x.Parent.Name=="BladeBoard" and x.MaxDistance==340 then return 340 end
 if x.Name=="SG_NextZone" then return 1600 end
end
local a={} local edits={} for _,x in map:GetDescendants() do local k=category(x) local d=limit(x) if (k and k~="ornament") or d then local z=k or tostring(d) a[z]=(a[z] or 0)+1 table.insert(edits,{x,d}) end end
assert(#edits==1900)
local function set(old)
 for _,p in edits do if p[2] then p[1].MaxDistance=if old then 0 else p[2] else p[1].CastShadow=old end end
end
local cam=workspace.CurrentCamera
local run=game:GetService("RunService")
local stats=game:GetService("Stats")
local views={{"Hub",-82,25,-7,14,2,0},{"Parcelle",-100,11,22,-159,5,15},{"Rue",85,13,-4,82,9,-111},{"Kiosque",75,7,-73,51,5,-104},{"Jardin",-204,11,-185,-237,5,-205},{"Vitrine",70,8,90,52,4,106},{"Neige",420,15,0,440,8,86}}
local out={}
local client=run:IsRunning()
local function sample(v)
 cam.CameraType=if client then Enum.CameraType.Scriptable else Enum.CameraType.Fixed
 cam.FieldOfView=70
 cam.CFrame=CFrame.lookAt(Vector3.new(v[2],v[3],v[4]),Vector3.new(v[5],v[6],v[7]))
 cam.Focus=CFrame.new(v[5],v[6],v[7])
 task.wait(.48)
 local data={}
 for i=1,36 do
  run.Heartbeat:Wait()
  local s={stats.SceneDrawcallCount,stats.SceneTriangleCount,stats.ShadowsDrawcallCount,stats.ShadowsTriangleCount,stats.UI3DDrawcallCount,stats.RenderCPUFrameTime*1000,stats.RenderGPUFrameTime*1000,stats.FrameTime*1000}
  for j,x in s do data[j]=data[j] or {} table.insert(data[j],x) end
 end
 local row={}
 for j,x in data do table.sort(x) table.insert(row,math.round(x[18]*1000)/1000) end

 out[v[1]]=row
end
local r={}
local ok,e=pcall(function()
for _,v in views do
 if v[1]=="Hub" or v[1]=="Rue" or v[1]=="Jardin" or v[1]=="Vitrine" then
 local z={} r[v[1]]=z
 for _,old in {false,true,true,false,true,false,false,true} do set(old) sample(v) table.insert(z,out[v[1]]) end
 end
end end)
set(false)
assert(ok,tostring(e))
out=r
return game:GetService("HttpService"):JSONEncode(out)
