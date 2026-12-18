local cam=workspace.CurrentCamera
local run=game:GetService("RunService")
local stats=game:GetService("Stats")
local views={{"Z1A",80.28,13,0,84.28,10,-75},{"Z1B",80.28,13,0,84.28,10,75},{"Z2A",233.66,13,0,237.66,10,-75},{"Z2B",233.66,13,0,237.66,10,75},{"Z3A",426.7,13,0,430.7,10,-75},{"Z3B",426.7,13,0,430.7,10,75},{"Z4A",639.2,13,0,643.2,10,-75},{"Z4B",639.2,13,0,643.2,10,75},{"Z5A",866.7,13,0,870.7,10,-75},{"Z5B",866.7,13,0,870.7,10,75},{"Z6A",1109.52,13,0,1113.52,10,-75},{"Z6B",1109.52,13,0,1113.52,10,75}}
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
  if ok then row[9]=tri.Sizes.Drawcalls row[10]=tri.Sizes.Triangles else row[9]=tostring(tri):sub(1,90) end
 end
 row[11]=tostring(cam.CFrame.Position) row[12]=tostring(cam.ViewportSize)
 out[v[1]]=row
end
for _,v in views do sample(v) end
return game:GetService("HttpService"):JSONEncode(out)
