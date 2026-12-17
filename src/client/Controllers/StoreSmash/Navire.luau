-- Pirate breakaway rig. Local replicas, deterministic from the server clock.
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local hex=Color3.fromHex
local function ease(t) t=math.clamp(t,0,1) return t*t*(3-2*t) end
return function(folder,shop,builders,owner,frame,fragments,s)
 local rng=Random.new(1546)
 local function rand(a,b) return rng:NextNumber(a,b) end
 local room=shop:FindFirstChild('Salle_Z2')
 local pivot=Vector3.zero
 local pieces=fragments(folder,shop,frame)
 local timber={"713C26","914E2C","AA6435","56291D","CE8140","78432C"}
 local function wood() return timber[rng:NextInteger(1,#timber)] end
 local function part(n,size,col,mat,kind)
  local p=Instance.new(kind or "Part")
  p.Name=n p.Size=size p.Color=hex(col) p.Material=mat or Enum.Material.Wood
  p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
  p.Transparency=1 p.Parent=folder
  return p
 end
 local sign=shop:FindFirstChild("SignPart")
 local signAt
 local fallen
 if sign and sign:IsA("BasePart") and sign.Archivable and sign.Size.X>8 then
  fallen=sign:Clone()
  fallen:ClearAllChildren()
  for _,o in sign:GetChildren() do if o:IsA("SurfaceGui") or o:IsA("Decal") then
   local c=o:Clone() c.Parent=fallen
   if c:IsA("SurfaceGui") then c.Adornee=fallen c.Enabled=true end
  end end
  fallen.Name="EnseigneTombee" fallen.Anchored=true fallen.CanCollide=false fallen.CanTouch=false fallen.CanQuery=false
 end
 local signGui={}
 if sign then for _,o in sign:GetChildren() do if o:IsA("SurfaceGui") and o.Enabled then signGui[o]=true end end end
 local labels={}
 local shape=require(script.Parent.Volume)(s.item,s.mass,frame,s.effect)
 local scan=require(script.Parent.Contacts)(shop)
 local delivered,broken,collapse=0,0,nil
 local function accessories(p)
  for _,o in p:GetDescendants() do
   if (o:IsA("LayerCollector") or o:IsA("Light") or o:IsA("Beam") or o:IsA("ParticleEmitter") or o:IsA("Trail")) and o.Enabled then
    labels[o]=true o.Enabled=false
   end
  end
 end
 local targets,seen={},{}
 local groups={}
 local function target(o,at,restore)
  if seen[o] or not (o:IsA("BasePart") or o:IsA("Decal")) or o.Transparency>=.995 then return end
  seen[o]=true
  local rec={o=o,base=o.Transparency,at=at,back=restore}
  table.insert(targets,rec)
  local g=groups[at] or {}
  groups[at]=g
  table.insert(g,rec)
 end
 local function family(o,at,back)
  if not o then return end
  target(o,at,back)
  for _,p in o:GetDescendants() do target(p,at,back) end
 end
 -- The rehearsal simulates a previously opened window. No impact or work order for this pane.
 if s.auto then
  family(shop.Window,0,4.24)
  family(shop.WindowFractured,0,4.24)
 end
 local function restore(rec)
  local o=rec.o
  if rec.masked and o.Parent then o.Transparency=rec.base end
  rec.masked=false
 end
 local function updateGroups(t,age)
  for at,g in groups do
   if t>=at and not g.broken then
    g.broken=true
    for _,v in ipairs(g) do
     if v.o.Parent and v.o.Transparency==v.base then v.o.Transparency=1 v.masked=true end
    end
   end
   if g.broken and age>=g[1].back-.26 and not g.fixed then
    local u=ease((age-g[1].back+.26)/.34)
    for _,v in ipairs(g) do
     if v.masked and v.o.Parent then
      v.o.Transparency=1-u*(1-v.base)
      if u>=1 then v.o.Transparency=v.base v.masked=false end
     end
    end
    g.fixed=u>=1
   end
  end
 end
 local arcs,ruins={},{}
 local function toss(p,at,from,to,high,duration,back,fade)
  table.insert(arcs,{p=p,at=at,a=from,b=to,h=high,d=duration,back=back,spin=rand(1,3.2),fade=fade or 0})
 end
 local function wreck(n,pos,size,col,rot,back,mat)
  local p=part(n,size,col,mat)
  p.CFrame=frame*C(pos)*rot
  table.insert(ruins,{p=p,back=back})
 end
 -- Lift roof slabs about the outside edge, then break the boards away to either side.
 for side=-1,1,2 do
  if room then
  for i=1,7 do
   local z=-41+i*3.35
   local start=frame*C(V(side*8.15,14.45,z))
   local dest=frame*C(V(side*rand(20,33),rand(1,3),z+8))*R(.17,rand(-1,1),side*.37)
   toss(part("Plafond",V(16.2,.62,3.24),wood()),4.856+math.abs(i-4)*.026,start,dest,rand(10,15),1.22,2.99)
  end
  for i=1,5 do
   local start=frame*C(V(side*13,29+i*.78,-32+i*4))
   local dest=frame*C(V(side*rand(21,45),1.5,-i*4))*R(0,i,side*.36)
   toss(part("Pont",V(10+i,1.2,3.72),room and i%2==1 and "992F22" or wood()),6.29+i*.023,start,dest,rand(9,18),1.07,3.24)
  end
  -- Broken waterline, snapped ribs, jagged upright stumps and gold bands.
  for i=1,14 do
   local x=side*(15+i*3.25)
   local z=-3-(i/14)^3*15
   local height=rand(3.2,12.7)
   local tilt=side*rand(-.38,.47)
   wreck("Membrure",V(x,height*.5,z),V(2.5,height,2.95),wood(),R(.12,0,tilt),2.74)
   if i%2==0 then
    wreck("Bordage",V(x,2.3,z+1.6),V(8.7,3,1.04),"892921",R(.08,side*-.15,tilt*.56),2.49)
    wreck("Dorure",V(x,3.52,z+1.65),V(8.8,.46,1.2),"EEA745",R(.08,side*-.15,tilt*.56),2.49,Enum.Material.Metal)
   end
  end
  end
  for i=1,(room and 12 or 4) do
   local glass=i%2==0
   local sx=side*rand(1,22)
   local sz=glass and V(rand(1.05,3.15),.19,rand(1.45,3.45)) or V(rand(1.7,6.6),rand(.29,.64),rand(.55,1.38))
   local dest=V(side*rand(3.8,29),sz.Y*.6+rand(.06,.32),rand(1.25,18.3))
   local rot=R(rand(-.08,.08),rand(-3,3),rand(-.15,.15))
   local p=part(glass and "Eclat" or "Planche",sz,glass and "72DBFF" or wood(),glass and Enum.Material.Ice or Enum.Material.Wood,glass and "WedgePart" or "Part")
   toss(p,7.39+rand(0,.19),frame*C(V(sx,rand(3,19),-1)),frame*C(dest)*rot,glass and rand(8,19) or rand(2,9),rand(.78,1.49),.74+.25*(i%9),glass and .19 or 0)
  end
  for i=1,16 do
   local pos=V(side*rand(8,28),rand(.4,2.2),rand(-30,-3))
   toss(part("Etal",V(rand(2,8),.64,1.73),wood()),7.5+rand(0,.15),frame*C(V(side*rand(7,25),rand(3,8),-24)),frame*C(pos)*R(.24,rand(-2,2),rand(-.31,.31)),rand(3,9),rand(.63,1.18),1.49)
  end
 end
 -- A fallen mast and its broken crossbar mark the ship even from the corridor.
 if room then
 wreck("Mat",V(-14,6,-14),V(2.6,34,2.6),"663821",R(0,.13,1.21),2.74)
 wreck("Vergue",V(-22,8.8,-13),V(1.75,18,1.9),"B56D3E",R(.36,.3,-.24),2.74)
 for i=1,6 do wreck("Voile",V(-23+i*1.72,7.2-i*.57,-12),V(1.76,9-i*.53,.45),i%2==1 and "D64031" or "FBE2AE",R(.18,.15,-.27),2.49,Enum.Material.Fabric) end
 end
 local flashes={}
 for i=1,32 do
  local a=i*math.pi/16
  local p=part("Etincelle",V(.16,.76,.16),i%2==0 and "FFF6AE" or "FFFFFF",Enum.Material.Neon)
  table.insert(flashes,{p=p,x=math.cos(a),y=math.sin(a)})
 end
 local emitter={}
 local function puff(pos,at,size,count)
  local holder=part("Air",V(.2,.2,.2),"ffffff")
  holder.Position=frame*pos
  local fx=Instance.new("ParticleEmitter")
  fx.Texture="rbxasset://textures/particles/smoke_main.dds"
  fx.Lifetime=NumberRange.new(.54,1.05) fx.Speed=NumberRange.new(size*.46,size)
  fx.SpreadAngle=Vector2.new(90,90) fx.Rotation=NumberRange.new(-180,180)
  fx.RotSpeed=NumberRange.new(-47,47) fx.Rate=0 fx.LightInfluence=.25
  fx.Size=NumberSequence.new(size*.39,size*1.76)
  fx.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.78),NumberSequenceKeypoint.new(.27,.44),NumberSequenceKeypoint.new(1,1)})
  fx.Color=ColorSequence.new(hex("FFDFB1"),hex("F2EEE7"))
  fx.Parent=holder
  table.insert(emitter,{e=fx,at=at,count=count})
 end
 local stock=#arcs
 local function burst(hit,p)
  local h=p.Size*.5
  local m=p.CFrame:PointToObjectSpace(hit.cf.Position):Max(-h):Min(h)
  local pos=frame:PointToObjectSpace(p.CFrame*m)
  puff(pos,hit.at,4.7,9)
  local outside=pos.Z> -10
  for i=1,6 do
   local size=V(rand(.64,2.95),rand(.18,.57),rand(.52,1.56))
   local chip=part("Eclat_"..p.Name,size,p.Color:ToHex(),p.Material)
   local dest=pos+V(rand(-9,9),-pos.Y+size.Y*.6,outside and rand(6,23) or rand(-2,10))
   toss(chip,hit.at,frame*C(pos)*R(rand(-1,1),i,0),frame*C(dest)*R(.1,i,.11),rand(1,4),rand(.55,1.13),1.35+.24*i)
  end
 end
 -- Carry a piece of the actual surface out through each side of the impact.
 local torn={}
 local budget=0
 local lastTear=-1
 local function tear(hit)
  if budget>=14 or hit.at-lastTear<.21 then return end
  local surface,score=nil,0
  for _,p in hit.hits do
   if p==sign or p.Transparency>=.85 or not p.Archivable or p.Position.Y<3 then continue end
   local span=math.max(p.Size.X,p.Size.Y,p.Size.Z)
   if span<6 or (not p:IsA("Part") and span>21) then continue end
   local d=(p.Position-hit.cf.Position).Magnitude
   local rating=math.min(span,32)/(15+d)
   if rating>score then surface,score=p,rating end
  end
  if not surface then return end
  lastTear=hit.at
  local p=surface
  local h=p.Size*.5
  local q=p.CFrame:PointToObjectSpace(hit.cf.Position):Max(-h):Min(h)
  local base=frame:ToObjectSpace(p.CFrame)
  local side=base.Position.X>0 and 1 or -1
  local bisect=p:IsA("Part") and p.Shape==Enum.PartType.Block and math.max(p.Size.X,p.Size.Z)>8
  for i=1,bisect and 2 or 1 do
   local dir=bisect and (2*i-3) or side
   local copy=p:Clone()
   for _,o in copy:GetChildren() do
    if not (o:IsA("Decal") or o:IsA("SurfaceAppearance") or o:IsA("SpecialMesh")) then o:Destroy() end
   end
   copy.Name="Arrachement_"..p.Name
   copy.Anchored=true copy.CanCollide=false copy.CanTouch=false copy.CanQuery=false copy.CastShadow=false
   copy.LocalTransparencyModifier=0
   local cf=base
   if bisect then
    local x=math.abs(base.XVector.X)>math.abs(base.ZVector.X)
    local size=V(math.min(x and h.X or p.Size.X,12),math.min(p.Size.Y,10),math.min(x and p.Size.Z or h.Z,12))
    copy.Size=size
    local c=q+base:VectorToObjectSpace(V(dir*(x and size.X or size.Z)*.5,0,0))
    local free=h-size*.5
    cf=base*C(c:Max(-free):Min(free))
   end
   copy.CFrame=frame*cf copy.Parent=folder
   table.insert(torn,{p=copy,cf=cf,alpha=p.Transparency,at=hit.at,dir=dir,life=1.09+i*.105})
   budget+=1
  end
  folder:SetAttribute("Torn",budget)
 end
 local lastBurst=-10
 local function receive(hit)
  local localHit=scan(hit.cf,hit.size)
  if hit.full then
   collapse=hit.at
   for gui in signGui do labels[gui]=true end
  end
  broken+=hit.count
  if not localHit then return end
  localHit.at=hit.at
  tear(localHit)
  for i,p in localHit.hits do
   if p==sign then signAt=hit.at for gui in signGui do labels[gui]=true end end
   target(p,hit.at,2.7+math.clamp(p.Position.Y/13,0,1.45))
   accessories(p)
   for _,v in p:GetChildren() do if v:IsA("Decal") then target(v,hit.at,3.98) end end
   if not hit.full and hit.at-lastBurst>.14 and p.Transparency<.99 then
    burst(hit,p)
    lastBurst=hit.at
   end
  end
 end
 for d=-1,1,2 do
  puff(V(9*d,13,-24),4.87,6,12)
  puff(V(23*d,27,-25),6.29,11,15)
  puff(V(21*d,6,-1),7.39,12,16)
 end
 local cloud=require(script.Parent.Nuage)
 local updateBuilders
 local spectator
 local initialSmoke=#emitter
 local function step(t,age)
  while delivered<#s.impacts do
   local hit=s.impacts[delivered+1]
   if hit.at>t then break end
   receive(hit)
   delivered+=1
  end
  for i=#torn,1,-1 do
   local a=torn[i]
   local u=math.clamp((t-a.at)/a.life,0,1)
   if u>=1 or age>=0 then a.p:Destroy() table.remove(torn,i) continue end
   local v=1-(1-u)^2
   local dir=a.dir
   local lift=19*u*(1-u)-u*u*(a.cf.Y-1)
   local offset=V(dir*17*v,lift,3*v)
   a.p.CFrame=frame*(C(offset)*C(a.cf.Position)*R(-.85*v,.28*dir*v,-1.95*dir*v)*a.cf.Rotation)
   a.p.Transparency=a.alpha+(1-a.alpha)*ease((u-.61)/.39)
  end
  if collapse then pieces(t-collapse+6.6,age) end
  for gui in labels do if gui.Parent then gui.Enabled=age>4.21 end end
  updateGroups(t,age)
  if not owner and shape.score(t)>=2.05 and t<s.length then
   if not spectator then
    spectator=shape.model:Clone()
    for _,p in spectator:GetDescendants() do
     if p:IsA("BasePart") then p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
     elseif p:IsA("LuaSourceContainer") then p:Destroy() end
    end
    spectator.Parent=folder
   end
   local cf,size,k=shape.pose(t)
   spectator:ScaleTo(shape.scale*k)
   local dist=(workspace.CurrentCamera.CFrame.Position-cf.Position).Magnitude
   local opacity=ease((size.Magnitude*.5/math.max(.1,dist)-.65)/.49)
    if s.street then opacity=ease((t-10.69)/.39) end
   for _,p in spectator:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier=opacity end end
   spectator:PivotTo(cf*C(shape.offset.Position*k)*shape.offset.Rotation)
  elseif spectator then spectator:Destroy() spectator=nil end
  for i,q in emitter do
   local dt=if q.at==0 then (broken>0 and age or -1) elseif i<=initialSmoke then (collapse and t-collapse or -1) else t-q.at
   if not q.done and dt>=0 then q.done=true if dt<.15 then q.e:Emit(q.count) end end
  end
  for i,q in arcs do
   if i<=stock then
    if not collapse then continue end
    if not q.reset then q.at=collapse+math.max(0,q.at-7.39) q.reset=true end
   end
   if t<q.at or q.done then continue end
   if age>=q.back+.18 then q.p.Transparency=1 q.done=true continue end
   if q.landed and age<q.back then continue end
   local u=math.clamp((t-q.at)/q.d,0,1)
   local climb=4*q.h*u*(1-u)
   local bounce=if u==1 then math.max(0,math.sin((t-q.at-q.d)*16))*math.exp(-9*(t-q.at-q.d)) else 0
   local k=ease((age-q.back)/.18)
   local phi=math.sin(u*math.pi)*q.spin
   q.p.CFrame=(q.a:Lerp(q.b,u)+V(0,climb+bounce*.86+k*2,0))*R(phi*.32,phi*.45,phi)
   q.p.Transparency=q.fade+(1-q.fade)*k
   if t>q.at+q.d+.45 then q.landed=true end
  end
  for _,r in ruins do
   local alpha=(collapse and ease((t-collapse)/.21) or 0)*(1-ease((age-r.back)/.26))
   r.p.Transparency=1-alpha
  end
  if fallen and (signAt or collapse) then
   if age>.66 then fallen:Destroy() fallen=nil
   else
    local u=math.clamp((t-(signAt or collapse))/.86,0,1)
    local rise=ease((age-.27)/.39)
    local dest=frame*C(-4-5*rise,fallen.Size.Y*.46-5*rise,9.3-7*rise)*R(.67,math.pi+.12,.078)
    fallen.CFrame=sign.CFrame:Lerp(dest,u*u)+frame.XVector*(-5*math.sin(u*math.pi))
    if not owner or t>=s.length or s.mass>=1000 then fallen.Parent=folder end
   end
  end
  if age<0 or broken==0 then return end
  if not updateBuilders then updateBuilders=cloud(folder,frame,builders,collapse~=nil or broken>36,s.beats) end
  updateBuilders(age)
  for _,q in flashes do
   local u=math.clamp((age-4.51)/.49,0,1)
   local a=1-(1-u)^3
   q.p.CFrame=frame*C(V(q.x*(9+14*a),9+q.y*(3+7*a),1.3))*R(0,0,-math.atan2(q.x,q.y))
   q.p.Transparency=1-math.sin(math.pi*u)
  end
 end
 local function clear()
  if fallen then fallen:Destroy() end
  local n=0
  for gui in labels do if gui.Parent then gui.Enabled=true end end
  for _,v in targets do restore(v) if v.o.Parent and v.o.Transparency~=v.base then n+=1 end end
  return #targets,n,broken,delivered
 end
 return step,clear
end
