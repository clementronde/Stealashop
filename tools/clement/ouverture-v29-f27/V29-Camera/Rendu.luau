-- L-953 • V29. Le même module est appelé par le jeu et par Demo.
-- L'hôte injecte la scène déjà prête. Aucun accès aux services ou aux catalogues.
export type Session = {step:(number)->boolean, close:()->(), duration:number, reveal:number}
local function finite(n)
 return type(n)=="number" and n>=0 and n<math.huge
end
local function sat(x) return math.clamp(x,0,1) end
local function ease(x) x=sat(x) return x*x*(3-2*x) end
local function snapshot(plan)
 if not plan then return nil end
 local copy=table.clone(plan)
 copy.Steps={}
 for i,s in plan.Steps or {} do copy.Steps[i]=table.clone(s) end
 if plan.Hits then copy.Hits=table.clone(plan.Hits) end
 return copy
end

local function prepare(result)
 local kg=result.Weight
 assert(finite(kg) and kg>0,"Weight")
 local big=kg>=10
 local pool,last={},nil
 for _,entry in result.Index do
  if entry.Zone==nil or entry.Zone==result.Zone then
   assert(finite(entry.Odds) and entry.Odds>0,"Index.Odds")
   local item=table.clone(entry)
   table.insert(pool,{f=item,n=item.Odds})
   if item.Id==result.ItemId then
    assert(not last,"Duplicate winner")
    last=#pool
   end
  end
 end
 assert(last,"Winner absent from zone Index")
 local win=pool[last].f
 local plan=snapshot(result.Plan)
 local odds=result.Odds or (plan and plan.Odds)
 assert(finite(odds) and odds>0,"Server odds")
 local slots={}
 -- Pas de raccourci au premier rang. Les aperçus voisins ne changent jamais le résultat.
 local count=math.clamp(last,4,big and 9 or 5)
 for i=1,count do
  local index=1+math.floor((last-1)*(i-1)/(count-1)+.5)
  if last<4 and i<count then
   local span=math.min(4,#pool)
   index=1+(last-1+i-count)%span
  end
  slots[i]=table.clone(pool[index])
 end
 local reveal=2.64
 local length=reveal+(if kg>=10000 then 11.76 elseif kg>100 then 5.96 elseif kg>10 then 3.41 elseif kg==10 then 2.11 else 1.36)
 local start=.68
 for j,u in slots do
  local h=(j-1)/count
  u.at=start+(reveal-start)*(.55*h+.45*h*h*h)
 end
 assert(type(result.ScaleAt)=="function","Missing ScaleAt")
 local q={warm=result.Warm,grounded=result.Grounded==true,from=result.PickFrom,pickScale=math.clamp(result.PickScale or 1,1,1.32),box=result.ShelfBox,base=result.Base,win=win,kg=kg,big=big,slots=slots,odds=odds,
  mut=if type(result.Mutation)=="table" then table.clone(result.Mutation) else result.Mutation,
  plan=plan,r=reveal,len=length,start=start,scaleAt=result.ScaleAt}
 -- Hold each reached decade. The displayed mass never anticipates a stop.
 local steps=big and {{.16,1.02,0,10},{1.33,2.32,10,100},{2.74,4.48,100,if q.kg>=10000 then 500 else q.kg}} or {{.06,.30,0,q.kg}}
 if q.kg>=10000 then
  table.insert(steps,{5,6.21,500,1000})
  table.insert(steps,{6.56,7.83,1000,5000})
  table.insert(steps,{8.33,10.01,5000,q.kg})
 end
 if big and q.kg<=100 then table.remove(steps) steps[2][4]=q.kg end
 if q.kg==10 then table.remove(steps) end
 q.steps=steps
 return q
end

local function pose(q,t,reduced)
 local age=t-q.r
 local steps=q.steps
  local mass,progress,stage,phase,tension=0,0,0,age,0
  for i,s in steps do
   if age>=s[1] then
    local f=sat((age-s[1])/(s[2]-s[1]))
    local u=ease(f)
    mass=s[3]+(s[4]-s[3])*u
    progress=(i-1+u)/#steps
    if age<s[2] then tension=ease((f-.52)/.48) end
    if age+1e-9>=s[2] then stage=i phase=math.max(0,age-s[2]) end

   end
  end
  local beat=if stage>0 then math.exp(-phase*9)*math.sin(phase*26) else 0
  local slam=if stage>0 and q.big then math.exp(-phase*11) else 0
  local swing=.12*beat+.05*tension
  local shownMass=math.floor(mass*10)/10
  if stage>0 and mass==steps[stage][4] then shownMass=mass end
  if shownMass>=100 then shownMass=math.floor(shownMass) end
 if reduced then beat,slam,swing,tension=0,0,0,0 end
 if stage==#steps then mass=q.kg shownMass=q.kg end
 local k=q.scaleAt(mass)
 assert(finite(k) and k>0,"ScaleAt must return a positive ratio")
 local slot=0
 if t<q.r then
  for i,u in q.slots do if t>=u.at then slot=i end end
 end
 -- V29-QTE • arrivée au sol sans cassure de vitesse, caméra indépendante du rebond.
 local u=sat(t/.32)
 local fall=if q.grounded then 0 else 1.28*(1-u)^2*(1+2*u+3*u*u)
 local v=sat((t-.32)/.094)
 local lift=fall+(if q.grounded or reduced then 0 else .035*16*v*v*(1-v)^2)
 return {fall=fall,lift=lift,slot=slot,indexId=if slot>0 then q.slots[slot].f.Id else nil,mass=mass,shownMass=shownMass,stage=stage,phase=phase,progress=progress,
  tension=tension,beat=beat,slam=slam,swing=swing,k=k,t=t,age=age}
end

-- Courbe exposée sans aucune instance pour le volume de contact et le minutage serveur.
local function timeline(result)
 local q=prepare(result)
 return table.freeze({duration=q.len,reveal=q.r,sample=function(elapsed)
  assert(finite(elapsed),"elapsed")
  return pose(q,math.min(elapsed,q.len),false)
 end})
end

local function cues(q,arcade)
 local track=if q.kg>=10000 then "Colossal" elseif q.big then "Huge" else "Commun"
 local score=assert(arcade[track],"Missing Arcade track")
 local selected={}
 local function add(at,name,gain)
  table.insert(selected,{at,name,gain})
 end
 local rolls={}
 for _,cue in score do
  if cue[2]:match("^Roll") then table.insert(rolls,cue) end
 end
 add(score[1][1],score[1][2],score[1][3])
 if score[2][1]<q.r then add(score[2][1],score[2][2],score[2][3]) end
 if q.r>q.start then
  for i,slot in q.slots do
   local c=rolls[math.min(i,#rolls)]
   add(if #q.slots==#rolls then c[1] else slot.at,c[2],c[3])
  end
 end
 local ref=2.64
 for _,c in score do
  if c[1]>=ref and (c[1]==ref or c[1]<=ref+q.steps[#q.steps][2]+1e-6) then
   add(if q.r==ref then c[1] else c[1]-ref+q.r,c[2],c[3])
  end
 end
 return selected
end

-- À la mise en évidence du rayon. Le chargement ne suspend jamais le moteur de rendu.
local function prime(provider,box,index,stage)
 local assets,seen={},{}
 local function take(o)
  if typeof(o)~="Instance" or seen[o] then return end
  seen[o]=true
  table.insert(assets,o)
  for _,p in o:GetDescendants() do
   if p:IsA("MeshPart") or p:IsA("SurfaceAppearance") or p:IsA("SpecialMesh") then
    table.insert(assets,p)
   end
  end
 end
 take(box)
 for _,entry in index or {} do take(entry.Model) end
 local ticket={done=false,failures=0,source=box}
 -- Le chargement du contenu ne garantit pas la première image du MeshPart.
 -- Garder le vrai clone graphique près du rayon, sous le sol, jusqu'au choix.
 local function release()
  local copy=ticket.model
  ticket.model=nil
  if copy then copy:Destroy() end
 end
 ticket.close=release
 if stage and box and box:IsA("Model") and box.Archivable then
  local m=box:Clone()
  for _,p in m:GetDescendants() do
   if p:IsA("BasePart") then
    p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.LocalTransparencyModifier=0
   elseif p:IsA("LuaSourceContainer") or p:IsA("LayerCollector") or p:IsA("Light") or p:IsA("ParticleEmitter") or p:IsA("Beam") or p:IsA("Trail") or p:IsA("Highlight") or p:IsA("Sound") then
    p:Destroy()
   end
  end
  m:PivotTo(CFrame.new(stage.position-Vector3.new(0,65,0))*m:GetPivot().Rotation)
  ticket.model=m
  m.Parent=stage.parent
  task.delay(12,release)
 end
 task.spawn(function()
  local ok=pcall(function()
   provider:PreloadAsync(assets,function(_,status)
    if status~=Enum.AssetFetchStatus.Success then ticket.failures+=1 end
   end)
  end)
  if not ok then ticket.failures+=1 end
  ticket.done=true
 end)
 return ticket
end

-- Ne pas prendre le pivot du modèle catalogue pour celui de la caisse sélectionnée.
local function capture(shelf)
 if typeof(shelf)~="Instance" or not shelf:IsA("Model") or not shelf:IsDescendantOf(workspace) then return nil end
 local cf,size=shelf:GetBoundingBox()
 if size.Y<=0 then return nil end
 return {cf=cf,height=size.Y}
end

local function buildView(view,q,reduced,own)
 local cam=assert(view.camera,"camera")
 local gui=assert(view.gui,"gui")
 local colors=assert(view.colors,"colors")
 local air=view.atmosphere
 -- Base.LookVector pointe vers l’allée. Le film original regardait depuis +Z.
 local colorspace=q.base.Rotation*CFrame.Angles(0,math.pi,0)
 local function world(v) return colorspace:VectorToWorldSpace(v) end
 local origin=q.base.Position
 local oldCam,oldF,oldType=cam.CFrame,cam.FieldOfView,cam.CameraType
 local density,haze=air and air.Density,air and air.Haze
 own(function() cam.CFrame=oldCam cam.FieldOfView=oldF cam.CameraType=oldType end)
 if air and q.kg==10000 then own(function() air.Density=density air.Haze=haze end) end
 local cuts,occluded={},{}
 -- L'hôte peut composer le masque avec celui des dégâts F27.
 for _,pair in view.cuts or {} do
  local part,d=pair[1],pair[2]
  if occluded[part]==nil and d>0 then
   local saved=part.LocalTransparencyModifier
   occluded[part]=saved
   table.insert(cuts,{part,d})
   own(function() part.LocalTransparencyModifier=saved end)
  end
 end
local V,C,U,hex=Vector3.new,CFrame.new,UDim2.fromScale,Color3.fromHex
local pi,sin,cos,exp=math.pi,math.sin,math.cos,math.exp
local function pop(x) return 1-exp(-8*math.max(0,x))*cos(12*math.max(0,x)) end
local function mk(k,parent,props)
 local o=Instance.new(k)
  if parent==view.parent or parent==cam or parent==gui then own(function() o:Destroy() end) end
 for a,v in props do o[a]=v end
 o.Parent=parent return o
end
local center=Vector2.new(.5,.5)
 local root=mk("Folder",assert(view.parent,"parent"),{Name="V29Scene"})
local screen=mk("ScreenGui",gui,{Name="OuvertureV29",IgnoreGuiInset=true,DisplayOrder=9900,ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Global})
local backdrop=if not q.pick then mk("ScreenGui",gui,{Name="OuvertureV29Fond",ScreenInsets=Enum.ScreenInsets.None,DisplayOrder=9899,ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Global}) else nil
local function frame(z,c)
 return mk("Frame",backdrop,{AnchorPoint=center,Size=U(1,1),Position=U(.5,.5),BorderSizePixel=0,BackgroundColor3=hex(c),ZIndex=z})
end
local function label(z)
 local function make(depth)
  local o=mk("TextLabel",screen,{AnchorPoint=center,BackgroundTransparency=1,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Italic),TextScaled=true,Text="",TextColor3=hex("FFFFFF"),ZIndex=depth})
  mk("UIStroke",o,{Color=hex("150E20"),Thickness=3,LineJoinMode=Enum.LineJoinMode.Round})
  return o
 end
 local front=make(z+1)
 local shadow=make(z)
 local grad=mk("UIGradient",front,{Rotation=90})
 return {front,shadow,grad}
end
local function put(l,s,y,h,c)
 local top,mid,base,edge,offset="FFFFFF","FFF9EA","FFF3D6","160F14",.12
 if type(c)=="number" then
  local pal=colors[1]
  for _,v in colors do if c>=v.From then pal=v end end
  top,mid,base,edge,offset=pal.Top,pal.Mid,pal.Bottom,"140617",.16
 elseif s:find("^1 IN") then
  offset=0
  if s:find(",") then top,mid,base="FFE0AA","F6D097","EFC185" end
 elseif c=="73E9FF" then top,mid,base,edge,offset="EDFFFF","74EEFF","459BFF","081137",.18
 elseif c=="FFF2C2" then top,mid,base,edge,offset="FFF9CF","FADF9F","F4C579","482500",.18 end
 for i=1,2 do
  local o=l[i]
  o.Text=s o.TextColor3=hex(i==1 and "FFFFFF" or edge)
  o.Position=U(.5,y+(i==2 and h*.64*offset or 0)) o.Size=U(.87,h)
  o.UIStroke.Thickness=math.max(2,cam.ViewportSize.Y*h*.096)
  o.UIStroke.Color=hex(edge)
 end
 l[3].Color=ColorSequence.new({ColorSequenceKeypoint.new(0,hex(top)),ColorSequenceKeypoint.new(.48,hex(mid)),ColorSequenceKeypoint.new(1,hex(base))})
end
local function clean(m,black)
 for _,v in m:GetDescendants() do
  if v:IsA("BasePart") then
   v.Anchored=true v.CanCollide=false v.CanQuery=false v.CanTouch=false v.LocalTransparencyModifier=0
   if black then
    v.Color=hex("0B0716") v.Material=Enum.Material.SmoothPlastic v.Reflectance=0
    if v:IsA("MeshPart") then v.TextureID="" end
    if v:IsA("UnionOperation") then v.UsePartColor=true end
   end
  elseif v:IsA("LuaSourceContainer") or v:IsA("LayerCollector") or v:IsA("ParticleEmitter") or v:IsA("Beam") or v:IsA("Trail") or v:IsA("Light") or v:IsA("Highlight") or (black and (v:IsA("SurfaceAppearance") or v:IsA("Decal"))) then v:Destroy()
  elseif black and v:IsA("SpecialMesh") then v.TextureId="" v.VertexColor=V(0,0,0) end
 end
end
local function actor(src,black)
 local warmed=q.warm
 local m
 if src==q.box and not black and warmed and warmed.source==src and warmed.model and warmed.model.Parent then
  m=warmed.model
  warmed.model=nil
 else
  m=assert(src:Clone(),"Non-clonable model")
 end
  own(function() m:Destroy() end)
  clean(m,black)
 local cf,sz=m:GetBoundingBox()
 local rel=cf:ToObjectSpace(m:GetPivot())
 local scale=m:GetScale()
 local o={m=m,sz=sz,R=rel,native=scale}
 function o:set(pos,k,angle)
  m:ScaleTo(scale*k)
  m:PivotTo(C(pos)*angle*C(rel.Position*k)*rel.Rotation)
 end
 return o
end
 q.crate=actor(q.box,false)
 local m=q.crate.m
 -- Ombre portée sur le plan de pose, sans collision ni interrogation physique.
 local shadows={}
 for i=1,3 do
  shadows[i]=mk("Part",root,{Name="Appui"..i,Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false,Material=Enum.Material.SmoothPlastic,Color=hex("21131B"),Transparency=1})
 end
 local function ground(scale,height,center)
  local contact=1-sat(height/1.28)
  local pivot=C(center or origin)*colorspace*CFrame.Angles(0,.47+math.rad(173),0)
  for i,shadow in shadows do
   local width=scale*(.48+.12*i+.10*contact)
   shadow.Size=V(q.crate.sz.X*width,.006,q.crate.sz.Z*width)
   shadow.CFrame=pivot*C(0,.014-.003*i,0)
   shadow.Transparency=1-(.035+.16*contact)*(1.55-.33*i)
  end
 end
 q.hinge=m:GetPivot():ToObjectSpace(m.Lid:GetPivot())
 q.tint={}
 for _,v in m:GetDescendants() do if v:IsA("BasePart") then table.insert(q.tint,{v,v.Color}) end end
 -- Avant le tirage, aucun modèle gagnant ni aucune cote ne sont nécessaires.
 local endRot=colorspace*CFrame.Angles(0,.47+math.rad(173),0)
 local from=q.from
 if from and (typeof(from.cf)~="CFrame" or not finite(from.height) or (from.cf.Position-origin).Magnitude>30) then from=nil end
 local startRatio=if from then math.clamp(from.height/q.crate.sz.Y,.2,3) else 1
 local foot=if from then from.cf.Position-V(0,from.height*.5,0) else origin+V(0,2.1,0)
 local offset=foot-origin
 local lateral=V(offset.X,0,offset.Z)
 local function place(t,scale,selecting)
  -- Dégager la caisse du rayon avant de la laisser tomber. La pointe de l'arc
  -- reste lisible sur une étagère basse, même pendant le fondu d'entrée.
  local lead=if selecting then .22 else 0
  local u=sat((t-lead)/.32)
  local v=sat((t-lead-.32)/.094)
  local d=ease(t/(lead+.22))
  local high=math.max(0,offset.Y)
  local peak=if selecting then math.max(high,if reduced then 1.3 else 2.1) else high
  local lift=(high+(peak-high)*ease(t/.22))*(1-u)^2*(1+2*u+3*u*u)
  local bounce=if reduced then 0 else .035*16*v*v*(1-v)^2
  local compression=if reduced or not selecting then 0 else .038*16*v*v*(1-v)^2
  local k=(startRatio+(scale-startRatio)*d)*(1-compression)
  local pos=origin+lateral*(1-d)
  local rot=if from then from.cf.Rotation:Lerp(endRot,d) else endRot
  local center=pos+V(0,q.crate.sz.Y*k*.5+lift+bounce,0)
  ground(k,lift+bounce,pos)
  q.crate:set(center,k,rot)
  return center,pos,lift
 end
 if q.pick then
  local total=label(12)
  local function paintPick(luck,scale,pulse,t)
   local axis=V(sin(if reduced then 0 else .24),.19,cos(if reduced then 0 else .24)).Unit
   local center,pos,lift=place(t,scale,true)
   -- Caisse de plus de 3,6 studs une fois grossie : la caméra recule d'autant (L-1009).
   local recul=math.max(1,q.crate.sz.Y*scale/3.6)
   local delta=pos-origin
   local target=pos-delta*math.min(.6,1.1/math.max(.001,delta.Magnitude))+V(0,1.22*recul+.47*lift,0)
   cam.CameraType=Enum.CameraType.Scriptable
   cam.FieldOfView=44
   cam.CFrame=CFrame.lookAt(target+world(axis)*7.1*recul,target)
   if m.Parent~=root then m.Parent=root end
   put(total,"×"..view.short(luck).." LUCK",.134,.075*(1+.12*pulse),"FFF2C2")
   return center
  end
  return paintPick
 end
 -- Les silhouettes entrent dans le monde hors champ dès le début de la chute.
 -- Le premier tic ne paie plus le coût de la première insertion du maillage.
 for _,u in q.slots do
  u.obj=actor(u.f.Model,true)
  u.obj.m:PivotTo(C(origin-V(0,100,0)))
  u.obj.m.Parent=root
 end
 q.gain=actor(q.win.Model,false)
 local steps=q.steps
 local big,r,start=q.big,q.r,q.start
 local bg=frame(1,"110D30")
 local flash=frame(10,"FFFADF")
 local top,bot=frame(15,"090611"),frame(15,"090611")
 local name,rar,kg,odds=label(12),label(12),label(12),label(12)
 local cf=cam.ViewportSize
 local aspect=cf.X/cf.Y
 local box=q.crate
 local win=q.gain
 local facing=CFrame.Angles(0,math.rad(173),0)
 local act
 local tint=big and "73E9FF" or "FFF2C2"
 local dof=mk("DepthOfFieldEffect",cam,{FarIntensity=.78,NearIntensity=0,InFocusRadius=3})
 local light=mk("PointLight",box.m.Body,{Brightness=0,Color=hex("FFF8C6"),Range=12})
 local shade=frame(2,"090419")
 shade.Position=U(.5,.19) shade.Size=U(1,.38)
 mk("UIGradient",shade,{Rotation=90,Transparency=NumberSequence.new(.32,1)})

 local edges={}
 for i=1,2 do
  local side=frame(2,"09051D")
  side.Position=U(i==1 and .18 or .82,.5) side.Size=U(.36,1)
  mk("UIGradient",side,{Rotation=i==1 and 0 or 180,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.21),NumberSequenceKeypoint.new(.55,.65),NumberSequenceKeypoint.new(1,1)})})
  edges[i]=side
 end
 local vignette=frame(2,"140922")
 vignette.Position=U(.5,.83) vignette.Size=U(1,.34)
 mk("UIGradient",vignette,{Rotation=-90,Transparency=NumberSequence.new(.24,1)})
 local burst=mk("Folder",root,{Name="Marée"})
 local glow=mk("Part",burst,{Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,Transparency=1})
 local key=mk("PointLight",glow,{Range=42,Brightness=0,Color=hex("FFF8DC")})
 local rays={}
 for i=1,52 do
  rays[i]=mk("Part",burst,{Material=Enum.Material.Neon,Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false,CastShadow=false,Transparency=1})
 end
 local waves={}
 for i=1,36 do waves[i]=rays[1]:Clone() waves[i].Parent=burst end
 local grade=mk("ColorCorrectionEffect",cam,{Saturation=.09})
 local prev=-1
 local function paint(sample)
  local t,age=sample.t,sample.age
  local progress,stage,phase,tension=sample.progress,sample.stage,sample.phase,sample.tension
  local beat,slam,swing,shownMass,k=sample.beat,sample.slam,sample.swing,sample.shownMass,sample.k
  local b=t/start
  local open=ease((t-.414)/.252)
  local band=.024*ease(t/.12)*(1-ease((t-q.len+.15)/.15))
  top.Size=U(1,band) bot.Size=top.Size top.Position=U(.5,band*.5) bot.Position=U(.5,1-band*.5)
  local target=origin+V(0,1.22+.45*open+.47*sample.fall,0)
  if from and not q.grounded and t<.32 then
   target+=lateral*(1-ease(t/.22))*(1-math.min(.6,1.1/math.max(.001,lateral.Magnitude)))+V(0,.47*sample.fall*(math.max(offset.Y,0)/1.28-1),0)
  end
  local distance=7.1
  local j=sample.slot
  local a=if j>0 then t-q.slots[j].at else 0
  local h=win.sz.Y*k

  local decade=progress*#steps
  local theta=if reduced then 0 else .24*cos(t*.81)
  local axis=V(sin(theta),.19+.08*ease(t/start),cos(theta)).Unit
  distance=distance+.32*open-1.35*ease(t/start)+.5*ease((t-start)/1.1)
  -- Garde le couvercle dans le cadre du dernier coup de clé au flash.
  local headroom=ease((t-.20)/.37)*(1-ease((t-start)/.26))
  distance+=headroom*(.32+4.4*(q.pickScale-1))
  target+=V(0,headroom*.56,0)
  -- Raccord avec le crochetage : même recul au départ, rendu à la caméra du film juste après le flash (L-1009).
  local recul=1+(math.max(1,box.sz.Y*q.pickScale/3.6)-1)*(1-ease((t-start)/.26))
  distance*=recul
  target+=V(0,(target.Y-origin.Y)*(recul-1),0)
  local width=win.sz.X*k
  local span=math.max(width,h*1.6,win.sz.Z*k*.86)
  local centre=origin+V(0,h*(.54+.045*exp(-math.max(age,0)*5)),0)
  local power=sat(decade/3)
  local extraPower=sat((decade-3)/3)
  if air and q.kg==10000 then
   local clear=ease((extraPower-.28)/.72)
   air.Density=density*(1-.82*clear) air.Haze=haze*(1-.87*clear)
  end
  local rise=ease((age+(big and .82 or .5))/(big and 1.18 or .75))
  local fov=44-2*ease(b)+rise*(18+1*power+5*extraPower)
  local framing=if big then .165+.054*sat(decade)+.087*sat(decade-1)+.129*sat(decade-2)+.048*extraPower else .39
  if rise>0 then
   local dist=span*(.5/(math.tan(math.rad(fov*.5))*math.min(2,aspect)*framing)+.19)
   local tilt=.12-.05*power+.04*extraPower
   axis=axis:Lerp(V(sin(theta*.52),tilt,cos(theta*.52)).Unit,rise).Unit
   target=target:Lerp(centre-V(0,(.055+.013*extraPower)*h,0),rise)
   distance+=(dist*(1-.042*beat-.015*tension)-distance)*rise
  end
  if math.abs(prev-distance)>.025 then
   for _,pair in cuts do
    local v,d=pair[1],pair[2]
    v.LocalTransparencyModifier=math.max(occluded[v],ease((distance-d)/(d*.42)))
   end
   prev=distance
  end
  local eye=target+world(axis)*distance
  sample.distance=distance
  local shake=if reduced then 0 elseif t>r then .018*exp(-age*15) else .009*exp(-math.abs(t-start)*18)
  cam.CameraType=Enum.CameraType.Scriptable
  cam.FieldOfView=fov
  cam.CFrame=CFrame.lookAt(eye,target)*CFrame.Angles(0,0,(shake+.012*slam+.003*tension)*sin(t*93))
  dof.FocusDistance=distance dof.InFocusRadius=math.max(3,span*.7)
  local new

  if t>=start then for _,part in shadows do part.Transparency=1 end end
  if t<start and t<r then
   new=box.m
   local squash=if q.grounded or reduced then 0 else .045*math.exp(-((t-.34)/.04)^2)
   local s=q.pickScale*(1-squash+.035*open)
   local ang=colorspace*CFrame.Angles(0,.47,0)*facing
   if from and not q.grounded and t<.414 then
    place(t,s,false)
   else
    ground(s,sample.lift)
    box:set(origin+V(0,box.sz.Y*s*.5+sample.lift,0),s,ang)
   end
   new.Lid:PivotTo(new:GetPivot()*C(q.hinge.Position*s)*q.hinge.Rotation*CFrame.Angles(math.rad(116*open),0,0))
   for _,v in q.tint do v[1].Color=v[2]:Lerp(hex("FFFFFF"),open) end
   light.Brightness=3*open
  elseif age<0 then
   local u=q.slots[j]
   local o=u.obj
   new=o.m
   if not new:FindFirstChild("Contour") then mk("Highlight",new,{Adornee=new,DepthMode=Enum.HighlightDepthMode.Occluded,Name="Contour",OutlineColor=hex("FFE6A5"),OutlineTransparency=0,FillColor=hex("211345"),FillTransparency=.28}) end

   local sz=math.max(o.sz.Y,o.sz.X*.74,o.sz.Z*.6)
   local sk=(distance/7.1)^.82*(1.68+.54*j/#q.slots)/sz*(.8+.2*pop(a/.21))
   o:set(target,sk,colorspace*CFrame.Angles(0,theta+.37*exp(-a*16)-.13,0)*facing)
   put(rar,u.f.Rarity:upper(),.154,.071,tint)
   put(odds,view.formatOdds(u.n):upper(),.831,.068,"FFFFFF")
  else
   new=win.m
   win:set(centre,k,colorspace*CFrame.Angles(0,.125-.62*exp(-age*10)+.035*sin(age*2.7),.045*sin(age*14)*exp(-age*4))*facing)
   local punch=.75+.25*pop(age/.24)
   put(name,q.win.DisplayName,.082,.061*punch,"FFFFFF")
   local labelText=if age>=steps[#steps][2] and view.mutationLabel then view.mutationLabel(q.mut) else nil
   put(rar,q.win.Rarity:upper()..(if labelText and labelText~="" then "  •  "..labelText else ""),.143,.048*punch,tint)
   put(kg,if shownMass==0 then "0 kg" else view.formatWeight(shownMass),.861,.068*(1+swing),shownMass)
   local n=q.slots[#q.slots].n
   local shown=if stage==#steps then q.odds else math.min(q.odds-1,math.floor(n+(q.odds-n)*progress))
   if n>=q.odds then shown=q.odds end
   put(odds,view.formatOdds(shown):upper(),.925,.05,"FFFFFF")
  end
  if act~=new then if act then act.Parent=nil end new.Parent=root act=new end
  local wave=t-start
  local impact=math.max(1-math.abs(wave)/.115,1-math.abs(age)/.094,0)
  flash.BackgroundTransparency=if reduced then 1 else 1-math.max(.76*impact^2,.29*slam)
  bg.BackgroundTransparency=1-(.02+.11*ease(wave/.15)*(1-ease(age/.24))+.24*tension)
  for _,e in edges do e.BackgroundTransparency=.24+.39*ease(age/.37) end
  local dt=if big and stage>0 then phase else age
  local finalWave=stage==6 and 1 or 0
  local impactPower=if stage>0 then exp(-phase*3.4) else 0
  local charge=tension*(1-slam)
  grade.Brightness=-.04*power-.115*charge+.065*slam
  grade.Contrast=.04+.08*charge
  glow.Position=centre+world(V(0,h*.4,width*.65))
  key.Brightness=if age>=0 then (if big then .25 else .42)+.64*impactPower+.22*charge else (if t>=start then 1.15 else 0)
  for i,v in waves do
   local side=i%2==0 and 1 or -1
   local j=math.floor((i-1)/2)
   local f=sat((phase-.019*j)/(if stage==6 then 1.12 else .69))
   local e=sin(pi*f)
   if stage<3 or e<.01 then v.Transparency=1 continue end
   local a=.1+j*.109+f*.42

   local radius=.36+.23*f+.082*math.sin(3*a+f*6)
   local x=side*(.35+radius*math.sin(a))
   local y=-.26+(.13+.16*extraPower+.15*finalWave)*(1-math.cos(a))+.12*e
   local size=(.012+.027*e)*span
   v.Size=V(size*.63,size*(1.3+extraPower),size*.63)
   v.CFrame=C(centre+world(V(x,y,-.09))*span)*colorspace*CFrame.Angles(a,0,side*(.785+a))
   v.Color=hex(if j%4==0 then "FFF6CC" elseif stage==3 then "FFB646" else "43FFED")
   v.Transparency=1-e*.92
  end
  for i,v in rays do
   local side=i%2==0 and 1 or -1
   local j=math.floor((i-1)/2)
   local fan=j<7
   local f=sat((dt-.009*(j%5))/(.62+.088*stage+.39*finalWave))
   local strength=if fan then math.max(.3*charge*power,sin(pi*f)^.76) else sin(pi*f)^.55
   if age<0 or (fan and stage<2 and decade<2.45) or (not big and j%2==1) or strength<.001 then v.Transparency=1 continue end
   local angle=if fan then -.22+j*.21+.21*extraPower else (j-7)*.156-.52
   local dist=if fan then .57+.23*f else .39+.52*(1-(1-f)^3)
   local x=side*dist*cos(angle)
   local y=dist*sin(angle)*.76-.24+(if fan then .08*extraPower else .28*f-.34*f*f)
   local z=if fan then -.36 else .03*sin(j*9)
   local pos=centre+world(V(x,y,z))*span
   local scale=if fan then .016+.009*extraPower+.014*finalWave else .018+.012*sin(i*7)^2
   local len=if fan then (.32+.07*extraPower+.30*finalWave)*strength else scale*1.65
   v.Size=V(scale,len,scale*.54)*span
   v.CFrame=C(pos)*colorspace*CFrame.Angles(if fan then 0 else j+f*7,0,if fan then side*(angle-pi*.5) else j+f*10)
   v.Color=hex(if (j+stage)%3==0 then "FFF6B7" elseif stage>=4 or j%3==0 then "42EBD2" else "FFB646")
   v.Transparency=1-strength*(if fan then .62 else .94)
  end
 end
 local function cue(name,gain,at,t)
  if view.onCue then view.onCue(name,gain,at,t) return end
  local id=view.sounds and view.sounds[name]
  if not id or id=="" then return end
  if type(id)=="number" or tostring(id):match("^%d+$") then id="rbxassetid://"..tostring(id) end
  local sound=mk("Sound",root,{Name=name,SoundId=id,Volume=gain,Looped=false})
  sound:Play()
 end
 return paint,cue
end

local function play(view,result,reduced): Session
 local q=prepare(result)
 local score=cues(q,view.arcade)
 local stack={}
 local closed,done,previous,nextCue=false,false,-1,1
 local paint,cue
 local function own(fn) table.insert(stack,fn) end
 local function close()
  if closed then return end
  closed=true
  local failed
  for i=#stack,1,-1 do
   local ok,err=pcall(stack[i])
   if not ok then failed=failed or err end
  end
  table.clear(stack)
  if failed then error(failed,0) end
 end
 local function advance(elapsed)
  if not paint then
   -- Une vue d'observation permet de rejouer exactement la chronologie hors moteur.
   if view.observe then
    paint=view.observe
    cue=assert(view.onCue,"onCue")
   else
    paint,cue=buildView(view,q,reduced,own)
   end
   if view.onPlan and q.plan then view.onPlan(q.plan) end
  end
  if closed then return true end
  local t=math.min(elapsed,q.len)
  local sample=pose(q,t,reduced)
  if closed then return true end
  paint(sample)
  if not closed and view.onDistance and sample.distance then view.onDistance(sample.distance) end
  if not closed and view.onPose then view.onPose(sample) end
  while not closed and score[nextCue] and score[nextCue][1]<=t do
   local c=score[nextCue]
   nextCue+=1
   cue(c[2],c[3],c[1],t)
  end
  done=elapsed>=q.len
  return closed or done
 end
 local function step(elapsed)
  if closed or done then return true end
  if not finite(elapsed) or elapsed<previous then
   error("elapsed must be finite, non-negative and monotonic")
  end
  if elapsed==previous then return false end
  previous=elapsed
  local ok,value=pcall(advance,elapsed)
  if not ok then pcall(close) error(value,0) end
  return value
 end
 if view.clear then own(view.clear) end
 return table.freeze({step=step,close=close,duration=q.len,reveal=q.r})
end

-- Pas de recalcul des chances. Le contrôleur passe le cumul affiché dans la zone
-- et le nombre de réussites confirmées. La taille retournée rejoint le premier plan.
local function pick(view,input,reduced)
 local stack={}
 local closed=false
 local function close()
  if closed then return end
  closed=true
  for i=#stack,1,-1 do pcall(stack[i]) end
  table.clear(stack)
 end
 local ok,paint=pcall(buildView,view,{pick=true,warm=input.Warm,from=input.PickFrom,box=input.ShelfBox,base=input.Base},reduced,function(fn) table.insert(stack,fn) end)
 if not ok then close() error(paint,0) end
 local oldLuck,newLuck,oldScale,newScale,shown,scale=nil,nil,1,1,nil,1
 local center
 local last,at,hits=-1,0,-1
 local function update(t,n,luck)
  assert(finite(t) and t>=last and finite(n) and finite(luck))
  last=t
  if n>hits then
   at=t
   oldLuck,newLuck=shown or luck,luck
   oldScale,newScale=scale,1+.08*math.min(4,n)
   hits=n
  end
  local f=if reduced then 1 else sat((t-at)/.24)
  local p=ease(f)
  shown=oldLuck+(newLuck-oldLuck)*p
  if f==1 then shown=newLuck end
  scale=oldScale+(newScale-oldScale)*p
  center=paint(shown,scale,if hits>0 then math.sin(math.pi*f) else 0,t)
  return scale
 end
 return {close=close,center=function() return center end,step=function(t,n,luck)
  if closed then return scale end
  local success,value=pcall(update,t,n,luck)
  if not success then close() error(value,0) end
  return value
 end}
end
return table.freeze({play=play,timeline=timeline,pick=pick,prime=prime,capture=capture})
