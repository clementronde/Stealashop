-- L-953. Un seul rendu pour chaque boutique. +Z du repère pointe vers la rue.
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local hex=Color3.fromHex
local function ease(t) t=math.clamp(t,0,1) return t*t*(3-2*t) end
return function(folder,shop,builders,owner,frame,fragments,s)
 s.smashFrame=frame
 s.smashFolder=folder
 local shape=require(script.Parent.Volume)(s.item,s.mass,frame,s.effect)
 local scan,_,_,indexed,panels,refresh=require(script.Parent.Contacts)(shop)
 local pieces,fracture=fragments(folder,shop,frame)
 local applyZ4,stopZ4,dropZ4
 if refresh then
  applyZ4,stopZ4,dropZ4=require(script.Parent.FacadeZ4)(folder,panels,fracture)
 end
 local cloud=require(script.Parent.Nuage)
 cloud()
 local rng=Random.new(1546)
 local function rand(a,b) return rng:NextNumber(a,b) end
 local function part(n,size,col,mat,kind)
  local p=Instance.new(kind or "Part")
  p.Name=n p.Size=size p.Color=hex(col) p.Material=mat or Enum.Material.Wood
  p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
  p.Transparency=1 p.Parent=folder
  return p
 end

 local delivered,broken,collapse=0,0,nil
 local labels,targets,seen={},{},{}
 local function mask(o,back)
  if not o.Parent or o.Transparency>=.995 then return end
  local rec={o=o,base=o.Transparency,back=back}
  table.insert(targets,rec)
  o.Transparency=1
 end
 local function hide(p)
  local back=2.7+math.clamp(frame:PointToObjectSpace(p.Position).Y/13,0,1.45)
  mask(p,back)
  for _,o in p:GetDescendants() do
   if o:IsA("Decal") then
    if o.Parent==p then mask(o,back) end
   elseif (o:IsA("LayerCollector") or o:IsA("Light") or o:IsA("Beam") or o:IsA("ParticleEmitter") or o:IsA("Trail")) and o.Enabled then
    if o:FindFirstAncestorWhichIsA("BasePart")==p then labels[o]=true o.Enabled=false end
   end
  end
 end
 local function restore(age)
  for _,rec in targets do
   if rec.done or age<rec.back-.26 then continue end
   local u=ease((age-rec.back+.26)/.34)
   rec.o.Transparency=if u>=1 then rec.base else 1-u*(1-rec.base)
   rec.done=u>=1
  end
  if age>=4.25 then
   for o in labels do o.Enabled=true end
   table.clear(labels)
  end
 end
 local arcs={}
 local function toss(p,at,from,to,high,duration,back,fade)
  table.insert(arcs,{p=p,at=at,a=from,b=to,h=high,d=duration,back=back,spin=rand(1,3.2),fade=fade or 0})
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

 local function burst(hit,p)
  local h=p.Size*.5
  local m=p.CFrame:PointToObjectSpace(hit.cf.Position):Max(-h):Min(h)
  local pos=frame:PointToObjectSpace(p.CFrame*m)
  puff(pos,hit.at,4.7,9)
  local outside=pos.Z> -10
  for i=1,4 do
   local size=V(rand(.64,2.95),rand(.18,.57),rand(.52,1.56))
   local chip=part("Eclat_"..p.Name,size,p.Color:ToHex(),p.Material)
   local dest=pos+V(rand(-9,9),-pos.Y+size.Y*.6,outside and rand(6,23) or rand(-2,10))
   toss(chip,hit.at,frame*C(pos)*R(rand(-1,1),i,0),frame*C(dest)*R(.1,i,.11),rand(1,4),rand(.55,1.13),1.35+.24*i)
  end
 end

 local lastBurst=-10
 local function receive(hit)
  if collapse then return end
  -- Le drapeau serveur garde la priorité lors de l’arrondi du volume réseau.
  local candidates
  if hit.full then
   if stopZ4 then stopZ4() end
   collapse=hit.at
   candidates=indexed
  else
   local found=scan(hit.cf,hit.size,false)
   if found and not found.full then
    candidates=found.hits
    if applyZ4 and found.panels and #found.panels>0 then
     applyZ4(found.panels,hit)
     if hit.at-lastBurst>.14 and #arcs<48 then
      local face=found.panels[1]
      local pos=face.panel.part.CFrame*face.cell.center
      burst({at=hit.at,cf=C(pos)},face.panel.part)
      lastBurst=hit.at
     end
    end
   end
  end
  local hits={}
  local function take(p)
   if not hit.full and panels and panels[p] then return end
   if p and p.Parent and not seen[p] and indexed[p] then
    seen[p]=true
    table.insert(hits,p)
   end
  end
  if hit.sign then take(shop:FindFirstChild("SignPart")) end
  if hit.full then
   for p in candidates do take(p) end
  elseif candidates then
   for _,p in candidates do take(p) end
  end
  broken+=hit.count
  if #hits==0 then return end
  -- Prélever les vraies surfaces avant de masquer le décor, y compris au retour tardif.
  fracture({cf=hit.cf,at=hit.at,hits=hits,full=hit.full})
  local closest,dist=nil,math.huge
  for _,p in hits do
   local d=(p.Position-hit.cf.Position).Magnitude
   if p.Transparency<.99 and d<dist then closest,dist=p,d end
  end
  if closest and hit.at-lastBurst>.14 and #arcs<48 then
   burst(hit,closest)
   lastBurst=hit.at
  end
  if hit.full then
   for side=-1,1,2 do puff(V(12*side,6,0),hit.at,12,16) end
  end
  for _,p in hits do hide(p) end
 end
 local updateBuilders,spectator
 local nextRefresh=-math.huge
 local function step(t,age)
  if refresh and age<3.48 and t>=nextRefresh then
   nextRefresh=t+.15
   local replay=refresh(s.impacts,delivered,dropZ4)
   for _,rec in replay do
    if rec.full then hide(rec.panel.part) else applyZ4({rec},nil) end
   end
  end
  while delivered<#s.impacts do
   local hit=s.impacts[delivered+1]
   if hit.at>t then break end
   receive(hit)
   delivered+=1
  end
  if stopZ4 and age>=3.48 then stopZ4() end
  pieces(t,age)
  if age>=0 then restore(age) end
  if not owner and t>=shape.lead and t<s.length and workspace.CurrentCamera then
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

   for _,p in spectator:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier=opacity end end
   spectator:PivotTo(cf*C(shape.offset.Position*k)*shape.offset.Rotation)
  elseif spectator then spectator:Destroy() spectator=nil end

  for _,q in emitter do
   local dt=t-q.at
   if not q.done and dt>=0 then q.done=true if dt<.15 then q.e:Emit(q.count) end end
  end
  for _,q in arcs do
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
  if stopZ4 then stopZ4() end
  restore(math.huge)
  local n=0
  for _,v in targets do if v.o.Transparency~=v.base then n+=1 end end
  return #targets,n,broken,delivered
 end
 return step,clear
end
