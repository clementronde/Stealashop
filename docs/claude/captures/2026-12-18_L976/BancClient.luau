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
 task.wait(.85)
 local data={}
 for i=1,48 do
  run.Heartbeat:Wait()
  local s={stats.SceneDrawcallCount,stats.SceneTriangleCount,stats.ShadowsDrawcallCount,stats.ShadowsTriangleCount,stats.UI3DDrawcallCount,stats.RenderCPUFrameTime*1000,stats.RenderGPUFrameTime*1000,stats.FrameTime*1000}
  for j,x in s do data[j]=data[j] or {} table.insert(data[j],x) end
 end
 local row={}
 for j,x in data do table.sort(x) table.insert(row,math.round(x[24]*1000)/1000) end
 if client then
  local ok,tri=pcall(function() return game:GetService("SceneAnalysisService"):GetTriangleCompositionAsync() end)
  if ok then row[9]=tri.Sizes.Drawcalls row[10]=tri.Sizes.Triangles row[13]={} for _,d in tri.Children do row[13][d.Name]={d.Sizes.Drawcalls,d.Sizes.Triangles} end else row[9]=tostring(tri):sub(1,90) end
 end
 row[11]=tostring(cam.CFrame.Position) row[12]=tostring(cam.ViewportSize)
 row[14]=math.round(game.Lighting.ClockTime*100)/100 row[15]=#workspace:GetDescendants() out[v[1]]=row
end
for _,v in views do if v[1]~="Neige" then sample(v) end end
return game:GetService("HttpService"):JSONEncode(out)
