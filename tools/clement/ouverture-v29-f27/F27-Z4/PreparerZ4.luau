-- Préparation unique en Édition sur une copie de la carte. Renvoie un dossier sans parent.
-- Ni écriture dans la place, ni téléchargement en partie, ni publication de maillage.
local V=Vector3.new
local function clip(poly,axis,d)
 local left,right={},{}
 local a=poly[#poly]
 local da=a[axis]-d
 for _,b in poly do
  local db=b[axis]-d
  if da*db<0 then
   local cross=a:Lerp(b,da/(da-db))
   table.insert(left,cross)
   table.insert(right,cross)
  end
  if db<=0 then table.insert(left,b) end
  if db>=0 then table.insert(right,b) end
  a,da=b,db
 end
 return left,right
end

local function bake(part,mesh)
 local span=part.Size
 local scale=span/part.MeshSize
 local center=mesh:GetCenter()
 local cells={}
 local function vertex(p)
  -- 16 bits par axe, en fraction de la pièce initiale.
  local v=(p/span+V(.5,.5,.5))*65535
  return string.pack("<I2I2I2",math.clamp(math.round(v.X),0,65535),
   math.clamp(math.round(v.Y),0,65535),math.clamp(math.round(v.Z),0,65535))
 end
 local area,clipped=0,0
 local function slice(poly,i,key)
  if #poly<3 then return end
  if i==4 then
   local block=cells[key] or {}
   for j=3,#poly do
    local a,b,c=poly[1],poly[j-1],poly[j]
    local surface=(b-a):Cross(c-a).Magnitude*.5
    if surface>1e-6 then
     clipped+=surface
     table.insert(block,vertex(a)..vertex(b)..vertex(c))
    end
   end
   if #block>0 then cells[key]=block end
   return
  end
  local axis=({"X","Y","Z"})[i]
  local extent=span[axis]
  local count=math.ceil(extent/10)
  local width=extent/count
  local low,high=math.huge,-math.huge
  for _,p in poly do low=math.min(low,p[axis]) high=math.max(high,p[axis]) end
  local from=math.clamp(math.floor((low+.5*extent)/width),0,count-1)
  local to=math.clamp(math.floor((high+.5*extent)/width),0,count-1)
  -- Une face coplanaire appartient à une seule cellule.
  for k=from,to-1 do
   local a,b=clip(poly,axis,(k+1)*width-.5*extent)
   slice(a,i+1,key*64+k)
   poly=b
   if #poly<3 then return end
  end
  slice(poly,i+1,key*64+to)
 end
 local positions={}
 for _,id in mesh:GetVertices() do positions[id]=(mesh:GetPosition(id)-center)*scale end
 for _,face in mesh:GetFaces() do
  local ix=mesh:GetFaceVertices(face)
  local a,b,c=positions[ix[1]],positions[ix[2]],positions[ix[3]]
  area+=(b-a):Cross(c-a).Magnitude*.5
  slice({a,b,c},1,0)
 end
 assert(area>0 and math.abs(area-clipped)<area*.0005,part.Name.." aire")
 local keys={}
 for k in cells do table.insert(keys,k) end
 table.sort(keys)
 local raw={}
 for _,k in keys do
  local faces=cells[k]
  table.insert(raw,string.pack("<I4I4",k,#faces)..table.concat(faces))
 end
 local enc=game:GetService("EncodingService")
 local buf=enc:CompressBuffer(buffer.fromstring(table.concat(raw)),Enum.CompressionAlgorithm.Zstd,7)
 return buffer.tostring(enc:Base64Encode(buf)),#keys
end

return function(zone,filter)
 assert(not game:GetService("RunService"):IsRunning(),"Édition uniquement")
 local folder=Instance.new("Folder")
 folder.Name="SurfacesZ4"
 local n=0
 for _,shop in zone:GetChildren() do
  local model=shop:FindFirstChild("Maillages")
  if not model or not shop:FindFirstChild("Bounds") or not shop:FindFirstChild("Window") then continue end
  for _,p in model:GetDescendants() do
   if not p:IsA("MeshPart") or p.Transparency>=.995 or p.Position.Y<1.1 then continue end
   if filter and not filter(p) then continue end
   local id=p.MeshId:match("%d+$")
   assert(id,p.Name)
   if folder:FindFirstChild(id) then continue end
   local mesh=assert(game:GetService("AssetService"):CreateEditableMeshAsync(p.MeshContent,{FixedSize=true}))
   local ok,data,count=pcall(bake,p,mesh)
   mesh:Destroy()
   assert(ok,p.Name.." "..tostring(data))
   local entry=Instance.new("StringValue")
   entry.Name=id entry.Value=data entry.Parent=folder
   n+=count
  end
 end
 return folder,n
end
