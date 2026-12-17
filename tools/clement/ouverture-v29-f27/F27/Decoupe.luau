-- Authoritative road rubble, made from the current store, not saved in the place.
local geo=game:GetService("GeometryService")
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
return function(folder,shop,frame,stats)
 local rng=Random.new(158)
 local list={}
 local planes={}
 local function fragment(p,t,sites,limit)
  if not p or not p:IsA("BasePart") then return end
  local ok,cells=pcall(function() return geo:FragmentAsync(p,sites,{SplitApart=false}) end)
  if not ok then stats.failed+=1 return end
  local made=0
  for _,cell in cells do
   local q=cell.Instance
   if not q then continue end
   if made>=limit or q.Size.Magnitude>29 or q.Size.Magnitude<.8 then q:Destroy() continue end
   made+=1
   q:ClearAllChildren()
   for _,tag in q:GetTags() do q:RemoveTag(tag) end
   q.Name="Eclat_"..p.Name
   q:SetAttribute("SourceF15",p.Name)
   q.Anchored=true q.CanTouch=false q.CanQuery=false q.CanCollide=false q.CastShadow=false
   local i=#list+1
   local d=if i%2==0 then -1 else 1
   local z=if i%3==0 then rng:NextNumber(24,38) else rng:NextNumber(39,62)
   local x=d*rng:NextNumber(10,31)
   local size=q.Size
   local flat=if size.Z<size.Y and size.Z<size.X then R(-math.pi*.5,0,0) elseif size.X<size.Y then R(0,0,math.pi*.5) else CFrame.identity
   local angle=R(0,rng:NextNumber(-3,3),0)*flat
   local dest=frame*R(0,0,0)*C(x,math.min(size.X,size.Y,size.Z)*.5+.05,z)*angle
   if p==shop.Window then q.Color=Color3.fromRGB(142,224,255) q.Transparency=.33 end
   table.insert(list,{p=q,from=q.CFrame,to=dest,at=t+rng:NextNumber(0,.15),life=rng:NextNumber(1.32,1.93),height=rng:NextNumber(7,15),spin=d*rng:NextNumber(.6,2.1),back=1.24+.25*(i%11)})
  end
  if made>0 then stats[p.Name]=made end
 end
 local glass=shop.Window
 local sites={}
 for i=-3,3 do for j=-1,1 do
  table.insert(sites,glass.CFrame*V((i+rng:NextNumber(-.24,.24))*glass.Size.X/7,(j+rng:NextNumber(-.27,.27))*glass.Size.Y/3,0))
 end end
 fragment(glass,6.6,sites,9)
 local rail=shop:FindFirstChild("ENV_Z2_Navire_BalustradeBoisClair")
 local roof=shop:FindFirstChild("Plafond",true)
 if roof and not roof:IsA("BasePart") then roof=roof:FindFirstChildWhichIsA("BasePart",true) end
 local function strip(p,t,limit)
  if not p or not p:IsA("BasePart") then return end
  local pts={}
  for i=-6,6 do for j=-3,3 do
   table.insert(pts,p.CFrame*V((i+rng:NextNumber(-.21,.21))*p.Size.X/13,0,(j+rng:NextNumber(-.29,.29))*p.Size.Z/7))
  end end
  fragment(p,t,pts,limit)
 end
 strip(rail,5.5,6)
 if not (roof and roof:IsA("BasePart")) then
  local group=shop:FindFirstChild("Roof") or shop:FindFirstChild("Facade")
  if group then for _,p in group:GetDescendants() do
   if p:IsA("Part") and p.Transparency<.95 and p.Size.X>12 and p.Size.Z>8 then roof=p break end
  end end
 end
 strip(roof,4.08,5)
 stats.total=#list
 for _,q in list do q.base=q.p.Transparency q.p.Transparency=1 q.p.Parent=folder end
 local last=-1
 return function(t,age)
  if t-last<1/30 then return end
  last=t
  for _,q in list do
   if t<q.at or q.done or (q.landed and age<q.back) then continue end
   local k=math.clamp((age-q.back)/.54,0,1)
   local u=math.clamp((t-q.at)/q.life,0,1)*(1-k*k*(3-2*k))
   local f=math.sin(math.pi*u)*q.spin
   q.p.CFrame=(q.from:Lerp(q.to,u)+V(0,4*u*(1-u)*q.height,0))*R(f*.3,f,f*.4)
   q.p.Transparency=q.base
   if u>=1 then q.landed=true end
   if k>=1 then q.done=true q.p:Destroy() end
  end
 end
end
