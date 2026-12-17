-- Instantiate before masking the originals. Frame +Z points into the street.
return function(folder,shop,frame)
 local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
 local abs=math.abs
 local stage=Instance.new("Folder")
 stage.Name="FragmentsOriginaux"
 stage.Parent=folder
 local function ease(u) u=math.clamp(u,0,1) return u*u*(3-2*u) end
 local groups,used={},{}
 local budget=70
 local function bounds(cf,sz)
  return (cf.RightVector:Abs()*sz.X+cf.UpVector:Abs()*sz.Y+cf.LookVector:Abs()*sz.Z)*.5
 end
 local function add(src,at,x,z,rotation,back,glass,cut)
  local pieces={}
  local low,high=Vector3.one*1e6,-Vector3.one*1e6
  for _,o in src do
   if budget==0 then break end
   if not o:IsA("BasePart") or not o.Archivable or (not glass and o.Transparency>=.995) then continue end
   local p=o:Clone()
   if not p then continue end
   for _,child in p:GetChildren() do
    if child:IsA("SurfaceAppearance") or child:IsA("Decal") or child:IsA("DataModelMesh") then
     child:ClearAllChildren()
    else child:Destroy() end
   end
   for _,tag in p:GetTags() do p:RemoveTag(tag) end
   p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
   p.LocalTransparencyModifier=0
   if glass then p.Transparency=.28 end
   if cut=="emblem" then
    if p.Size.X>15 and p:IsA("Part") then p.Size=V(14,p.Size.Y,p.Size.Z) end
   elseif cut then
    local old=p.Size
    p.Size=V(old.X/cut.n,old.Y,old.Z)
    p.CFrame*=C((cut.i-(cut.n+1)*.5)*p.Size.X,0,0)
   end
   local cf=frame:ToObjectSpace(p.CFrame)
   local r=bounds(cf,p.Size)
   low=low:Min(cf.Position-r) high=high:Max(cf.Position+r)
   table.insert(pieces,{part=p,cf=cf,alpha=p.Transparency})
   used[o]=true budget-=1
  end
  if #pieces==0 then return end
  local center=(low+high)*.5
  local function footprint(rot)
   local bottom,width=1e6,0
   for _,q in pieces do
    local cf=rot*(q.cf-center)
    local extent=bounds(cf,q.part.Size)
    width=math.max(width,abs(cf.X)+extent.X)
    bottom=math.min(bottom,cf.Y-extent.Y)
   end
   return bottom,width
  end
  local bottom,width=footprint(rotation)
  if width>13 then
   rotation=R(0,math.pi*.43,0)*rotation
   bottom,width=footprint(rotation)
  end
  x=math.sign(x)*math.max(abs(x),width+7.8)
  for _,q in pieces do q.cf-=center end
  table.insert(groups,{items=pieces,home=C(center),land=C(x,.045-bottom,z)*rotation,
   at=at,life=.91+z*.016,side=math.sign(x),height=glass and 12 or 7,back=back})
 end
 local parts=shop:GetDescendants()
 local function key(o)
  return o:GetFullName().."|"..tostring(o.Position).."|"..tostring(o.Size)
 end
 local sign,glass,furniture,lamps,other={},{},{},{},{}
 local board=shop:FindFirstChild("SignPart")
 local broken=shop:FindFirstChild("WindowFractured")
 for _,p in parts do
  if not p:IsA("BasePart") or p==board then continue end
  local path=p:GetFullName():lower()
  local list
  if broken and p:IsDescendantOf(broken) then
   if p.Size.Magnitude<12 then list=glass end
  elseif p.Transparency<.995 then
   if path:find("enseigne_pirate") or path:find("signage") then list=sign
   elseif p.Size.Magnitude<15 and p.Size.Magnitude>.85 then
    if path:find("lantern") or path:find("lamp") then list=lamps
    elseif path:find("etagere") or path:find("gondol") or path:find("shelf") then list=furniture
    elseif path:find("decor") or path:find("comptoir") then list=other end
   end
  end
  if list then table.insert(list,p) end
 end
 for _,list in {sign,glass,furniture,lamps,other} do
  local names={}
  for _,p in list do names[p]=key(p) end
  table.sort(list,function(a,b) return names[a]<names[b] end)
 end
 -- A planar fascia can break along its long axis without stretching a sculpted mesh.
 if board and board:IsA("BasePart") then
  local n=if board:IsA("Part") and board.Size.X>20 then math.clamp(math.ceil(board.Size.X/11),2,6) else 1
  for i=1,n do
   local d=i%2==0 and 1 or -1
   add({board},6.6+i*.021,d*(13+i),26+3*i,R(-math.pi*.5,0,d*.27*i),3.49+.07*i,false,{i=i,n=n})
  end
 end
 if #sign<=32 then
  local crest={}
  for _,p in sign do
   if math.abs(frame:PointToObjectSpace(p.Position).X)<7 then table.insert(crest,p) end
  end
  add(crest,6.60,-16,40,R(-.52,.23,-.11),3.71,false,"emblem")
 end
 local function scatter(list,count,at,back,isGlass)
  local n=math.min(count,#list)
  for i=1,n do
   local p=list[1+math.floor((i-1)*#list/n)]
   local d=i%2==0 and 1 or -1
   if used[p] then continue end
   local pos=frame:PointToObjectSpace(p.Position)
   if pos.Z< -82 or abs(pos.X)>75 then continue end
   local rx=if p.Size.Y>p.Size.Z then -math.pi*.5 else 0
   add({p},at+i*.019,d*(10+i*7%14),12+((i*11+math.floor(100*at))%26),
    R(rx,d*i*.49,d*.12),back+(i%5)*.084,isGlass)
  end
 end
 scatter(glass,5,6.60,3.35,true)
 scatter(lamps,5,6.75,1.52,false)
 scatter(furniture,8,6.77,1.67,false)
 scatter(other,5,6.82,1.43,false)
 return function(t,age)
  for _,g in groups do
   if t<g.at or g.done then continue end
   if age>=g.back+.49 then
    for _,q in g.items do q.part:Destroy() end
    g.done=true
    continue
   end
   if g.settled and age<g.back then continue end
   local u=math.clamp((t-g.at)/g.life,0,1)
   local lift=ease((age-g.back)/.49)
   local v=u
   local w=4*v*(1-v)
   local cf=frame*(g.home:Lerp(g.land,v)+V(0,w*g.height,0))*R(.48*w,g.side*w*.34,g.side*w*.96)
   for _,q in g.items do
    q.part.CFrame=cf*q.cf-V(0,2.5*lift,0)
    q.part.Transparency=q.alpha+(1-q.alpha)*ease(lift*2.35)
    if not q.part.Parent then q.part.Parent=stage end
   end
   g.settled=u==1
  end
 end
end
