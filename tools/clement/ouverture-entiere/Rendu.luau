-- Steal a Shop • ouverture V55 (Clément, 24/12/2026) • même contrat que V29/Rendu : play, timeline, pick, prime, capture.
-- Fichier écrit par VFX_Calques/2026-12-23_Ouverture_waouh/v55/module/assembler.py : à importer tel quel, sans le retoucher.
-- Partie 1 : le crochetage validé (ouverture_camera/Rendu.luau, inchangé). Partie 2 : le film. Voir LISEZ_MOI.md.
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
 return nil
end

-- L'éclat : 18 poses, trois pièces chacune (I dedans, D dehors, C contour) = { nom du MeshPart, taille, centre } pour une caisse de 3,82 × 2,46 × 3,68
local ECLAT = {
	{ I = { "EI_01", { 4.7057, 4.9998, 5.4557 }, { -0.0069, 2.5941, 0.2307 } }, D = { "ED_01", { 5.5067, 5.2176, 6.2983 }, { -0.0369, 2.7030, 0.2224 } }, C = { "EC_01", { 5.5468, 5.2574, 6.3357 }, { -0.0381, 2.7071, 0.2221 } } },
	{ I = { "EI_02", { 7.1876, 3.5077, 9.3189 }, { -0.4209, 1.9627, -0.3223 } }, D = { "ED_02", { 8.0136, 3.8682, 10.1862 }, { -0.4017, 2.1429, -0.2690 } }, C = { "EC_02", { 8.0518, 3.9147, 10.2240 }, { -0.4024, 2.1488, -0.2702 } } },
	{ I = { "EI_03", { 9.3869, 3.2831, 13.5761 }, { -0.6685, 1.9974, 0.1289 } }, D = { "ED_03", { 10.0431, 3.3372, 14.4426 }, { -0.8554, 2.0244, 0.1767 } }, C = { "EC_03", { 10.0896, 3.3717, 14.4813 }, { -0.8554, 2.0306, 0.1795 } } },
	{ I = { "EI_04", { 11.3355, 3.2192, 17.6902 }, { -1.0430, 2.0858, 0.1716 } }, D = { "ED_04", { 12.0688, 3.3490, 18.3831 }, { -1.1037, 2.1507, 0.2174 } }, C = { "EC_04", { 12.1192, 3.3901, 18.4318 }, { -1.1024, 2.1565, 0.2153 } } },
	{ I = { "EI_05", { 12.3753, 3.4189, 18.9594 }, { -1.1451, 2.1899, 0.1481 } }, D = { "ED_05", { 13.0508, 3.5662, 19.5854 }, { -1.2076, 2.2636, 0.2058 } }, C = { "EC_05", { 13.1028, 3.6052, 19.6336 }, { -1.2048, 2.2672, 0.2036 } } },
	{ I = { "EI_06", { 13.1135, 3.8179, 19.6390 }, { -1.2083, 2.3817, 0.1649 } }, D = { "ED_06", { 13.7221, 3.8004, 20.1825 }, { -1.2749, 2.3730, 0.2400 } }, C = { "EC_06", { 13.7803, 3.8649, 20.2336 }, { -1.2737, 2.3885, 0.2407 } } },
	{ I = { "EI_07", { 13.8542, 4.1764, 20.2976 }, { -1.3104, 2.5474, 0.2336 } }, D = { "ED_07", { 14.4023, 4.0151, 20.7331 }, { -1.3666, 2.4667, 0.3271 } }, C = { "EC_07", { 14.4620, 4.2246, 20.7842 }, { -1.3663, 2.5538, 0.3296 } } },
	{ I = { "EI_08", { 14.4932, 4.4924, 20.8590 }, { -1.4014, 2.6864, 0.3170 } }, D = { "ED_08", { 15.0470, 4.2066, 21.1739 }, { -1.4080, 2.5435, 0.4275 } }, C = { "EC_08", { 15.1087, 4.5419, 21.2226 }, { -1.4078, 2.6924, 0.4320 } } },
	{ I = { "EI_09", { 15.1110, 4.7737, 21.3258 }, { -1.4434, 2.8022, 0.4097 } }, D = { "ED_09", { 15.5938, 4.3808, 21.5465 }, { -1.4379, 2.6058, 0.5200 } }, C = { "EC_09", { 15.6567, 4.8245, 21.5951 }, { -1.4378, 2.8077, 0.5246 } } },
	{ I = { "EI_10", { 15.6653, 5.0289, 21.7080 }, { -1.4654, 2.8987, 0.5059 } }, D = { "ED_10", { 16.0591, 4.5427, 21.8810 }, { -1.4602, 2.6556, 0.5923 } }, C = { "EC_10", { 16.1227, 5.0810, 21.9302 }, { -1.4601, 2.9035, 0.5958 } } },
	{ I = { "EI_11", { 16.1500, 5.2661, 22.0597 }, { -1.4824, 2.9797, 0.5804 } }, D = { "ED_11", { 16.4629, 4.7446, 22.1869 }, { -1.4787, 2.7189, 0.6440 } }, C = { "EC_11", { 16.5266, 5.3186, 22.2449 }, { -1.4786, 2.9832, 0.6414 } } },
	{ I = { "EI_12", { 16.5836, 5.4909, 22.3675 }, { -1.4981, 3.0487, 0.6426 } }, D = { "ED_12", { 16.8259, 4.9341, 22.4525 }, { -1.4969, 2.7703, 0.6852 } }, C = { "EC_12", { 16.8889, 5.5426, 22.5082 }, { -1.4968, 3.0504, 0.6812 } } },
	{ I = { "EI_13", { 16.9852, 5.6980, 22.6512 }, { -1.5161, 3.1049, 0.6857 } }, D = { "ED_13", { 17.1671, 5.0797, 22.6988 }, { -1.5175, 2.7958, 0.7095 } }, C = { "EC_13", { 17.2288, 5.7477, 22.7497 }, { -1.5174, 3.1046, 0.7050 } } },
	{ I = { "EI_14", { 17.3573, 5.8881, 22.9013 }, { -1.5380, 3.1611, 0.6924 } }, D = { "ED_14", { 17.4860, 5.1737, 22.9161 }, { -1.5414, 2.8039, 0.6998 } }, C = { "EC_14", { 17.5454, 5.9366, 22.9630 }, { -1.5412, 3.1596, 0.6941 } } },
	{ I = { "EI_15", { 17.6278, 6.0040, 21.8175 }, { -1.5601, 3.2419, 1.3005 } }, D = { "ED_15", { 17.7029, 5.1587, 21.8175 }, { -1.5641, 2.8193, 1.3005 } }, C = { "EC_15", { 17.7595, 6.0549, 21.8597 }, { -1.5638, 3.2415, 1.2956 } } },
	{ I = { "EI_16", { 17.7823, 4.8723, 21.7131 }, { -1.5774, 2.7504, 1.3792 } }, D = { "ED_16", { 17.8103, 4.9520, 21.4113 }, { -1.5813, 2.7903, 1.5301 } }, C = { "EC_16", { 17.8632, 5.0086, 21.7556 }, { -1.5810, 2.7928, 1.3745 } } },
	{ I = { "EI_17", { 17.8568, 4.7802, 21.6970 }, { -1.5916, 2.8086, 1.4003 } }, D = { "ED_17", { 17.8577, 4.8235, 21.3153 }, { -1.5921, 2.8282, 1.5912 } }, C = { "EC_17", { 17.9081, 4.8790, 21.7391 }, { -1.5910, 2.8300, 1.3956 } } },
	{ I = { "EI_18", { 0.2324, 0.4908, 0.4114 }, { 6.3947, 1.4415, -5.4216 } }, D = { "ED_18", { 0.3295, 0.5266, 0.4398 }, { 6.3461, 1.4236, -5.4359 } }, C = { "EC_18", { 0.3811, 0.5792, 0.4915 }, { 6.3475, 1.4283, -5.4332 } } },
}
-- ====================================================================================================================
-- FILM V54 (23/12/2026), choix de Clément : dans la caisse, dehors par-dessus l'épaule (éclat, index), le gros moment
-- (l'objet sort du cadre, devant la barre du haut), la pesée (il grandit, le joueur rapetisse, le toit casse s'il dépasse).
-- Rien n'est tiré ici : objet, poids, cote, mutation et taille viennent de `result`. Aucun à-coup : chaque courbe est continue.
-- ====================================================================================================================
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local PI, sin, cos, exp, abs, log, max, min, sqrt, floor = math.pi, math.sin, math.cos, math.exp, math.abs, math.log, math.max, math.min, math.sqrt, math.floor
local INF = math.huge
local UN = V3(1, 1, 1)
local hex = Color3.fromHex
local BLANC, NOIR = hex("F3F1EC"), Color3.new(0, 0, 0)
local INERTE = { Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false }

local function mel(a, b, u) return a + (b - a) * u end
local function lisse(a, b, x) return ease((x - a) / (b - a)) end
-- 0 -> 1 avec un petit dépassement : un palier se sent sans arrêter le mouvement
local function bump(t, d)
	d = d or 0.22
	return if t <= 0 then 0 else 1 - exp(-t * 3.2 / d) * (cos(t * 4.2 / d) + 0.35 * sin(t * 4.2 / d))
end

-- Le dosage : la seule chose qui change d'une rareté à l'autre (secondes, sauf haut et passe).
--   dedans : vue de l'intérieur de la caisse ; charge : elle blanchit et gonfle en `coups` poussées ; index : le défilé, faux arrêt compris ;
--   attente : la dernière ombre, seule, sans un mot ; cote : « 1 IN N » grimpe puis tient ; noir : les bandes fermées ; saut : le bond ;
--   haut : sa hauteur en part de l'objet ; bande : il passe devant ; rayons : la matière du gros moment ; tenue : la fin
-- OUVERTURE ENTIÈRE (25/12) : combien de silhouettes à chaque ouverture du couvercle ; la dernière est un appât, jamais l'objet gagné
local ETAPES = { Common = { 3 }, Uncommon = { 2, 2 }, Rare = { 3, 2 }, Epic = { 3, 3 }, Legendary = { 3, 3, 2 }, Mythic = { 3, 3, 2 }, Secret = { 3, 3, 3, 2 }, Divine = { 3, 3, 3, 2 } }
local ECRASEUR = { Rare = true, Epic = true, Legendary = true, Mythic = true, Secret = true, Divine = true }
-- centre, taille, couvercle : les morceaux de la caisse (cotes 3,2 x 3,9 x 3,05) ; centre, distance, angle, hauteur, épaisseur, vrille, durée, taille : les dalles
local MORCEAUX = { { -1.32, 1.21, -0.871, 1.06, 2.03, 1.52, 0 }, { 1.27, 0.619, -1.17, 0.903, 1.39, 1.62, 0 }, { -1.37, 1.12, 0.802, 1.02, 2.03, 1.54, 0 }, { 1.31, 1.11, 1.09, 0.923, 2.03, 1.37, 0 }, { -0.357, 1.03, -1.48, 1.72, 1.91, 0.116, 0 }, { 0.977, 1.54, -1.37, 2.05, 1.67, 0.533, 0 }, { -0.503, 1.48, 1.5, 2.18, 1.71, 0.044, 0 }, { 0.269, 0.365, 1.47, 1.81, 1.43, 0.0816, 0 }, { -1.47, 0.863, -0.00124, 0.253, 1.57, 1.65, 0 }, { 1.42, 1.16, 0.0176, 0.334, 2.03, 2.13, 0 }, { -0.856, 2.45, -0.864, 1.59, 0.978, 1.53, 1 }, { 0.88, 2.45, -0.859, 1.44, 0.977, 1.6, 1 }, { 0.0657, 3.13, -0.262, 1.5, 1.39, 1.51, 1 }, { -0.811, 2.69, 0.688, 1.3, 1.48, 1.58, 1 }, { 0.911, 2.47, 0.812, 1.54, 0.978, 1.56, 1 }, { -0.173, 2.8, 0.793, 1.01, 1.51, 1.41, 1 } }
local DALLES = { { -0.274, -0.348, 0.443, 0.35, 0.456, 0.266, -0.352, 0.707, 1.28, 1.37 }, { -0.908, 0.113, 0.915, 0.35, 0.502, 0.277, -0.56, 0.509, 1.02, 1.23 }, { -1.08, -1.08, 1.53, 0.245, 0.432, 0.264, 0.708, 0.663, 1.35, 1.25 }, { -1.69, 0.093, 1.69, 0.65, 0.566, 0.345, 0.147, 0.704, 0.995, 1.37 }, { -2.39, -1.12, 2.64, 0.245, 0.449, 0.246, -0.257, 0.673, 1.43, 1.47 }, { -2.74, -0.0627, 2.74, 1, 0.499, 0.226, -0.45, 0.536, 1.42, 1.36 }, { -3.52, -1.66, 3.89, 0.7, 0.159, 0.264, 0.467, 0.513, 1.7, 1.35 }, { -3.98, -0.615, 4.03, 0.7, 0.309, 0.249, -0.507, 0.517, 1.75, 1.56 }, { -4.98, -1.99, 5.36, 0.455, 0.148, 0.227, 0.209, 0.622, 1.71, 1.57 }, { -5.43, -0.599, 5.46, 0.65, 0.173, 0.336, 0.383, 0.529, 1.61, 1.89 }, { 0.818, 0.0838, 0.822, 0.35, 0.482, 0.384, -0.748, 0.519, 1.59, 1.19 }, { 0.106, -1.16, 1.16, 0.455, 0.811, 0.383, 0.19, 0.515, 1.36, 1.58 }, { 1.54, -0.391, 1.59, 1, 0.589, 0.246, -0.244, 0.511, 1.3, 1.49 }, { 0.903, -1.44, 1.7, 0.7, 0.597, 0.365, -0.0324, 0.559, 1.3, 1.34 }, { 2.99, -0.37, 3.01, 1, 0.249, 0.245, 0.0789, 0.61, 1.59, 1.58 }, { 2.11, -1.53, 2.61, 0.245, 0.442, 0.328, 0.704, 0.637, 1.39, 1.58 }, { 3.64, -1.64, 3.99, 0.455, 0.345, 0.272, 0.135, 0.591, 1.53, 1.85 }, { 3.06, -2.29, 3.82, 0.455, 0.343, 0.313, 0.0609, 0.715, 1.73, 1.47 }, { -0.13, 0.68, 0.692, 0.35, 0.445, 0.319, 0.0441, 0.534, 1.18, 1.46 }, { 0.911, 0.949, 1.31, 1, 0.68, 0.335, 0.111, 0.666, 1.36, 1.25 }, { 0.264, 2.17, 2.19, 0.35, 0.504, 0.281, 0.136, 0.693, 1.14, 1.53 }, { 1.46, 2.04, 2.51, 0.65, 0.518, 0.321, -0.267, 0.599, 1.3, 1.57 } }
local DOSAGE = {
	Common = { dedans = 0, charge = 0.80, coups = 2, index = 0.75, attente = 0.25, cote = 0.35, noir = 0.10, saut = 0.45, haut = 0.35, bande = false, rayons = 0, tenue = 0.75 },
	Uncommon = { dedans = 0.55, charge = 0.95, coups = 2, index = 0.95, attente = 0.28, cote = 0.50, noir = 0.14, saut = 0.58, haut = 0.30, bande = true, rayons = 4, tenue = 1.20 },
	Rare = { dedans = 0.60, charge = 1.10, coups = 3, index = 1.20, attente = 0.32, cote = 0.65, noir = 0.16, saut = 0.62, haut = 0.32, bande = true, rayons = 5, tenue = 1.35 },
	Epic = { dedans = 0.65, charge = 1.25, coups = 3, index = 1.45, attente = 0.36, cote = 0.80, noir = 0.18, saut = 0.66, haut = 0.34, bande = true, rayons = 7, tenue = 1.50 },
	Legendary = { dedans = 0.70, charge = 1.40, coups = 4, index = 1.70, attente = 0.40, cote = 1.00, noir = 0.20, saut = 0.70, haut = 0.36, bande = true, rayons = 9, tenue = 1.70 },
	Mythic = { dedans = 0.74, charge = 1.50, coups = 4, index = 1.90, attente = 0.44, cote = 1.15, noir = 0.24, saut = 0.74, haut = 0.36, bande = true, rayons = 10, tenue = 1.90 },
	Secret = { dedans = 0.80, charge = 1.60, coups = 4, index = 2.10, attente = 0.50, cote = 1.30, noir = 0.28, saut = 0.80, haut = 0.37, bande = true, rayons = 11, tenue = 2.10 },
	Divine = { dedans = 0.80, charge = 1.65, coups = 4, index = 2.20, attente = 0.50, cote = 1.40, noir = 0.30, saut = 0.82, haut = 0.38, bande = true, rayons = 12, tenue = 2.30 },
}
-- Config/Rarities (origin/main, 23/12) ; view.rareColors les remplace si l'hôte les donne
local TEINTE = { Common = "B0B7C3", Uncommon = "2FE08F", Rare = "2F9BFF", Epic = "A855F7", Legendary = "FFC21A", Mythic = "FF3B5C", Secret = "FF3B3B", Divine = "FFE9A8" }
-- l'éclat, sans texture : dedans, dehors, contour (réglage 2 de Clément pour Rare, Épique, Légendaire ; les autres déduits)
local ECLAT_TEINTES = {
	Legendary = { Color3.fromRGB(214, 84, 0), Color3.fromRGB(255, 186, 84), Color3.fromRGB(46, 18, 0) },
	Epic = { Color3.fromRGB(138, 70, 203), Color3.fromRGB(212, 166, 240), Color3.fromRGB(30, 15, 44) },
	Rare = { Color3.fromRGB(39, 127, 209), Color3.fromRGB(151, 201, 244), Color3.fromRGB(8, 28, 46) },
}
-- textes : les dégradés déjà en place (haut, milieu, bas)
local PALETTES = {
	Common = { "FFFFFF", "D5DAE3", "B0B7C3" }, Uncommon = { "DFFFEF", "7CF0B8", "2FE08F" }, Rare = { "DDF0FF", "66B8FF", "2F9BFF" },
	Epic = { "F0DDFF", "BE80FA", "A855F7" }, Legendary = { "FFF6B8", "FFD23F", "FF9F1A" }, Mythic = { "FFD9E0", "FF7F95", "FF3B5C" },
	Secret = { "FFD0C2", "FF8A73", "FF3B3B" }, Divine = { "FFFFFF", "FFF4CF", "FFE9A8" }, Cote = { "FFE0AA", "F6D097", "EFC185" },
}

-- ---------------------------------------------------------------- le résultat du serveur, puis le temps
local function preparer(result)
	local kg = result.Weight
	assert(finite(kg) and kg > 0, "Weight")
	assert(type(result.ScaleAt) == "function", "Missing ScaleAt")
	local pool, last = {}, nil
	for _, entry in result.Index do
		if entry.Zone == nil or entry.Zone == result.Zone then
			assert(finite(entry.Odds) and entry.Odds > 0, "Index.Odds")
			table.insert(pool, table.clone(entry))
			if entry.Id == result.ItemId then
				assert(not last, "Duplicate winner")
				last = #pool
			end
		end
	end
	assert(last, "Winner absent from zone Index")
	local win = pool[last]
	local plan = snapshot(result.Plan)
	local odds = result.Odds or (plan and plan.Odds)
	assert(finite(odds) and odds > 0, "Server odds")
	local D = table.clone(DOSAGE[win.Rarity] or DOSAGE.Legendary)
	local ECRASE = ECRASEUR[win.Rarity] == true
	local T = {}
	T.sol = if result.Grounded == true then 0 else 0.42 -- sans crochetage, la caisse tombe d'abord du rayon
	T.dehors = T.sol + D.dedans
	T.eclat = T.dehors + D.charge
	-- T.eclat : le couvercle s'ouvre pour la première fois. Chaque étape : il s'ouvre, les silhouettes défilent, s'arrêtent, il claque.
	local choix = {}
	for _, e in pool do if e.Id ~= win.Id then table.insert(choix, e) end end
	assert(#choix > 0, "Index trop court")
	local plans = ETAPES[win.Rarity] or ETAPES.Legendary
	local n = 0
	for _, x in plans do n += x end
	local slots, etapes, a, i = {}, {}, T.eclat, 0
	for e, combien in plans do
		local et = { o = a, premier = i + 1 }
		a += 0.10
		for j = 1, combien do
			i += 1
			local f = choix[1 + floor((#choix - 1) * (i - 1) / max(1, n - 1) + 0.5)]
			slots[i] = { f = f, n = f.Odds, at = a, arret = j == combien, etape = e }
			a += if j < combien then 0.15 + 0.03 * j else 0
		end
		if e < #plans then
			a += 0.56 + 0.10 * e -- le faux arrêt : on croit que c'est elle
			et.f = a
			a += 0.10 + 0.17 -- il claque, un temps fermé
		else
			T.ombre = a
			T.cote = T.ombre + D.attente * 0.5
			T.compte = T.cote + D.cote * 0.70
			T.noir = T.compte + max(D.cote * 0.30, 0.42)
			et.f = T.noir
		end
		etapes[e] = et
	end
	T.rev = T.noir + 0.10 + (if ECRASE then 0.40 else 0.12) -- le couvercle claque, puis le silence
	T.casse = if ECRASE then INF else T.rev - 0.08
	if ECRASE then D.saut = 0.43 end -- 0 : le couvercle saute ; 0,20 en l'air ; 0,36 il tombe ; 0,43 il écrase la caisse
	T.pose = T.rev + D.saut
	T.pesee = T.pose + (if ECRASE then 0.55 else 0)
	T.nom = T.rev + 0.40
	-- la pesée : un tronçon par palier ; juste avant le palier elle freine sur 99,x, puis elle passe
	local segs, x, depart = {}, T.pesee, min(if ECRASE then 4 else 1, kg * 0.5)
	local court = if win.Rarity == "Common" then 0.6 else 1
	for _, borne in { { 10, 0.33, 0.07 }, { 100, 0.50, 0.14 }, { 1000, 0.70, 0.18 }, { 10000, 0.85, 0.20 } } do
		if borne[1] < kg and depart < borne[1] then
			local d, c = borne[2] * court, borne[3] * court
			table.insert(segs, { a = depart, b = borne[1], t0 = x, t1 = x + d, t2 = x + d + c })
			x += d + c
			depart = borne[1]
		end
	end
	local reste = (0.32 + 0.42 * min(1, log(kg / depart) / log(10))) * court
	table.insert(segs, { a = depart, b = kg, t0 = x, t1 = x + reste, t2 = x + reste, fin = true })
	T.poids = x + reste
	T.titre = T.poids + 0.02
	T.rappel = T.titre + (if kg >= 250 then 0.90 else 0) -- le titre de poids laisse la place au nom
	-- sous 100 kg rien ne casse : une fois le poids connu, on rend la main tout de suite
	local tenue = if kg < 100 then max(0.55, D.tenue * 0.34) else D.tenue
	T.retour = T.rappel + tenue -- puis il glisse jusqu'au joueur
	T.fin = T.retour + 1.05
	return {
		win = win, kg = kg, odds = odds, tenue = tenue, plan = plan, slots = slots, segs = segs, etapes = etapes, ecrase = ECRASE, T = T, D = D, box = result.ShelfBox, base = result.Base,
		mut = if type(result.Mutation) == "table" then table.clone(result.Mutation) else result.Mutation, scaleAt = result.ScaleAt,
		grounded = result.Grounded == true, pickScale = math.clamp(result.PickScale or 1, 1, 1.32), from = result.PickFrom, warm = result.Warm,
		store = result.Store, r = T.rev, len = T.fin,
	}
end

-- L'état du film à `t`, sans aucune instance (même table que la V29 : t, age, k, mass, shownMass, slot, stage, phase, progress).
local function etat(q, t, reduced)
	local T, age = q.T, t - q.T.rev
	local mass, stage, phase = q.segs[1].a, 0, 0
	for i, s in q.segs do
		if t >= s.t0 then
			if t < s.t1 then
				-- c'est la TAILLE qui grandit régulièrement ; le poids affiché suit (ScaleAt change de pente à 500 et 1 000 kg)
				local b, u = if s.fin then s.b else s.b * 0.994, ease((t - s.t0) / (s.t1 - s.t0))
				local ka, kb = q.scaleAt(s.a), q.scaleAt(b)
				mass = s.a * (b / s.a) ^ u
				if kb > ka * 1.02 and u > 0 and u < 1 then
					local but, lo, hi = ka * (kb / ka) ^ u, s.a, b
					for _ = 1, 24 do
						mass = sqrt(lo * hi)
						if q.scaleAt(mass) < but then lo = mass else hi = mass end
					end
				end
			elseif t < s.t2 then
				mass = s.b * mel(0.994, 0.9995, (t - s.t1) / (s.t2 - s.t1))
			else
				mass, stage, phase = s.b, i, t - s.t2
			end
		end
	end
	if t >= T.poids then mass = q.kg end
	local shown = if mass >= 100 and stage > 0 then floor(mass) else floor(mass * 10) / 10
	if t >= T.poids then shown = q.kg elseif stage > 0 and mass == q.segs[stage].b then shown = mass end
	local k = q.scaleAt(max(mass, 1e-3))
	assert(finite(k) and k > 0, "ScaleAt must return a positive ratio")
	local slot = 0
	if t >= T.eclat and t < T.rev then
		for i, u in q.slots do if t >= u.at and t < q.etapes[u.etape].f + 0.07 then slot = i end end
	end
	local base = q.segs[1].a
	local progress = if q.kg > base then sat(log(mass / base) / log(q.kg / base)) else 1
	return { t = t, age = age, k = k, mass = mass, shownMass = shown, stage = stage, phase = phase, progress = progress, slot = slot,
		indexId = if slot > 0 then q.slots[slot].f.Id else nil, slam = if stage > 0 and not reduced then exp(-phase * 11) else 0, beat = 0, tension = 0, swing = 0, lift = 0, fall = 0 }
end

-- Courbe lue par Shared/StoreSmash/Film (casse chez les autres joueurs) : mêmes champs que la V29.
local function chronologie(result)
	local q = preparer(result)
	return table.freeze({ duration = q.len, reveal = q.r, sample = function(elapsed)
		assert(finite(elapsed), "elapsed")
		return etat(q, min(elapsed, q.len), false)
	end })
end

-- Les repères sonores : les noms et les gains de PartitionArcade, posés sur les instants de ce film.
local function reperes(q, arcade)
	local gains = {}
	for _, piste in { "Colossal", "Huge", "Commun" } do
		for _, c in assert(arcade[piste], "Missing Arcade track") do gains[c[2]] = c[3] end
	end
	local out = {}
	local function add(at, nom)
		if gains[nom] then table.insert(out, { at, nom, gains[nom] }) end
	end
	add(q.T.sol + 0.015, "Unlock")
	add(q.T.sol + (if q.D.dedans > 0 then 0.10 else 0.20), "Lid")
	for i, s in q.slots do add(s.at, "Roll" .. min(8, i - 1)) end
	for _, e in q.etapes do add(e.o, "Lid") add(e.f + 0.10, "Unlock") end -- un son par geste
	add(if q.ecrase then q.T.pose else q.T.rev, "Prize")
	for _, s in q.segs do
		local nom = if s.b <= 10 then "10" elseif s.b <= 100 then "100" elseif s.b <= 1000 then "1000" else "10000"
		if s.fin and q.kg >= 100 then
			if q.kg <= 10000 then add(s.t0, if q.kg == 10000 then "Rise10000" else "Rise500") end
			add(s.t2, if q.kg >= 10000 then "Final10000" else "Final500")
		elseif not s.fin then
			add(s.t0, "Rise" .. nom)
			add(s.t2, "Hit" .. nom)
		end
	end
	table.sort(out, function(a, b) return a[1] < b[1] end)
	return out
end

-- ---------------------------------------------------------------- outils communs
local function mk(classe, parent, props)
	local o = Instance.new(classe)
	for k, v in props or {} do o[k] = v end
	o.Parent = parent
	return o
end
local function bloc(parent, props)
	local o = Instance.new("Part")
	for k, v in INERTE do o[k] = v end
	o.CastShadow = false
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end
local function neutre(m)
	for _, t in m:GetTags() do m:RemoveTag(t) end
	for _, p in m:GetDescendants() do
		for _, t in p:GetTags() do p:RemoveTag(t) end
		if p:IsA("BasePart") then
			for k, v in INERTE do p[k] = v end
			p.LocalTransparencyModifier = 0
		elseif p:IsA("LuaSourceContainer") or p:IsA("ParticleEmitter") or p:IsA("Light") or p:IsA("Highlight") or p:IsA("LayerCollector") or p:IsA("Beam") or p:IsA("Trail") or p:IsA("Sound") then
			p:Destroy()
		end
	end
end
local function nu(p) -- la même pièce sans texture
	if p:IsA("MeshPart") then p.TextureID = "" end
	for _, c in p:GetChildren() do
		if c:IsA("SurfaceAppearance") or c:IsA("Decal") then c:Destroy() elseif c:IsA("SpecialMesh") then c.TextureId = "" end
	end
	p.Material = Enum.Material.SmoothPlastic
	p.Reflectance = 0
end

-- ---------------------------------------------------------------- le joueur : une copie de son avatar, posée os par os
-- R15, joints Motor6D ou AnimationConstraint. Les pieds ne bougent jamais. Aucune expression du visage.
local function joueur(avatar, parent)
	local arch = avatar.Archivable
	avatar.Archivable = true
	local rig = avatar:Clone()
	avatar.Archivable = arch
	if not rig then return nil end
	local liens = {}
	for _, j in rig:GetDescendants() do
		local a, b, ca, cb = nil, nil, nil, nil
		if j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 then
			a, b, ca, cb = j.Attachment0.Parent, j.Attachment1.Parent, j.Attachment0.CFrame, j.Attachment1.CFrame
		elseif j:IsA("Motor6D") and j.Part0 and j.Part1 then
			a, b, ca, cb = j.Part0, j.Part1, j.C0, j.C1
		end
		if a and b and a:IsA("BasePart") and b:IsA("BasePart") then table.insert(liens, { a, b, ca, cb }) end
	end
	local racine = rig:FindFirstChild("HumanoidRootPart")
	local tete, pg, pd = rig:FindFirstChild("Head"), rig:FindFirstChild("LeftFoot"), rig:FindFirstChild("RightFoot")
	if not (racine and tete and pg and pd) then rig:Destroy() return nil end
	local ordre, place = {}, { [racine] = true }
	repeat
		local n = 0
		for _, l in liens do
			if place[l[1]] and not place[l[2]] then
				place[l[2]] = true
				n += 1
				table.insert(ordre, l)
			end
		end
	until n == 0
	if #ordre < 14 then rig:Destroy() return nil end
	-- accessoires : collés au membre dont ils partagent un point d'attache, sinon à la tête
	local points, colles = {}, {}
	for p in place do
		for _, a in p:GetChildren() do if a:IsA("Attachment") then points[a.Name] = a end end
	end
	for _, p in rig:GetDescendants() do
		if p:IsA("BasePart") and not place[p] then
			local hote, rel = tete, nil
			for _, a in p:GetChildren() do
				if a:IsA("Attachment") and points[a.Name] then
					hote = points[a.Name].Parent
					rel = points[a.Name].CFrame * a.CFrame:Inverse() -- juste même si l'accessoire n'est pas encore soudé
				end
			end
			table.insert(colles, { p, hote, rel or hote.CFrame:ToObjectSpace(p.CFrame) })
		end
	end
	neutre(rig)
	for _, x in rig:GetDescendants() do
		if x:IsA("Constraint") or x:IsA("JointInstance") or x:IsA("WeldConstraint") then x:Destroy() end
	end
	racine.Transparency = 1
	rig.Name = "Joueur"
	rig.Parent = parent
	local moi = { rig = rig, tete = tete }
	local function articuler(cf, p)
		racine.CFrame = cf
		for _, l in ordre do
			local n, T = l[2].Name, CFrame.identity
			if n == "UpperTorso" then T = ANG(-p.penche, 0, 0)
			elseif n == "Head" then T = ANG(p.leve, 0, 0)
			elseif n == "LeftUpperArm" then T = ANG(p.bras[1], 0, -p.bras[2])
			elseif n == "RightUpperArm" then T = ANG(p.bras[1], 0, p.bras[2])
			elseif n == "LeftLowerArm" or n == "RightLowerArm" then T = ANG(p.bras[3], 0, 0) end
			l[2].CFrame = l[1].CFrame * l[3] * T * l[4]:Inverse()
		end
		for _, c in colles do c[1].CFrame = c[2].CFrame * c[3] end
	end
	local DROIT = { penche = 0, leve = 0, bras = { 0, 0.05, 0 } }
	articuler(CFrame.identity, DROIT)
	local pied = -min(pg.Position.Y - pg.Size.Y / 2, pd.Position.Y - pd.Size.Y / 2)
	moi.taille = tete.Position.Y + tete.Size.Y / 2 + pied
	function moi.poser(cf, p) articuler(cf * CF(0, pied, 0), p) end
	return moi
end

-- ---------------------------------------------------------------- le toit et les murs (V38b, validée)
-- Mêmes plaques, mêmes vitesses, mêmes bouts de toit qui pendent. Une seule différence : le plafond est découpé par
-- GeometryService:FragmentAsync (déjà utilisé par la vitre du jeu) et non par EditableMesh, que le jeu n'utilise pas.
-- R : repère du magasin (origine sous la caisse, +Z vers la rue). centre(t), rayon(t) : l'objet dans R.
local function casse(o)
	local R, parent, TEL, cacher, reduit = o.R, o.parent, o.tel, o.cacher, o.reduit
	local alea = Random.new(4)
	local toit, murs0, dessus, facade, meubles = {}, {}, {}, {}, {}
	local function dem(p)
		local c = R:ToObjectSpace(p.CFrame)
		local z = p.Size
		local function a(x, y, w) return (abs(x) * z.X + abs(y) * z.Y + abs(w) * z.Z) / 2 end
		local r, u, l = c.RightVector, c.UpVector, c.LookVector
		return c.Position, V3(a(r.X, u.X, l.X), a(r.Y, u.Y, l.Y), a(r.Z, u.Z, l.Z))
	end
	local pieces, nomme = {}, false
	for _, p in o.magasin:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 0.98 then
			local q, e = dem(p)
			table.insert(pieces, { p = p, q = q, e = e })
			if p.Name == "Ceiling" then nomme = true end
		end
	end
	local function estToit(x)
		if nomme then return x.p.Name == "Ceiling" or string.sub(x.p.Name, 1, 12) == "CeilingLight" end
		return x.e.Y < 1.3 and x.e.X > 6 and x.e.Z > 6 and x.q.Y - x.e.Y > 8
	end
	local ciel, bord = INF, { -INF, INF, -INF, INF } -- plafond ; gauche, droite, fond, devant
	local lo, hi = V3(INF, INF, INF), V3(-INF, -INF, -INF)
	for _, x in pieces do
		if estToit(x) then
			table.insert(toit, x)
			if not nomme or x.p.Name == "Ceiling" then
				ciel = min(ciel, x.q.Y - x.e.Y)
				lo, hi = lo:Min(x.q - x.e), hi:Max(x.q + x.e)
			end
		end
	end
	if ciel == INF then return nil end
	bord = { lo.X, hi.X, lo.Z, hi.Z }
	local zf = o.facade or bord[4]
	for _, x in pieces do
		local p, q, e = x.p, x.q, x.e
		if estToit(x) then continue end
		local n = p.Name
		local mur = n == "SideWall_L" or n == "SideWall_R" or n == "BackWall" or string.sub(n, 1, 8) == "TopBand_" or string.sub(n, 1, 10) == "InnerWall_"
		if not mur and not nomme then mur = e.Y > 4 and min(e.X, e.Z) < 1.3 and max(e.X, e.Z) > 4 and q.Z < zf - 4 and q.Y - e.Y < 4 end
		if mur then table.insert(murs0, x)
		elseif q.Y - e.Y > ciel - 0.3 then table.insert(dessus, x)
		elseif q.Z > zf - 4 and q.Y + e.Y > 0.6 then table.insert(facade, x)
		elseif q.Y + e.Y > 0.15 and q.Y + e.Y < 12 and max(e.X, e.Z) < 9 and string.find(n, "Floor") == nil and n ~= "Tile" then table.insert(meubles, x) end
	end
	local function grand(a, b) return a.e.X * a.e.Y + a.e.X * a.e.Z + a.e.Y * a.e.Z > b.e.X * b.e.Y + b.e.X * b.e.Z + b.e.Y * b.e.Z end
	for _, l in { toit, murs0, dessus, facade } do table.sort(l, grand) end -- triés ici, pas à l'image du choc
	local S = { ciel = ciel, zf = zf, bord = bord, bouges = 0, tailles = 0, montres = 0 } -- bouges, tailles, montres : lus par le lanceur du LAB
	-- ce que l'objet recouvre en grandissant : caché quand il l'atteint, jamais avant
	function S.manger(c, r)
		for i = #meubles, 1, -1 do
			local x = meubles[i]
			local dx, dz = max(0, abs(x.q.X - c.X) - x.e.X), max(0, abs(x.q.Z - c.Z) - x.e.Z)
			if dx * dx + dz * dz < r * r then
				cacher(x.p)
				table.remove(meubles, i)
			end
		end
	end
	-- la caméra sort dans la rue : la façade derrière elle disparaît au moment où elle la traverse
	-- cacher des centaines de pièces d'un coup coûtait la pire image : les plus grandes tout de suite, les autres sur les images suivantes
	local file = {}
	local function etaler(l, images)
		table.insert(file, { l = table.clone(l), i = 1, n = max(12, math.ceil(#l / images)) })
		table.clear(l)
	end
	function S.suite()
		for _, f in file do
			for _ = 1, f.n do
				local x = f.l[f.i]
				if not x then break end
				cacher(x.p)
				f.i += 1
			end
		end
	end
	function S.sortir() etaler(facade, 3) end
	function S.preparer() etaler(dessus, 8) end
	local plaques, murs, fait, faitMurs = {}, {}, false, false
	local TC, F = o.TC, 1 / 30
	S.pret = TC == INF
	function S.casser() end
	function S.compte() return 0, 0 end
	if TC == INF then return S end
	local C0 = o.centre
	local CREUX = {}
	local function reste(cote, u) -- hauteur du mur qui reste, la même pour tout un pan
		local k = cote .. floor(u / 7)
		if not CREUX[k] then CREUX[k] = if alea:NextNumber() < 0.3 then alea:NextNumber(3.2, 6) else alea:NextNumber(7, 12.6) end
		return CREUX[k]
	end
	local PM = if TEL then 11 else 5.6
	-- tout ce qui doit apparaître au choc : montré un peu à la fois pendant la pesée, caché derrière le vrai plafond et les vrais murs
	local aMontrer, iM = {}, 1
	for _, x in murs0 do
		local p, c0, e = x.p, x.q, x.e
		local surX, bande, dedans = e.X > e.Z, string.sub(p.Name, 1, 8) == "TopBand_", string.sub(p.Name, 1, 5) == "Inner"
		local L, ep, H = 2 * max(e.X, e.Z), 2 * min(e.X, e.Z), 2 * e.Y
		local n = math.ceil(L / (if bande then PM * 1.7 else PM))
		local bas = c0.Y - e.Y
		local cote = if surX then "B" elseif c0.X < (bord[1] + bord[2]) / 2 then "L" else "R"
		for i = 1, n do
			local u, w = (i - 0.5) / n * L - L / 2, L / n
			local q = c0 + (if surX then V3(u, 0, 0) else V3(0, 0, u))
			local h = reste(cote, (if surX then q.X else q.Z) + 200) + 2.8 * math.noise(i * 0.73, 3.1, c0.X * 0.01)
			h = max(2.4, min(H - 0.8, h))
			if dedans then h -= 0.7 end
			if bande then h = 0 end
			local ecart = 0.06 * (if surX then V3(0, 0, -1) else V3(if cote == "L" then -1 else 1, 0, 0)) -- vers l'extérieur : invisible depuis la salle
			local function tranche(y0, y1)
				local b = bloc(parent, { Name = "Mur", Color = p.Color, Material = p.Material, MaterialVariant = p.MaterialVariant, Transparency = 1,
					Size = if surX then V3(w, y1 - y0, ep) else V3(ep, y1 - y0, w), CFrame = R * CF(V3(q.X, bas + (y0 + y1) / 2, q.Z) + ecart) })
				table.insert(aMontrer, b)
				return b
			end
			if not bande then table.insert(murs, tranche(0, h)) end
			local m = tranche(h, H)
			local pl = if surX then V3(alea:NextNumber(-0.3, 0.3), 0, -1) else V3(if cote == "L" then -1 else 1, 0, alea:NextNumber(-0.3, 0.3))
			local loc = V3(q.X, bas + (h + H) / 2, q.Z)
			local di = (V3(loc.X, 0, loc.Z) - V3(C0.X, 0, C0.Z)).Magnitude
			table.insert(plaques, { o = m, p = loc, z = m.Size, r = CFrame.identity, t = TC + 4 * F + di / 150, v = pl * alea:NextNumber(9, 17) + V3(0, alea:NextNumber(3, 11), 0),
				ax = V3(pl.Z, 0, -pl.X).Unit, w = -alea:NextNumber(1.6, 3.4), di = di, mur = true })
		end
	end
	-- une plaque de toit : un morceau de plafond et son dos gris de béton
	local places = if TEL then { V3(-26, 0.5, 8), V3(27, 0.5, -10), V3(30, 0.5, 56), V3(-36, 0.5, 55) }
		else { V3(-27, 0.5, 22), V3(-25, 0.5, -8), V3(-28, 0.5, -26), V3(26, 0.5, 14), V3(28, 0.5, -14), V3(22, 0.5, -34), V3(25, 0.5, 34), V3(-24, 0.5, 38), V3(30, 0.5, 57), V3(22, 0.5, 62), V3(-36, 0.5, 56), V3(-30, 0.5, 64) }
	local function plaque(m, lampe, ey) -- ey : demi-épaisseur du plafond qu'elle remplace
		for k, v in INERTE do m[k] = v end
		m.Name, m.Transparency, m.CastShadow, m.Parent = "Plaque", 1, false, parent
		local q, z = R:PointToObjectSpace(m.Position), m.Size
		local r0 = m.CFrame.Rotation
		m.CFrame = R * CF(q.X, q.Y + max(0, z.Y / 2 - ey) + 0.06, q.Z) * (R.Rotation:Inverse() * r0)
		table.insert(aMontrer, m)
		local dos = nil
		if not lampe then
			dos = m:Clone()
			dos.Color, dos.Material, dos.CastShadow, dos.Size, dos.Parent = hex("9AA3AE"), Enum.Material.Plastic, not TEL, V3(z.X, 0.7, z.Z), parent
			dos.CFrame = R * CF(q.X, q.Y + ey + 0.42, q.Z) * (R.Rotation:Inverse() * r0)
			table.insert(aMontrer, dos)
		end
		local rel = q - V3(C0.X, 0, C0.Z)
		local di, k = sqrt(rel.X ^ 2 + rel.Z ^ 2), alea:NextNumber(0.85, 1.2)
		local sx = if abs(q.X - o.axe) > 1.5 then math.sign(q.X - o.axe) else (if alea:NextNumber() < 0.5 then -1 else 1)
		local x = { o = m, dos = dos, p = q, z = z, r = R.Rotation:Inverse() * r0, t = if rel.Z > -4 then TC + F + di / 420 else TC + 3 * F + di / 190, di = di, w = (2.4 + 2.6 * alea:NextNumber()) * sx,
			ax = V3(0, 0.15 * (k - 1), -1).Unit }
		-- sur les côtés : sorti de l'axe avant que la caméra passe
		x.v = V3(sx * max(if rel.Z > -4 then 66 else 44, (40 - abs(q.X - o.axe)) / 0.42) * k, 9 + 6 * k, (if q.Z < -18 then -14 else 2) * k)
		local g, d, b = q.X - z.X / 2 < bord[1] + 0.2, q.X + z.X / 2 > bord[2] - 0.2, q.Z - z.Z / 2 < bord[3] + 6
		if (g or d or b) and not lampe and alea:NextNumber() < 0.62 then
			local c = if g then "L" elseif d then "R" else "B"
			local h = reste(c, (if c == "B" then q.X else q.Z) + 200)
			if (V3(q.X, 0, q.Z) - V3(o.joueur.X, 0, o.joueur.Z)).Magnitude > 14 then
				x.pend = { c = c, h = max(3.5, min(ciel - 0.6, h + 0.4)), a = math.rad(alea:NextNumber(24, 58)) }
			end
		end
		if dos and not x.pend and abs(q.X) > 9 then
			for i, B in places do
				if B.X * q.X > 0 and abs(B.Z - q.Z) < 26 and (B - o.joueur).Magnitude > 12 then
					x.B, x.T, x.tas, x.y, x.k = B, 0.62 + 0.2 * alea:NextNumber(), alea:NextNumber(-0.16, 0.16), alea:NextNumber(0, 6), alea:NextNumber(0.45, 0.72)
					table.remove(places, i)
					break
				end
			end
		end
		table.insert(plaques, x)
	end
	task.spawn(function()
		for _, x in toit do
			local p, morceaux = x.p, nil
			if x.e.X > 6 and x.e.Z > 6 then
				local c = R * CF(x.q)
				local sites = {}
				for _, g in (if TEL then { { -5, -3 }, { 4, -5 }, { 1, 6 } } else { { -6, -2 }, { 1, -7 }, { 7, 0 }, { -1, 6 }, { 0, -0.5 } }) do
					local s = V3(C0.X + g[1], x.q.Y, C0.Z + g[2])
					if abs(s.X - x.q.X) < x.e.X and abs(s.Z - x.q.Z) < x.e.Z then table.insert(sites, R * s) end
				end
				local nx, nz = if TEL then 3 else 4, if TEL then 4 else 6
				for a = 1, nx do
					for b = 1, nz do
						local u = ((a - 0.5) / nx * 2 - 1) * x.e.X + alea:NextNumber(-0.42, 0.42) * 2 * x.e.X / nx
						local w = ((b - 0.5) / nz * 2 - 1) * x.e.Z + alea:NextNumber(-0.42, 0.42) * 2 * x.e.Z / nz
						table.insert(sites, c * V3(u, 0, w))
					end
				end
				local plein = bloc(nil, { Color = p.Color, Material = p.Material, MaterialVariant = p.MaterialVariant, Size = V3(2 * x.e.X, max(0.24, min(1, 2 * x.e.Y)), 2 * x.e.Z), CFrame = c })
				local ok, liste = pcall(o.fragment, plein, sites)
				if ok and type(liste) == "table" and #liste > 3 then
					morceaux = {}
					for _, f in liste do table.insert(morceaux, if typeof(f) == "Instance" then f else f.Instance) end
				end
				plein:Destroy()
			end
			if S.mort then
				for _, m in morceaux or {} do m:Destroy() end
				return
			end
			if morceaux then
				for _, m in morceaux do plaque(m, false, x.e.Y) end
			else -- lampes, ou découpe refusée : des dalles inégales
				local PP = if TEL then 14 else 11
				local na, nb = max(1, math.ceil(2 * x.e.X / PP)), max(1, math.ceil(2 * x.e.Z / PP))
				local function coupes(n)
					local w, so, out, y = {}, 0, {}, -0.5
					for i = 1, n do w[i] = alea:NextNumber(0.45, 1.6) so += w[i] end
					for i = 1, n do out[i] = { y + w[i] / so / 2, w[i] / so } y += w[i] / so end
					return out
				end
				for _, b in coupes(nb) do
					for _, a in coupes(na) do
						plaque(bloc(nil, { Color = p.Color, Material = p.Material, MaterialVariant = p.MaterialVariant, Size = V3(2 * x.e.X * a[2], min(0.6, 2 * x.e.Y), 2 * x.e.Z * b[2]),
							CFrame = R * CF(x.q + V3(a[1] * 2 * x.e.X, 0, b[1] * 2 * x.e.Z)) }), max(x.e.X, x.e.Z) < 6, x.e.Y)
					end
				end
			end
		end
		S.pret = true
	end)
	local VP, VC, nv = {}, {}, 0
	local RR, G = R.Rotation, R:VectorToWorldSpace(V3(0, -32, 0))
	local function lacher(x, m) -- la même place que `placer`, déjà en repère du monde : trois fois moins de calculs pour les morceaux qui tombent
		nv += 1
		VP[nv], VC[nv] = x.o, m
		if x.dos then
			nv += 1
			VP[nv], VC[nv] = x.dos, m * x.rd
		end
	end
	local function placer(x, cf)
		nv += 1
		VP[nv], VC[nv] = x.o, R * cf * x.r
		if x.dos then
			nv += 1
			VP[nv], VC[nv] = x.dos, R * cf * CF(0, 0.42 * (x.e or 1), 0) * x.r
		end
	end
	local function tailler(x, k) -- la taille coûte bien plus cher que la place : par pas de 10 %, et seulement pour les dalles qui se posent
		if abs(k - (x.e or 1)) < 0.10 then return true end
		if S.tailles >= 2 then return false end -- deux au plus par image : les autres attendent la suivante
		S.tailles += 1
		x.e = k
		x.o.Size = V3(x.z.X * k, x.z.Y, x.z.Z * k)
		if x.dos then x.dos.Size = V3(x.z.X * k, 0.7, x.z.Z * k) end
		return true
	end
	local enfouis, iE = {}, 1 -- sous le sol, donc déjà invisibles : cachés pour de bon, huit par image
	local function montrer(n)
		S.montres = 0
		for _ = 1, n do
			local p = aMontrer[iM]
			if not p then return end
			iM += 1
			S.montres += 1
			p.Transparency = 0
		end
	end
	function S.casser(t)
		S.bouges, S.tailles, S.montres = 0, 0, 0
		if S.pret and t < TC - 1e-4 then montrer(16) end
		if t < TC - 1e-4 then return end
		for _ = 1, 8 do
			local x = enfouis[iE]
			if not x then break end
			iE += 1
			x.o.Transparency = 1
			if x.dos then x.dos.Transparency = 1 end
		end
		if not fait then
			fait = true
			montrer(#aMontrer) -- ce qui reste (rien, sauf si la pesée a été très courte)
			for i = #toit, 1, -1 do -- le plafond tout de suite, les lampes sur les deux images suivantes, sous l'éclair
				if not nomme or toit[i].p.Name == "Ceiling" then cacher(table.remove(toit, i).p) end
			end
			etaler(toit, 2)
		elseif not faitMurs then -- les murs une image plus tard : ils ne bougent qu'à partir de 0,13 s
			faitMurs = true
			etaler(murs0, 3)
		end
		nv = 0
		for _, x in plaques do
			if x.fini then continue end
			local a = t - x.t
			if a <= 0 and x.mur then continue
			elseif a <= 0 then
				local tr = if reduit then 0 else 0.16 * sat((t - TC) / 0.1) * math.noise(t * 38, x.di)
				placer(x, CF(x.p + V3(0, tr + 0.5 * max(0, 1 - x.di / 14) * sat((t - TC) / (3 * F)), 0)))
			elseif x.pend then -- accrochée au mur, elle bascule vers le bas
				local q = x.pend
				local u = 1 - (1 - sat(a / 0.34)) ^ 2
				local an = (q.a + 0.05 * exp(-5 * a) * sin(16 * a)) * u
				local W, h = if q.c == "B" then x.z.Z else x.z.X, x.p.Y + (q.h - x.p.Y) * u
				local gond = if q.c == "B" then V3(x.p.X, h, x.p.Z - W / 2) else V3(x.p.X + (if q.c == "L" then -W / 2 else W / 2), h, x.p.Z)
				placer(x, CF(gond) * (if q.c == "B" then ANG(an, 0, 0) * CF(0, 0, W / 2) elseif q.c == "L" then ANG(0, 0, -an) * CF(W / 2, 0, 0) else ANG(0, 0, an) * CF(-W / 2, 0, 0)))
				if a > 1.4 then x.fini = true end
			elseif x.B then
				local ro = min(a, x.T)
				local e = (x.B - x.p) / x.T
				local vy = (x.B.Y - x.p.Y + 42 * x.T ^ 2) / x.T
				local u = ease(ro / x.T)
				local k = 1 + (x.k - 1) * u
				local bon = tailler(x, k)
				placer(x, CF(x.p + V3(e.X * ro, vy * ro - 42 * ro * ro, e.Z * ro)) * CFrame.fromAxisAngle(x.ax, (math.sign(x.w) * 2 * PI + x.tas) * ro / x.T) * ANG(0, x.y * u, 0))
				if a >= x.T and bon then x.fini = true end
			else
				-- elle tombe et s'enfonce sous le sol, sans changer de taille : rétrécir une centaine de morceaux à la fois faisait la pire image
				if not x.rm then
					x.rm, x.pm, x.vm, x.am = RR * x.r, R * x.p, R:VectorToWorldSpace(x.v), R:VectorToWorldSpace(x.ax)
					x.rd = x.r:Inverse() * CF(0, 0.42 * (x.e or 1), 0) * x.r
				end
				lacher(x, CFrame.fromAxisAngle(x.am, x.w * a) * x.rm + (x.pm + x.vm * a + G * (a * a)))
				if x.p.Y + x.v.Y * a - 32 * a * a < -0.6 * max(x.z.X, x.z.Y, x.z.Z) - 0.5 then
					x.fini = true
					table.insert(enfouis, x)
				end
			end
		end
		S.bouges = nv
		if nv > 0 then
			for i = #VP, nv + 1, -1 do VP[i], VC[i] = nil, nil end
			workspace:BulkMoveTo(VP, VC, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end
	function S.compte() return #plaques, #murs end
	return S
end
-- ---------------------------------------------------------------- le souffle : la matière des deux chocs (l'éclat, la sortie du cadre)
-- Cinq couches à l'éclat, trois à la sortie, chacune un seul métier : l'écran devant, la masse derrière, le sol, la vitesse, le poids. Textures livrées avec Roblox.
-- Tout est émis en une fois, puis s'éteint seul en moins d'une seconde ; rien ne tourne en continu.
local function souffler(o) -- o : parent, cf, teinte, tel, dose (0,35 à 1,2), u (taille de la caisse), r et h (rayon et hauteur de l'objet qui sort)
	local function suite(t)
		local r = {}
		for i, x in t do r[i] = NumberSequenceKeypoint.new(x[1], x[2]) end
		return NumberSequence.new(r)
	end
	local function teintes(a, b, c) return ColorSequence.new({ ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(0.35, b), ColorSequenceKeypoint.new(1, c) }) end
	local FUMEE, ETOILE, CUBE = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds", "rbxasset://textures/particles/SquareParticle.png"
	local BL, OMBRE = hex("FFFBF0"), hex("A08C70")
	local VIF = o.teinte:Lerp(BL, 0.45)
	local tous = {}
	local function couche(nom, taille, n, t) -- une pièce invisible par couche : elle porte sa source
		local p = bloc(o.parent, { Name = nom, Transparency = 1, Size = taille, CFrame = o.cf })
		t.Enabled, t.Rate, t.Name = false, 0, nom
		local x = { p = p, e = mk("ParticleEmitter", p, t), n = max(1, math.ceil(n * o.dose * (if o.tel then 0.45 else 1))), ras = taille.Y == 0.3 }
		tous[nom] = x
	end
	local function sol(nom, taille, n, k, couleurs)
		couche(nom, taille, n, { Texture = FUMEE, Color = couleurs, LightEmission = if nom == "Ras" then 0 else 0.10, LightInfluence = if nom == "Ras" then 0 else 0.75, Lifetime = NumberRange.new(0.45, 0.80), Speed = NumberRange.new(12 * k, 19 * k), Drag = 4.5,
			SpreadAngle = Vector2.new(8, 8), Acceleration = V3(0, 2, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60), ZOffset = if nom == "Ras" then 0.6 else -0.5, -- vers l'œil : le sol ne coupe plus les bouffées en ligne droite
			EmissionDirection = Enum.NormalId.Top, Shape = Enum.ParticleEmitterShape.Cylinder, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, -- il roule au ras du sol, tout autour
			Size = suite({ { 0, 0.7 * k }, { 0.35, 2.0 * k }, { 1, 2.9 * k } }), Transparency = suite({ { 0, 0.15 }, { 0.4, 0.45 }, { 1, 1 } }) })
	end
	local function traits(nom, taille, n, k, ouverture, z)
		couche(nom, taille, n, { Texture = ETOILE, Orientation = Enum.ParticleOrientation.VelocityParallel, Color = teintes(BL, VIF, o.teinte), LightEmission = 1, LightInfluence = 0, Lifetime = NumberRange.new(0.30, 0.75),
			Speed = NumberRange.new(20 * k, 46 * k), Drag = 2.4, SpreadAngle = Vector2.new(ouverture, ouverture), Acceleration = V3(0, -48 * k, 0), ZOffset = z, EmissionDirection = Enum.NormalId.Top,
			Size = suite({ { 0, 0.62 * k }, { 0.5, 0.40 * k }, { 1, 0 } }), Squash = suite({ { 0, -1.8 }, { 1, -0.8 } }) })
	end
	local u = o.u
	-- une fumée claire disparaît dans un magasin clair et fait une boule blanche : ici tout ce qui est fumée est plus sombre que la salle, et seule l'étincelle est vive
	local BRAISE = o.teinte:Lerp(hex("FF8A2A"), 0.35)
	local BRUN = hex("5A4330")
	-- le feu, deux images : il sort de l'intérieur, couleur de la rareté, et cache l'échange entre la caisse et les éclats
	couche("Feu", UN * (1.5 * u), 16, { Texture = FUMEE, Color = teintes(o.teinte:Lerp(BL, 0.30), BRAISE, BRAISE:Lerp(BRUN, 0.6)), LightEmission = 0.30, LightInfluence = 0, Lifetime = NumberRange.new(0.11, 0.24), Speed = NumberRange.new(8 * u, 22 * u), Drag = 6, SpreadAngle = Vector2.new(180, 180),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-120, 120), ZOffset = -0.5, Size = suite({ { 0, 1.1 * u }, { 0.4, 1.9 * u }, { 1, 1.2 * u } }), Transparency = suite({ { 0, 0 }, { 0.5, 0.25 }, { 1, 1 } }) })
	-- la fumée, derrière le joueur : grise et légère, en bouffées séparées ; elle monte et se défait en une demi-seconde
	couche("Masse", V3(2.6, 1.4, 2.6) * u, 16, { Texture = FUMEE, Color = teintes(hex("BEC0C6"), hex("A9ACB4"), hex("9A9DA6")), LightEmission = 0, LightInfluence = 0, Lifetime = NumberRange.new(0.38, 0.72), Speed = NumberRange.new(5 * u, 13 * u), Drag = 5, SpreadAngle = Vector2.new(65, 65), EmissionDirection = Enum.NormalId.Top,
		Acceleration = V3(0, 20, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-70, 70), ZOffset = -1, Size = suite({ { 0, 0.7 * u }, { 0.25, 1.7 * u }, { 1, 2.6 * u } }), Transparency = suite({ { 0, 0.30 }, { 0.30, 0.45 }, { 0.65, 0.80 }, { 1, 1 } }) })
	-- gris un peu froid, sans la lumière du lieu : la lampe dorée et le contraste du choc le ramènent à un gris neutre (mesuré au LAB : le brun d'avant sortait orange)
	sol("Ras", V3(2.4 * u, 0.3, 2.4 * u), 18, u, teintes(hex("ACB0BA"), hex("9A9FAC"), hex("8C92A2")))
	-- les étincelles : des traits nets (un carré étiré, bords francs), jamais une lueur floue
	couche("Traits", UN * u, 18, { Texture = CUBE, Orientation = Enum.ParticleOrientation.VelocityParallel, Color = teintes(hex("FFF6D0"), hex("FFE28A"):Lerp(o.teinte, 0.25), BRAISE), LightEmission = 0.6, LightInfluence = 0, Lifetime = NumberRange.new(0.30, 0.75), Speed = NumberRange.new(24 * u, 68 * u), Drag = 2.4,
		SpreadAngle = Vector2.new(80, 80), Acceleration = V3(0, -48 * u, 0), EmissionDirection = Enum.NormalId.Top, Size = suite({ { 0, 0.30 * u }, { 0.6, 0.20 * u }, { 1, 0 } }), Squash = suite({ { 0, -2.6 }, { 1, -1.4 } }) })
	-- et des fines, plus courtes : deux largeurs, sinon on voit la machine
	couche("Fines", UN * u, 40, { Texture = CUBE, Orientation = Enum.ParticleOrientation.VelocityParallel, Color = teintes(hex("FFF6D0"), hex("FFE28A"):Lerp(o.teinte, 0.25), BRAISE), LightEmission = 0.6, LightInfluence = 0, Lifetime = NumberRange.new(0.16, 0.45), Speed = NumberRange.new(24 * u, 68 * u), Drag = 2.4,
		SpreadAngle = Vector2.new(80, 80), Acceleration = V3(0, -48 * u, 0), EmissionDirection = Enum.NormalId.Top, Size = suite({ { 0, 0.15 * u }, { 0.6, 0.10 * u }, { 1, 0 } }), Squash = suite({ { 0, -2.6 }, { 1, -1.4 } }) })
	local k = max(0.8, o.r / 3)
	sol("RasSortie", V3(o.r * 1.1, 0.3, o.r * 1.1), 16, k, teintes(hex("FFF0D2"), hex("DCCBAE"), OMBRE))
	traits("TraitsSortie", V3(o.r, 0.4, o.r), 30, k, 42, -2)
	couche("MasseSortie", V3(o.r * 1.6, o.h * 0.5, 1), 9, { Texture = FUMEE, Color = teintes(BL, o.teinte:Lerp(BL, 0.6), o.teinte:Lerp(OMBRE, 0.6)), LightEmission = 0.45, LightInfluence = 0.4, Lifetime = NumberRange.new(0.45, 0.80), Speed = NumberRange.new(5 * k, 13 * k), Drag = 5, SpreadAngle = Vector2.new(180, 180),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-50, 50), ZOffset = -4, Size = suite({ { 0, 1.6 * k }, { 0.3, 3.8 * k }, { 1, 5.0 * k } }), Transparency = suite({ { 0, 0.25 }, { 0.35, 0.50 }, { 1, 1 } }) })
	return function(noms, p) -- p : dans le repère de la caisse
		for _, nom in noms do
			local x = tous[nom]
			x.p.CFrame = o.cf * CF(p.X, if x.ras then 0.25 else p.Y, p.Z)
			x.e:Emit(x.n)
		end
	end
end

-- ---------------------------------------------------------------- l'arrivée par famille (option éteinte : view.familles)
-- Objet par objet. Un objet absent de cette table garde l'arrivée commune : aucun oubli ne casse rien.
local FAMILLE = {}
for nom, liste in {
	Animal = { "Z2_CanardRoyal", "Z2_CapybaraOrange", "Z2_AxolotlEnPeluche", "Z2_PerroquetPirate", "Z2_Kraken", "Z3_ChatQuiTourne", "Z3_RobotChien", "Z3_RenneDore", "Z4_ChihuahuaEnDiamants", "Z4_TigreDentsDeSabre",
		"Z4_Pterodactyle", "Z4_Mammouth", "Z4_Triceratops", "Z4_Brachiosaure", "Z4_TRex", "Z5_CroissantRequin", "Z6_CapybaraDore", "Z6_DragonDeDiamant", "Z6_PigeonEnOr", "Z6_Pegase", "Z6_Cerbere", "Z6_ChevalDeTroie",
		"Z7_CarpeKoi", "Z7_DragonJaponais", "Z7_RenardANeufQueues", "Z8_Hamster", "Z8_Lapin", "Z8_Fennec", "Z8_Chiot", "Z8_Husky", "Z8_PandaRoux", "Z8_Paon", "Z8_Cameleon", "Z8_BebeTigreBlanc", "Z8_BebePanda",
		"Z8_AxolotlDore", "Z8_BebeLicorne", "Z9_CorbeauDOdin", "Z9_SerpentDeMer", "Z9_LoupGeant", "Z10_ChatEgyptien", "Z10_Cobra", "Z10_Chameau", "Z11_ChevalEnArmure", "Z11_DragonDeGlace", "Z11_DragonDeFeu",
		"Z12_Meduse", "Z12_Hippocampe", "Z12_Tortue", "Z12_Requin" },
	Arme = { "Z2_SabreDeCorsaire", "Z5_EpeePlasma", "Z6_FoudreDeZeus", "Z7_Katana", "Z7_Shuriken", "Z9_Hache", "Z9_MarteauDeThor", "Z11_Epee", "Z12_TridentDePoseidon" },
	Bijou = { "Z2_Boussole", "Z2_CoeurMaudit", "Z3_FloconDeCristal", "Z4_BraceletDAmitie", "Z4_ChaineDrip", "Z4_GrillzEnDiamant", "Z4_MontreGlacee", "Z4_MontreDiamant", "Z5_EtoileTombee", "Z6_CouronneCosmique",
		"Z10_Ankh", "Z10_ScarabeeSacre", "Z10_OeilDHorus", "Z11_Couronne", "Z11_Graal" },
	Vehicule = { "Z2_BusEnGelatine", "Z2_BateauPirate", "Z3_Hoverboard", "Z3_TraineauDuPereNoel", "Z5_RoverSpatial", "Z5_SoucoupeVolante", "Z6_TaxiEnOr", "Z9_Drakkar", "Z12_SousMarin" },
	Rond = { "Z1_PastequeMewing", "Z3_BouleDeNoel", "Z4_OeufDeDinosaure", "Z5_OeufDeDinoFossile", "Z5_OeufDeDragon", "Z5_GoldenBall", "Z5_Meteorite", "Z5_PlaneteAnneaux", "Exclusive_DiscoBall", "Exclusive_GoldenPlanet" },
} do
	for _, id in liste do FAMILLE[id] = nom end
end
-- les armes couchées dans leur modèle : le côté de leur pointe sur l'axe X (les autres ont déjà la pointe en bas)
local POINTE = { Z2_SabreDeCorsaire = 1, Z5_EpeePlasma = 1, Z7_Katana = -1, Z9_Hache = -1 }
-- appui : où il touche le sol, en part de sa demi-largeur ; gabarit : sa hauteur en l'air quand il penche (parts) ; lacet, tour : son angle, puis ce qu'il tourne à la fin ;
-- enfonce : planté dans le sol, flotte : au-dessus du sol (parts de sa hauteur) ; large : sa largeur en l'air, en part de sa hauteur  ; elargi : place en plus sur les côtés ; ecart : de combien il s'éloigne du joueur en grossissant ; recule : la caméra accompagne sa croissance ; boule : il pivote sur son centre ;
-- part : la hauteur qu'il prend dans l'image une fois posé ; nom : quand son nom arrive, après la pose (son geste est fini, il ne le croise plus)
local MANIERES = {
	Animal = { appui = 0.55, gabarit = 1.30, lacet = -0.24, tour = -0.06, part = 0.67, nom = 0.26 },
	Arme = { appui = 0.10, gabarit = 1.02, lacet = -0.30, tour = 0, enfonce = 0.13, large = 0.80, part = 0.60, nom = 0.26 },
	Bijou = { boule = true, appui = 0, gabarit = 1.05, lacet = -0.45, tour = 0, flotte = 0.24, part = 0.53, nom = 0.26 },
	Vehicule = { appui = 0.80, gabarit = 1.33, elargi = 1.45, ecart = 1.25, recule = 0.20, lacet = 0.10, tour = 0.10, part = 0.60, nom = 0.30 },
	Rond = { boule = true, appui = 0, gabarit = 1.05, lacet = -0.30, tour = 0, part = 0.54, nom = 0.46 },
}
-- une courbe qui passe par des points { x, valeur } sans à-coup ni dépassement
local function courbe(K, x)
	local n = #K
	if x <= K[1][1] then return K[1][2] elseif x >= K[n][1] then return K[n][2] end
	local i = 1
	while x > K[i + 1][1] do i += 1 end
	local function pente(j)
		if j <= 1 or j >= n then return 0 end
		local a, b = (K[j][2] - K[j - 1][2]) / (K[j][1] - K[j - 1][1]), (K[j + 1][2] - K[j][2]) / (K[j + 1][1] - K[j][1])
		return if a * b <= 0 then 0 else 2 * a * b / (a + b)
	end
	local d = K[i + 1][1] - K[i][1]
	local u = (x - K[i][1]) / d
	local u2, u3 = u * u, u * u * u
	return (2 * u3 - 3 * u2 + 1) * K[i][2] + (u3 - 2 * u2 + u) * d * pente(i) + (3 * u2 - 2 * u3) * K[i + 1][2] + (u3 - u2) * d * pente(i + 1)
end
local CABRE = { { 0, -0.10 }, { 0.34, -0.74 }, { 0.62, -0.78 }, { 1, -0.42 } }
local LEVE = { { 0, -0.15 }, { 0.34, -0.50 }, { 0.62, -0.46 }, { 1, -0.16 } }
local VRILLE = { { 0, 4.0 }, { 0.42, 0.95 }, { 0.62, 0.78 }, { 1, 0 } }
local TOUPIE = { { 0, -5.6 }, { 0.50, -1.5 }, { 0.62, -1.1 }, { 1, 0 } }
local function ressort(p, f, d) return exp(-d * p) * sin(2 * PI * f * p) end
-- l'attitude : u, le bond (0 à 1, arrêt sur image compris) ; p, secondes depuis qu'il touche le sol.
-- Rend : bascule (moins : l'avant se lève), lacet, roulis (dans le plan de l'image), saut (part de sa hauteur), tasse (plus : écrasé, moins : étiré)
local function attitude(nom, u, p)
	if nom == "Animal" then -- il se cabre, tient, retombe sur ses pattes de devant
		if p <= 0 then return courbe(CABRE, u), 0, 0, 0, 0 end
		local a = sat(p / 0.13)
		return -0.42 * (1 - a * a) + (if p > 0.13 then 0.10 * ressort(p - 0.13, 2.6, 8) else 0), 0, 0, 0, if p > 0.13 then 0.16 * ressort(p - 0.13, 3.0, 8) else 0
	elseif nom == "Arme" then -- elle tourne, pointe en biais, se plante et vibre
		if p <= 0 then return 0, 0, courbe(VRILLE, u), 0, 0 end
		return 0, 0, 0.19 * ressort(p, 6.5, 5.5), 0, 0
	elseif nom == "Bijou" then -- il tourne sur lui-même, ralentit, reste en l'air et balance à peine
		local w = lisse(0, 0.5, p)
		return 0, courbe(TOUPIE, u) + 0.30 * sin(max(0, p) * 1.5), 0.05 * sin(max(0, p) * 2.1), 0.045 * w * sin(max(0, p) * 2.6), 0
	elseif nom == "Vehicule" then -- il arrive roues avant levées ; tout son poids tombe sur ses roues
		if p <= 0 then return courbe(LEVE, u), 0, 0, 0, 0 end
		local a = sat(p / 0.05)
		return -0.16 * (1 - a) + 0.07 * (if p > 0.05 then ressort(p - 0.05, 2.8, 7) else 0), 0, 0, 0, 0.44 * ressort(p, 3.1, 6.5)
	elseif nom == "Rond" then -- il tourne, s'aplatit, rebondit deux fois
		if p <= 0 then return 0, 0, courbe(TOUPIE, u) * 0.6, 0, -0.10 * lisse(0.70, 0.95, u) * (1 - lisse(0.97, 1, u)) end
		local saut, tasse = 0, 0
		for _, x in { { 0, 0.13, 0.38, 0.34, 0.24 }, { 0.47, 0.11, 0.18, 0.20, 0.07 }, { 0.78, 0.10, 0.07, 0, 0 } } do -- contact, sa durée, l'écrasement, le vol, sa hauteur
			local a = p - x[1]
			if a >= 0 and a < x[2] then tasse = x[3] * sin(PI * a / x[2]) ^ 1.3
			elseif a >= x[2] and a < x[2] + x[4] then
				local v = (a - x[2]) / x[4]
				saut = x[5] * 4 * v * (1 - v)
				tasse = -0.10 * sin(PI * v) ^ 2 * x[5] / 0.24
			end
		end
		return 0, 0, 0.10 * ressort(p, 1.4, 4), saut, tasse
	end
	return 0, 0, 0, 0, 0
end
-- où poser le pied du modèle pour que son point d'appui touche le sol sans glisser. `R` : l'attitude (repère de l'objet), `d` : ses mesures, `F` : sa manière
local function appuyer(R, d, F, pivot)
	if F.boule then
		local c = V3(0, d.Y / 2, 0)
		return c - R * c
	end
	local best, bas = nil, INF
	for i = -1, 1, 2 do
		for j = -1, 1, 2 do
			local c = V3(i * F.appui * d.X / 2, pivot * d.Y, j * F.appui * d.Z / 2)
			local y = (R * c).Y - c.Y
			if y < bas - 1e-6 then best, bas = c, y end
		end
	end
	return best - R * best
end
-- l'écrasement, bref : par les os quand le modèle en a (le bas ne bouge pas, le corps et la tête descendent), sans os il garde sa forme et rebondit seulement.
-- `s` plus : écrasé, moins : étiré ; `e` : l'échelle du modèle. Remis exactement en place à la fin.
local function tasser(x, s, e)
	if abs(s) < 0.002 then
		if not x.tasse then return end
		s = 0
	end
	x.tasse = s ~= 0
	for _, o in x.souples do
		o.b.Transform = if s == 0 then CFrame.identity else CF(o.d * (-s * e))
	end
end
-- les os d'un modèle encore à l'origine, avec ce que chacun doit descendre dans son propre repère
local function souples(os, pied)
	local liste, y = {}, {}
	for _, b in os do y[b] = max(0, b.WorldCFrame.Y - pied) end
	for _, b in os do
		local d = y[b] - (y[b.Parent] or 0) -- son parent est déjà descendu de sa part
		if abs(d) > 0.01 then table.insert(liste, { b = b, d = b.WorldCFrame.Rotation:Inverse() * V3(0, d, 0) }) end
	end
	return liste
end

-- ---------------------------------------------------------------- la scène
local function construire(view, q, reduced, own)
	local T, D, win = q.T, q.D, q.win
	local ECRASE = q.ecrase
	local cam = assert(view.camera, "camera")
	local gui = assert(view.gui, "gui")
	local TEL = view.tel == true
	local colors = assert(view.colors, "colors")
	local rar = win.Rarity
	local function teinte(r)
		local c = view.rareColors and view.rareColors[r]
		return if typeof(c) == "Color3" then c else hex(TEINTE[r] or "FFFFFF")
	end
	local OR = teinte(rar)
	local SANS = view.sans or {} -- V55 : { montee = true, morceaux = true, suivante = true } éteint un des trois ajouts
	local vCF, vF, vType, vFocus = cam.CFrame, cam.FieldOfView, cam.CameraType, cam.Focus
	own(function() cam.CFrame, cam.FieldOfView, cam.CameraType, cam.Focus = vCF, vF, vType, vFocus end)
	if q.warm and q.warm.close then q.warm.close() end
	local root = mk("Folder", assert(view.parent, "parent"), { Name = "V29Scene" }) -- nom lu par CinemaV29Scene (mutation d'effet)
	own(function() root:Destroy() end)

	-- L : origine sous la caisse, +Z vers l'allée (Base.LookVector). R : pareil, +Z vers la rue.
	local O = q.base.Position
	local L = CF(O) * q.base.Rotation * ANG(0, PI, 0)
	local rue, zf = L, nil
	if typeof(view.facade) == "CFrame" then
		local d = view.facade.ZVector
		rue = CFrame.lookAt(O, O - V3(d.X, 0, d.Z))
		zf = rue:PointToObjectSpace(view.facade.Position).Z
	end
	local azRue = (function()
		local d = L:VectorToObjectSpace(rue.ZVector)
		return math.atan2(d.X, d.Z)
	end)()

	-- ce que l'on cache, rendu à la fin
	local caches = {}
	local function cacher(p)
		if caches[p] then return end
		if view.cacher then
			caches[p] = true
			view.cacher(p)
			return
		end
		local avant, guis = p.LocalTransparencyModifier, {}
		for _, g in p:GetDescendants() do
			if g:IsA("SurfaceGui") and g.Enabled then g.Enabled = false table.insert(guis, g)
			elseif g:IsA("Decal") then g.LocalTransparencyModifier = 1 table.insert(guis, g) end
		end
		p.LocalTransparencyModifier = 1
		caches[p] = function()
			p.LocalTransparencyModifier = avant
			for _, g in guis do if g:IsA("SurfaceGui") then g.Enabled = true else g.LocalTransparencyModifier = 0 end end
		end
	end
	own(function()
		for _, f in caches do if type(f) == "function" then pcall(f) end end
	end)

	-- ------------------------------ la caisse : ses pièces, plus un manteau blanc mat (elle blanchit, jamais dorée)
	local caisse = assert(q.box:Clone(), "Non-clonable model")
	neutre(caisse)
	caisse:PivotTo(CFrame.identity)
	caisse.Name, caisse.Parent = "Caisse", root
	local lid = assert(caisse:FindFirstChild("Lid"), "Lid")
	local bb, tb = caisse:GetBoundingBox()
	local bas = bb.Position - V3(0, tb.Y / 2, 0)
	local pieces, lmi, lma = {}, V3(INF, INF, INF), V3(-INF, -INF, -INF)
	for _, p in caisse:GetDescendants() do
		if p:IsA("BasePart") then
			local duLid = p == lid or p:IsDescendantOf(lid)
			local rel = p.CFrame - bas
			if duLid then
				lmi, lma = lmi:Min(rel.Position - p.Size / 2), lma:Max(rel.Position + p.Size / 2)
			end
			table.insert(pieces, { o = p, rel = rel, s = p.Size, t = p.Transparency, lid = duLid, bois = if string.sub(p.Name, 1, 6) == "Inside" then p.Color else nil })
		end
	end
	for _, x in pieces do
		if string.sub(x.o.Name, 1, 6) ~= "Inside" and x.t < 0.9 then
			local b = x.o:Clone()
			nu(b)
			for _, c in b:GetChildren() do if not c:IsA("DataModelMesh") then c:Destroy() end end
			b.Color, b.Name, b.CastShadow, b.Transparency, b.Parent = BLANC, "Manteau", true, 1, root
			x.col = if x.lid then OR:Lerp(BLANC, 0.25) else view.plancheTeinte or OR:Lerp(BLANC, 0.5) -- la teinte d'où il part
			x.b = b
		end
	end
	if lmi.X == INF then lmi, lma = V3(0, tb.Y, 0), V3(0, tb.Y, tb.Z / 2) end
	local gond = V3((lmi.X + lma.X) / 2, lmi.Y, lma.Z)
	local function etire(cf, k)
		local function a(v) return sqrt((v.X * k.X) ^ 2 + (v.Y * k.Y) ^ 2 + (v.Z * k.Z) ^ 2) end
		return V3(a(cf.RightVector), a(cf.UpVector), a(cf.LookVector))
	end
	local caisseVue, dansLaCaisse = nil, false
	local BLANC_FROID = hex("DEE3EC") -- un blanc à peine froid et moins vif : il annule le reste d'or et laisse lire l'ombrage
	local function poserCaisse(cf, k, angle, blanc, leve, chaud)
		if cf == nil then
			if caisseVue ~= false then
				caisseVue = false
				for _, p in pieces do
					p.o.Transparency = 1
					if p.b then p.b.Transparency = 1 end
				end
			end
			return
		end
		caisseVue = true
		for _, p in pieces do
			local r = p.rel
			if p.lid then r = CF(gond + V3(0, leve or 0, 0)) * ANG(angle, 0, 0) * CF(-gond) * r end
			local c, s = cf * (CF(r.Position * k) * r.Rotation), p.s * etire(r, k)
			-- le blanc est dessous, sa matière s'efface par-dessus : un manteau posé dessus laissait les rebords et les pointes dorés (leurs faces tournées vers le centre passaient devant lui)
			local sous = p.b ~= nil and blanc > 0 and not dansLaCaisse
			p.o.CFrame, p.o.Size = c, if sous then s * 1.003 else s
			p.o.Transparency = if dansLaCaisse and not p.lid then 1 elseif sous then mel(p.t, 1, blanc) else p.t
			if p.b then
				p.b.Transparency = if sous then p.t else 1
				if sous then p.b.CFrame, p.b.Size, p.b.Color = c, s, p.col:Lerp(BLANC_FROID:Lerp(BLANC, sat((blanc - 0.8) / 0.2)), sat(blanc / 0.8)) end
			elseif p.bois then
				p.o.Color = p.bois:Lerp(BLANC, 0.85 * sat((chaud or 0) * 2.5)) -- le bord du dedans, vu par la fente : éclairé, jamais brun
			end
		end
	end
	local KP = q.pickScale
	local LACET = 0.47 + math.rad(173) -- l'orientation finale du crochetage : aucun saut au raccord
	local avantC = (ANG(0, LACET, 0) * V3(0, 0, -1)) -- le devant de la caisse, dans L
	local PHI = math.atan2(avantC.X, avantC.Z)
	local HC, PC = tb.Y * KP, tb.Z * KP
	local U = max(1, HC / 3.0) -- grande caisse : tout le cadrage recule d'autant
	local PJ = avantC * (PC / 2 + 1.25) -- les pieds du joueur, une fois pour toutes

	-- ------------------------------ l'intérieur de la caisse, le temps du premier plan. Les modèles BOX_ ont un faux fond à mi-hauteur :
	-- quatre parois et un fond de la couleur de leur pièce Inside, un liseré de leur pièce Tint, jusqu'au sol.
	local BORD = lmi.Y * KP -- le haut des parois
	-- la pression : un bloc de lumière dans la caisse, vu seulement par la fente du couvercle, quatre lames qui en sortent, et des rais
	-- plantés tout autour, dans l'espace (ceux de derrière passent derrière la caisse et le joueur). Ni disque ni halo.
	local FEU = OR:Lerp(Color3.new(1, 1, 1), 0.42)
	if FEU.R > FEU.G and FEU.G > FEU.B then FEU = Color3.new(FEU.R, FEU.G * 0.88, FEU.B) end -- un jaune Neon ressort citron : on le tire vers l'or
	-- une plaque Neon ressort bien plus claire et plus citron que sa couleur (mesuré au LAB : 100 donne 132, 140 donne 224) : on part de l'inverse
	local function neon(c)
		local function f(v) v *= 255 return (if v < 34 then 42 + 0.82 * v elseif v < 132 then 70 + 0.306 * (v - 34) elseif v < 224 then 100 + 0.435 * (v - 132) else 140 + 0.8 * (v - 224)) / 255 end
		return Color3.new(f(c.R), f(c.G), f(c.B))
	end
	local coeur, lames, rais, feuVu = nil, {}, {}, false
	do
		local lx, lz, cx, cz = lma.X - lmi.X, lma.Z - lmi.Z, (lma.X + lmi.X) / 2, (lma.Z + lmi.Z) / 2
		coeur = bloc(root, { Name = "Coeur", Material = Enum.Material.Neon, Color = FEU:Lerp(Color3.new(1, 1, 1), 0.5), Transparency = 1, Size = UN })
		local a = Random.new(11)
		for i, d in { { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } } do
			local n, long, prof = V3(d[1], 0, d[2]), if d[1] == 0 then lx else lz, if d[1] == 0 then lz else lx
			lames[i] = { p = bloc(root, { Name = "Lame", Material = Enum.Material.Neon, Color = neon(FEU), Transparency = 1, Size = UN }), n = n, c = V3(cx, 0, cz) + n * (prof / 2), long = long }
			local m = if TEL then 2 else 3
			for j = 1, m do
				local s = (j - (m + 1) / 2) / m + a:NextNumber(-0.05, 0.05)
				local hote = bloc(root, { Name = "Rai", Transparency = 1, Size = UN * 0.1, CFrame = L })
				local r = { a0 = mk("Attachment", hote), a1 = mk("Attachment", hote), c = V3(cx, 0, cz) + n * (prof * 0.46) + V3(d[2], 0, d[1]) * (s * long),
					d = (n + V3(d[2], 0, d[1]) * (s * 1.1) + V3(0, a:NextNumber(0.28, 0.75), 0)).Unit, l = a:NextNumber(0.75, 1.25), w = long / m, ph = a:NextNumber(0, 6) }
				r.b = mk("Beam", hote, { Attachment0 = r.a0, Attachment1 = r.a1, FaceCamera = true, Segments = 1, LightInfluence = 0, LightEmission = 0.35, Enabled = false, Color = ColorSequence.new(FEU),
					Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.38), NumberSequenceKeypoint.new(0.45, 0.74), NumberSequenceKeypoint.new(1, 1) }) })
				r.b.Enabled = false -- pas de rayon lisse
			end
		end
	end
	local function pression(cf, k, fente, f, t) -- fente : en studs de la caisse ; f : 0 à 1
		local on = f > 0.01
		if not on and not feuVu then return end
		if on ~= feuVu then
			feuVu = on
			coeur.Transparency = if on then 0 else 1
			for _, x in lames do x.p.Transparency = 1 end -- pas de plaque de lumière autour du joint
			for _, x in rais do x.b.Enabled = false end
		end
		if not on then return end
		local lx, lz = (lma.X - lmi.X) * 0.86 * k.X, (lma.Z - lmi.Z) * 0.86 * k.Z
		local y = lmi.Y * k.Y + fente / 2
		coeur.Size, coeur.CFrame = V3(lx, fente + 0.10, lz), cf * CF((lma.X + lmi.X) / 2 * k.X, y, (lma.Z + lmi.Z) / 2 * k.Z)
		for _, x in lames do
			local s = 0.10 + 0.42 * f
			x.p.Size = V3(x.long * 0.88 * k.X, max(0.03, fente * 0.62), s)
			x.p.CFrame = cf * CFrame.lookAt(V3(x.c.X * k.X, y, x.c.Z * k.Z) + x.n * (s / 2 - 0.02), V3(x.c.X * k.X, y, x.c.Z * k.Z) + x.n * 9)
		end
		for _, x in rais do
			local p = cf * V3(x.c.X * k.X, y, x.c.Z * k.Z)
			local long = x.l * U * (0.5 + 3.6 * f) * (1 + 0.10 * sin(t * 9 + x.ph))
			x.a0.Position, x.a1.Position = L:PointToObjectSpace(p), L:PointToObjectSpace(p + cf:VectorToWorldSpace(x.d) * long)
			x.b.Width0, x.b.Width1 = x.w * KP * 0.28, x.w * KP * (0.45 + 0.75 * f)
		end
	end
	local LI, PI_ = (lma.X - lmi.X) * KP * 0.84, (lma.Z - lmi.Z) * KP * 0.84
	local puits = {}
	if D.dedans > 0 then
		local cIn, cTi = hex("6B4A22"), OR
		for _, x in pieces do
			if x.o.Name == "Inside" then cIn = x.o.Color elseif x.o.Name == "Tint" then cTi = x.o.Color end
		end
		local B = L * ANG(0, LACET, 0)
		local function paroi(c, s, col, mat)
			table.insert(puits, bloc(root, { Name = "Interieur", CFrame = B * CF(c), Size = s, Color = col, Material = mat, Transparency = 1 }))
		end
		local h, e = BORD * 0.86, 0.14
		for _, x in { { 0, -1, LI, e }, { 0, 1, LI, e }, { -1, 0, e, PI_ }, { 1, 0, e, PI_ } } do
			local px, pz = x[1] * (LI + e) / 2, x[2] * (PI_ + e) / 2
			paroi(V3(px, h / 2, pz), V3(x[3], h, x[4]), cIn, Enum.Material.WoodPlanks)
			paroi(V3(px * 0.985, (h + BORD) / 2, pz * 0.985), V3(x[3], BORD - h, x[4]), cTi, Enum.Material.SmoothPlastic)
		end
		paroi(V3(0, 0.05, 0), V3(LI, 0.1, PI_), cIn:Lerp(NOIR, 0.55), Enum.Material.WoodPlanks)
	end
	local function entrer(on)
		if on == dansLaCaisse then return end
		dansLaCaisse = on
		for _, p in puits do p.Transparency = if on then 0 else 1 end
	end

	-- ------------------------------ le joueur
	local moi = nil
	if view.avatar then
		moi = joueur(view.avatar, root)
		if moi then
			local peau = {}
			for _, p in view.avatar:GetDescendants() do
				if p:IsA("BasePart") then table.insert(peau, { p, p.LocalTransparencyModifier }) end
			end
			moi.peau = peau
			own(function() for _, x in peau do x[1].LocalTransparencyModifier = x[2] end end)
		end
	end
	local TAILLE = if moi then moi.taille else 5.2
	local pose = { penche = 0, leve = 0, bras = { 0, 0.05, 0 } }
	local solJ = L * CF(PJ) * ANG(0, math.atan2(PJ.X, PJ.Z), 0)
	local function agir(penche, leve, b1, b2, b3, tour)
		if not moi then return end
		pose.penche, pose.leve, pose.bras[1], pose.bras[2], pose.bras[3] = penche, leve, b1, b2, b3
		moi.poser(if tour then solJ * ANG(0, tour, 0) else solJ, pose) -- il pivote sur place, ses pieds ne marchent jamais
		for _, x in moi.peau do if x[1].LocalTransparencyModifier ~= 1 then x[1].LocalTransparencyModifier = 1 end end
	end

	-- ------------------------------ les objets : ombres du défilé, objet gagné
	-- l'arrivée propre à sa famille (réglage view.familles, éteint par défaut ; jamais en mode réduit)
	local function maniere(id)
		local nom = if view.familles and not reduced then FAMILLE[id] else nil
		return nom, if nom then MANIERES[nom] else nil
	end
	local function acteur(src, noir, id)
		local c = assert(src:Clone(), "Non-clonable model")
		neutre(c)
		local x = { m = c, base = c:GetScale(), e = 1, parts = {}, os = {}, vu = nil }
		if noir then
			for _, p in c:GetDescendants() do
				if p:IsA("BasePart") then nu(p) p.Color, p.CastShadow = NOIR, false end
			end
		end
		c:PivotTo(CFrame.identity)
		local b, s = c:GetBoundingBox()
		x.sz, x.h, x.l, x.pied = s, s.Y, max(s.X, s.Z), b.Position - V3(0, s.Y / 2, 0)
		for _, p in c:GetDescendants() do
			if p:IsA("BasePart") then
				table.insert(x.parts, { p, p.Transparency })
				p.Transparency = 1
			elseif p:IsA("Bone") then table.insert(x.os, p) end
		end
		x.nom, x.F = maniere(id)
		if x.nom == "Arme" and POINTE[id] then -- couchée dans son modèle : debout, la pointe en bas
			local plat = s.Z > s.Y -- couchée à plat : un quart de tour de plus, la lame nous montre sa face
			x.R = (if plat then ANG(0, PI / 2, 0) else CFrame.identity) * ANG(0, 0, -POINTE[id] * PI / 2)
			local m = x.R * (b.Position)
			x.sz, x.h, x.l = if plat then V3(s.Z, s.X, s.Y) else V3(s.Y, s.X, s.Z), s.X, max(s.Y, s.Z)
			x.pied = m - V3(0, s.X / 2, 0)
		elseif x.F and #x.os > 0 then x.souples = souples(x.os, x.pied.Y) end
		c:PivotTo(CF(O - V3(0, 100, 0)))
		c.Parent = root
		return x
	end
	local function montrer(x, v)
		if x.vu == v then return end
		x.vu = v
		for _, p in x.parts do p[1].Transparency = if v == "chaud" then (if p[2] > 0.9 then 1 else 0.98) elseif v then p[2] else 1 end
	end
	local function echelle(x, e)
		if abs(e - x.e) > x.e * 0.0008 then
			x.e = e
			for _, b in x.os do b.Transform = CFrame.identity end -- ScaleTo ne met pas la pose des os à l'échelle
			x.m:ScaleTo(x.base * e)
		end
	end
	local function poserObjet(x, cf, e)
		echelle(x, e)
		x.cf = cf * ANG(0, PI, 0) * CF(-x.pied * x.e)
		if x.R then x.cf *= x.R end
		x.m:PivotTo(x.cf)
	end
	-- contour des ombres sans Highlight : des copies claires derrière l'ombre, vues depuis l'œil, décalées de 1,6 pixel
	local function contour(x, couleur)
		x.bords = {}
		for i, d in (if TEL then { { 1, 1 }, { -1, -1 } } else { { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } }) do
			local c = x.m:Clone()
			local b = { m = c, e = 1, base = x.base, parts = {}, os = {}, d = d, vu = nil }
			local n = 0
			for _, p in c:GetDescendants() do
				if p:IsA("BasePart") then
					n += 1
					if x.parts[n][2] > 0.9 then continue end
					p.Color, p.Material = couleur, Enum.Material.Neon
					table.insert(b.parts, { p, 0 })
				end
			end
			c.Name, c.Parent = "Contour", root
			x.bords[i] = b
		end
		return x
	end
	local function border(x, on, cf, fov, gras)
		for _, b in x.bords do
			montrer(b, on)
			if on then
				local P = x.m:GetPivot()
				local o = cf.Position
				local d = (P.Position - o).Magnitude
				local k = 1 + x.l * x.e * 1.1 / d
				local px = 1.6 * 2 * math.tan(math.rad(fov / 2)) * d * k / (view.taille or cam.ViewportSize).Y * 0.7 * (gras or 1)
				echelle(b, x.e * k)
				b.m:PivotTo(CF(o + (P.Position - o) * k + cf.RightVector * (b.d[1] * px) + cf.UpVector * (b.d[2] * px)) * P.Rotation)
			end
		end
	end
	local ombres = {}
	for i_, s in q.slots do
		if not ombres[s.f.Id] then
			local c = teinte(s.f.Rarity)
			ombres[s.f.Id] = contour(acteur(s.f.Model, true, s.f.Id), c:Lerp(Color3.new(1, 1, 1), 0.55))
			for _, p in ombres[s.f.Id].parts do p[1].Name = "S" .. i_ .. "_" .. p[1].Name end
		end
		if not s.obj then s.obj = ombres[s.f.Id] end
	end
	local objet = acteur(win.Model, false, win.Id)
	local FAM, NOMF = objet.F, objet.nom
	if ECRASE then FAM, NOMF = nil, nil end -- l'écrasement est la même arrivée pour toutes les familles
	local clair = if ECRASE and not reduced then acteur(win.Model, true, win.Id) else nil -- blanc chaud 0,17 s après le choc
	if clair then for _, p in clair.parts do p[1].Color, p[1].Material = hex("FFF0BD"), Enum.Material.Neon end end
	objet.m.Name = win.Model.Name
	for _, p in objet.parts do p[1].CastShadow = true end
	local NAT = objet.sz
	local RAYON = sqrt(NAT.X ^ 2 + NAT.Z ^ 2) / 2 * 0.86
	-- la caméra est de l'autre côté de la caisse : le joueur est derrière elle, puis à sa droite, tourné vers elle et vers nous
	local AZ0, AZ1, AZ2 = PHI - 2.20, PHI - 1.88, PHI - 1.80 -- dehors au début, la dernière ombre, le gros moment et la pesée
	local YAW = AZ2 + 0.6 -- trois quarts face, vers la caméra
	local TETE = 0.0 -- place gardée au-dessus de ses cheveux, en part de l'écran
	local RECULE = 3.0 -- les ombres et l'objet naissent un peu en retrait du joueur
	local dernier, premier = q.slots[#q.slots], etat(q, T.rev, reduced).k
	-- où est l'objet : son bord reste devant le joueur, il grandit vers le fond ; personne ne bouge les pieds
	local ECART = if FAM then FAM.ecart or 0 else 0 -- un véhicule est plus long que haut : en grossissant il s'éloigne un peu plus du joueur
	local function centre(k)
		if ECRASE then return -avantC * max(0, RAYON * k - (PJ.Magnitude - 1.1)) end -- il tombe sur sa caisse, puis grandit loin du joueur
		return -avantC * max(RECULE, RAYON * k - 0.2 + ECART * k)
	end

	-- la caméra du dehors, en repère L : œil, visée, champ, roulis. UC : son recul. Une petite caisse (toutes sauf les plus hautes) rapprochait l'œil au point de
	-- couper la tête du joueur : elle recule juste assez pour qu'il reste entier. Une caisse haute ne change pas.
	local UC = U
	local function oeilDehors(t)
		-- une seule orbite, très lente et continue, du couvercle à la dernière ombre, où elle se pose en douceur
		local u = sat((t - T.dehors) / (T.ombre + 0.35 - T.dehors))
		local v = (3 * u - u ^ 3) / 2
		local az, R_ = mel(AZ0, AZ1, v), mel(8.9, 11.6, lisse(T.eclat - 0.10, T.eclat + 0.55, t)) * UC
		local serre = lisse(T.eclat - 0.35, T.eclat, t) * (1 - lisse(T.eclat, T.eclat + 0.30, t)) - 0.7 * lisse(T.cote, T.noir, t)
		R_ -= 0.6 * UC * serre
		local e = V3(sin(az) * R_, mel(4.3, 4.5, v) * UC, cos(az) * R_)
		local c = lisse(T.eclat - 0.1, T.eclat + 0.5, t) -- la caisse au centre, puis les ombres au centre
		local d = V3(cos(az), 0, -sin(az)) * (0.7 * UC) -- caisse un peu à gauche, joueur au tiers droit
		return e + d, V3(0, mel(1.55, 2.12, c) * UC, 0) + d, 40, 0.02 * (1 - v)
	end
	for _ = 1, 40 do
		local libre = 1
		for i = 0, 8 do
			local oeil, vise, fov = oeilDehors(mel(T.dehors, T.ombre + 0.4, i / 8))
			local q_ = CFrame.lookAt(oeil, vise):PointToObjectSpace(PJ + V3(0, TAILLE + 0.60, 0))
			libre = min(libre, 0.5 - q_.Y / max(0.5, -q_.Z) / (2 * math.tan(math.rad(fov / 2))))
		end
		if libre >= TETE + 0.02 or UC >= 1.8 then break end
		UC += 0.02
	end

	-- ------------------------------ l'éclat (mesh flip validé) : 18 poses de 1/60 s, plus une échelle continue
	-- dehors : l'image de la vraie caisse (view.planche), dépliée en cinq vues ; chaque morceau montre le bout d'où il vient. Dedans : le bois de sa pièce Inside.
	local poses, planche = {}, view.planche
	local cDedans = nil
	for _, x in pieces do
		if x.o.Name == "Inside" then cDedans = x.o.Color end
	end
	if view.eclat then
		local tc = ECLAT_TEINTES[rar]
		if not tc then
			local h, s, v = OR:ToHSV()
			tc = { Color3.fromHSV(h, min(1, s * 1.05), v * 0.80), Color3.fromHSV(h, s * 0.45, min(1, v * 1.02)), Color3.fromHSV(h, min(1, s * 1.1), v * 0.17) }
		end
		for i, m in ECLAT do
			poses[i] = {}
			for j, c in { "I", "D", "C" } do
				local d = m[c]
				local src = d and view.eclat(d[1])
				if src then
					local p = src:Clone()
					for k, v in INERTE do p[k] = v end
					p.Name, p.Material, p.CastShadow, p.Transparency, p.Color, p.Parent = d[1], Enum.Material.SmoothPlastic, false, 1, tc[j], root
					if planche and j == 1 and cDedans then p.Material, p.Color = Enum.Material.WoodPlanks, cDedans end
					if planche and j == 2 and i > 1 then p.TextureID, p.Color = planche, Color3.new(1, 1, 1) end
					local col = if planche and j == 1 and cDedans then cDedans elseif planche and j == 2 then view.plancheTeinte or tc[2] else tc[j]
					poses[i][j] = { image = planche ~= nil and j == 2 and i > 1, p = p, s = V3(d[2][1], d[2][2], d[2][3]), c = V3(d[3][1], d[3][2], d[3][3]), col = col, sens = src:GetAttribute("Sens") or CFrame.identity }
				end
			end
		end
	end
	local poseVue = nil
	local KE = (HC / 2.46 + tb.X * KP / 3.82) / 2
	local function eclater(a)
		local i = if a >= 0 and a < #ECLAT / 60 then floor(a * 60) + 1 else nil
		if i ~= poseVue then
			for _, x in (if poseVue then poses[poseVue] or {} else {}) do x.p.Transparency = 1 end
			for _, x in (if i then poses[i] or {} else {}) do x.p.Transparency = 0 end
			poseVue = i
		end
		if not i or not poses[i] then return end
		local k = KE * (1.04 - 0.34 * ease(a / 0.20)) -- la planche s'ouvre jusqu'à l'œil : on la resserre, ses morceaux rapetissent en s'éloignant
		local loin = 1.4 * U * ease(a / 0.15)
		local cf = L * CF(-sin(AZ0) * loin, 0, -cos(AZ0) * loin) * ANG(0, LACET, 0)
		for j, x in poses[i] do
			x.p.Size, x.p.CFrame = x.s * k, cf * CF(x.c * k) * x.sens -- sens : un maillage publié peut revenir tourné de 180°
			if j < 3 and not x.image then x.p.Color = BLANC:Lerp(x.col, sat(0.65 + a / 0.048)) end
		end
	end

	-- les échardes : de vraies petites pièces de bois qui tournent, chacune sa taille ; toutes parties avant l'objet
	local echardes, EP, EC, echFini = {}, {}, {}, reduced == true
	if not reduced then
		local a = Random.new(41)
		local clair, sombre = view.plancheTeinte or OR:Lerp(BLANC, 0.3), cDedans or hex("5A3A22")
		-- elles partent partout, sauf entre l'œil et le visage du joueur
		local oeil0 = V3(sin(AZ0) * 8.9 + cos(AZ0) * 0.7, 4.3, cos(AZ0) * 8.9 - sin(AZ0) * 0.7) * UC
		local versTete = PJ + V3(0, TAILLE * 0.88, 0) - oeil0
		local function gene(v, vie)
			for b = 0.04, vie, 0.04 do
				local d = (1 - math.exp(-2.6 * b)) / 2.6
				local p = V3(v.X * d, HC * 0.45 + v.Y * d - 26 * b * b, v.Z * d) - oeil0
				local m = p:Dot(versTete) / versTete:Dot(versTete)
				if m > 0 and m < 1.05 and (p - versTete * m).Magnitude < 1.5 * m + 0.35 then return true end
			end
			return false
		end
		for i = 1, math.ceil((if TEL then 14 else 30) * (if D.bande then 1 else 0.6)) do
			local long = (if i % 5 == 0 then a:NextNumber(0.80, 1.15) else a:NextNumber(0.28, 0.68)) * U
			local vie = a:NextNumber(0.40, 0.62)
			local v
			for essai = 1, 12 do
				local az, vh = (i + essai - 1) * 2.4 + a:NextNumber(-0.4, 0.4), a:NextNumber(9, 24) * U
				v = V3(sin(az) * vh, a:NextNumber(5, 19) * U, cos(az) * vh)
				if not gene(v, vie) then break end
			end
			local taille = V3(long * a:NextNumber(0.18, 0.32), long * a:NextNumber(0.09, 0.15), long)
			echardes[i] = { t = taille, v = v, vie = vie, r = V3(a:NextNumber(-3, 3), a:NextNumber(-3, 3), a:NextNumber(-3, 3)), w = V3(a:NextNumber(-15, 15), a:NextNumber(-9, 9), a:NextNumber(-15, 15)),
				p = bloc(root, { Name = "Echarde", Shape = if i % 4 == 0 then Enum.PartType.Block else Enum.PartType.Wedge, Material = Enum.Material.Wood, Color = if i % 3 == 0 then sombre else clair:Lerp(sombre, a:NextNumber(0, 0.35)), Transparency = 1, Size = taille }) }
		end
	end
	local echVu = false
	local function echarder(a)
		if a < 0 or echFini then return end
		table.clear(EP)
		table.clear(EC)
		local d = (1 - math.exp(-2.6 * a)) / 2.6 -- elles partent vite, l'air les freine
		for _, x in echardes do
			if x.fini then continue end
			local q = a / x.vie
			if q >= 1 then
				x.fini, x.p.Transparency = true, 1
				continue
			end
			if not echVu then x.p.Transparency = 0 end
			if q > 0.68 then x.p.Size = x.t * max(0.05, 1 - (q - 0.68) / 0.32) end
			table.insert(EP, x.p)
			table.insert(EC, L * CF(x.v.X * d, max(0.12, HC * 0.45 + x.v.Y * d - 26 * a * a), x.v.Z * d) * ANG(x.r.X + x.w.X * d * 2, x.r.Y + x.w.Y * d * 2, x.r.Z + x.w.Z * d * 2))
		end
		echVu, echFini = true, #EP == 0
		if #EP > 0 then workspace:BulkMoveTo(EP, EC, Enum.BulkMoveMode.FireCFrameChanged) end
	end

	-- V55 : trois planches du couvercle, en volume, passent près de l'œil et sortent par les bords : à gauche, en bas à gauche, en bas à droite (jamais
	-- devant la tête du joueur ni devant le milieu, où l'ombre naît). Une planche = deux pièces : le bois et son liseré.
	local planches, plVu, plFini = {}, false, reduced == true or SANS.morceaux == true
	if not plFini then
		local taille = view.taille or cam.ViewportSize
		local a = Random.new(7)
		local bois, dedans_ = view.plancheTeinte or OR:Lerp(BLANC, 0.3), cDedans or hex("5A3A22")
		for i, x in { { -0.80, 0.16, 2.3, 0.25 }, { 0.62, -0.78, 2.6, 0.27 }, { -0.46, -0.86, 2.9, 0.29 } } do
			if TEL and i == 3 then break end
			local oeil, vise, fov = oeilDehors(T.eclat + x[4]) -- là où sera l'œil quand elle sort du cadre
			local vue, K0 = CFrame.lookAt(oeil, vise), 2 * math.tan(math.rad(fov / 2)) * 1.08
			local larg = K0 * taille.X / taille.Y
			local z = x[3] * UC
			local t_ = V3(1.50, 0.19, 0.74) * UC * (if D.bande then 1 else 0.72)
			planches[i] = { p0 = V3(x[1] * 0.9, HC * 0.80, 0) , p1 = vue * V3(x[1] * larg * z, x[2] * K0 * z, -z), vie = x[4], t = t_, r = V3(a:NextNumber(-1, 1), a:NextNumber(-2, 2), a:NextNumber(-1, 1)), w = V3(a:NextNumber(3, 5), a:NextNumber(-3, 3), a:NextNumber(-6, -4)),
				p = bloc(root, { Name = "Planche", Material = Enum.Material.Wood, Color = bois, Transparency = 1, Size = t_ }),
				l = bloc(root, { Name = "Planche", Material = Enum.Material.SmoothPlastic, Color = dedans_, Transparency = 1, Size = V3(t_.X * 1.01, t_.Y * 1.25, t_.Z * 0.24) }) }
		end
	end
	local function plancher(a)
		if a < 0 or plFini then return end
		table.clear(EP)
		table.clear(EC)
		plFini = true
		for _, x in planches do
			local u = a / x.vie
			if u >= 1 then
				x.p.Transparency, x.l.Transparency = 1, 1
				continue
			end
			plFini = false
			if not plVu then x.p.Transparency, x.l.Transparency = 0, 0 end
			local cf = L * CF(x.p0:Lerp(x.p1, 1 - (1 - u) ^ 1.25) + V3(0, 0.55 * sin(PI * u), 0)) * ANG(x.r.X + x.w.X * a, x.r.Y + x.w.Y * a, x.r.Z + x.w.Z * a)
			table.insert(EP, x.p) table.insert(EC, cf)
			table.insert(EP, x.l) table.insert(EC, cf * CF(0, 0, x.t.Z * 0.39))
		end
		plVu = true
		if #EP > 0 then workspace:BulkMoveTo(EP, EC, Enum.BulkMoveMode.FireCFrameChanged) end
	end

	-- l'arme qui se plante : quelques petits éclats de sol, une seule fois
	local mottes, planterFini = {}, false
	if NOMF == "Arme" then
		local a = Random.new(31)
		local n = if TEL then 5 else 9
		for i = 1, n do
			local az, g = (i + a:NextNumber(-0.35, 0.35)) * 2 * PI / n, a:NextNumber(0.75, 1.25)
			mottes[i] = { v = V3(cos(az) * a:NextNumber(3.5, 7), a:NextNumber(7, 12), sin(az) * a:NextNumber(3.5, 7)), w = V3(a:NextNumber(-9, 9), a:NextNumber(-6, 6), a:NextNumber(-9, 9)),
				t = V3(0.34, 0.20, 0.26) * g, p = bloc(root, { Name = "Motte", Shape = if i % 3 == 0 then Enum.PartType.Block else Enum.PartType.Wedge, Material = Enum.Material.SmoothPlastic,
					Color = hex(if i % 2 == 0 then "E9DFCB" else "B9AE9A"), Transparency = 1, Size = V3(0.34, 0.20, 0.26) * g, CFrame = L * CF(0, -20, 0) }) }
		end
	end
	local function planter(a, c0, h)
		if a < 0 or planterFini then return end
		local f = math.clamp(h / 5, 0.7, 2.2) -- à la mesure de l'arme
		for _, x in mottes do
			local vol = min(a, x.v.Y / 24) -- retombées, elles restent au sol puis s'effacent
			x.p.Transparency = if a < 0.80 then 0 else sat((a - 0.80) / 0.25)
			if x.t then x.p.Size, x.t = x.t * f, nil end
			x.p.CFrame = L * CF(c0.X + x.v.X * vol * f, 0.08 + max(0, x.v.Y * vol - 24 * vol * vol) * f, c0.Z + x.v.Z * vol * f) * ANG(x.w.X * vol, x.w.Y * vol, x.w.Z * vol)
		end
		planterFini = a > 1.05
	end

	-- ------------------------------ lumière : deux lampes et une baisse de l'image, rien dans Lighting
	local lampes = bloc(root, { Name = "Lampes", Transparency = 1, Size = UN * 0.1, CFrame = L })
	local aA, aF = mk("Attachment", lampes), mk("Attachment", lampes)
	local lA = mk("PointLight", aA, { Brightness = 0, Range = 20, Shadows = not TEL }) -- l'éclat et l'objet projettent l'ombre du joueur
	local lF = mk("PointLight", aF, { Brightness = 0, Range = 20, Shadows = false })
	local function lampe(a, l, p, c, b, r) a.Position, l.Color, l.Brightness, l.Range = p, c, b, min(60, r) end
	local grade = mk("ColorCorrectionEffect", cam, { Name = "OuvertureV54" })
	own(function() grade:Destroy() end)
	-- ordinateur seulement : la lumière déborde aux deux chocs, le fond devient flou derrière l'objet (deux effets de la caméra, rien dans Lighting)
	local eclat_, flou = nil, nil
	if not TEL then
		eclat_ = mk("BloomEffect", cam, { Name = "OuvertureEclat", Intensity = 0, Size = 30, Threshold = 0.95, Enabled = false })
		flou = mk("DepthOfFieldEffect", cam, { Name = "OuvertureFlou", NearIntensity = 0, FarIntensity = 0, FocusDistance = 12, InFocusRadius = 10, Enabled = false })
		own(function() eclat_:Destroy() flou:Destroy() end)
	end

	-- ------------------------------ l'écran : deux bandes, un éclair blanc, trois textes
	local TAILLE_E = view.taille or cam.ViewportSize -- (essai au LAB : l'écran 844 × 390 découpé dans la vue)
	local ecran = view.calque or mk("ScreenGui", gui, { Name = "OuvertureV29", IgnoreGuiInset = true, DisplayOrder = 9900, ScreenInsets = Enum.ScreenInsets.None, ClipToDeviceSafeArea = false, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Global })
	own(function() ecran:Destroy() end)
	local MILIEU = Vector2.new(0.5, 0.5)
	local function cadre(y, c, z) return mk("Frame", ecran, { AnchorPoint = Vector2.new(0, y), Position = UDim2.fromScale(0, y), Size = UDim2.fromScale(1, 0), BorderSizePixel = 0, BackgroundColor3 = c, ZIndex = z }) end
	-- les bords s'assombrissent : quatre dégradés droits, du bord vers le milieu
	local bords = {}
	for i, x in { { 0, 0, 0.36, 1, 0 }, { 1, 0, 0.36, 1, 180 }, { 0, 0, 1, 0.46, 90 }, { 0, 1, 1, 0.46, 270 } } do
		local a = Vector2.new(x[1], x[2])
		bords[i] = mk("Frame", ecran, { Name = "Bord", AnchorPoint = a, Position = UDim2.fromScale(x[1], x[2]), Size = UDim2.fromScale(x[3], x[4]), BorderSizePixel = 0, BackgroundColor3 = NOIR, BackgroundTransparency = 1, ZIndex = 0 })
		mk("UIGradient", bords[i], { Rotation = x[5], Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.45, 0.62), NumberSequenceKeypoint.new(1, 1) }) })
	end
	-- de derrière à devant : bords, barres, nom et rareté (sur la barre du haut), l'objet, l'éclair blanc, les autres textes
	local bandeH, bandeB = cadre(0, NOIR, 1), cadre(1, NOIR, 1)
	local flash = cadre(0, hex("FFFADF"), 5) -- au-dessus des bandes : tout l'écran blanchit
	local BLANCHIT = not reduced and view.flash ~= false
	flash.Size, flash.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	local function mot(z)
		local r = {}
		for i = 1, 2 do
			local o = mk("TextLabel", ecran, { AnchorPoint = MILIEU, BackgroundTransparency = 1, FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic),
				TextScaled = true, TextWrapped = true, Text = "", Visible = false, TextColor3 = if i == 1 then hex("140617") else Color3.new(1, 1, 1), ZIndex = (z or 5) + i })
			r[i] = { o, mk("UIStroke", o, { Color = hex("140617"), Thickness = 3, LineJoinMode = Enum.LineJoinMode.Round }) }
		end
		r.grad = mk("UIGradient", r[2][1], { Rotation = 90 })
		return r
	end
	local titre, sous, cote = mot(), mot(), mot()
	local nomG, nomD = mot(1), mot(1)
	-- la sortie du cadre : une copie de l'objet dans un ViewportFrame, dessinée PAR-DESSUS les barres noires et vue par la même caméra. Elle tombe
	-- exactement sur le vrai : on ne voit qu'un objet, qui sort de l'image. Elle s'efface sur lui quand les barres sont parties.
	local vitre, oeilV, copie, copieX = nil, nil, nil, nil
	if D.bande and view.devant ~= false then -- ne marche que dans un ScreenGui : Roblox ne dessine pas un ViewportFrame sous un SurfaceGui rangé dans Workspace
		vitre = mk("ViewportFrame", ecran, { Name = "Devant", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 4, Visible = false, ImageTransparency = 1,
			Ambient = hex("E6E0D8"), LightColor = hex("FFF6E6"), LightDirection = V3(0.4, -1, -0.5) })
		oeilV = mk("Camera", vitre, {})
		vitre.CurrentCamera = oeilV
		copie = win.Model:Clone()
		neutre(copie)
		copie:PivotTo(CFrame.identity)
		copie.Parent = vitre
		if objet.souples then -- la copie s'écrase avec lui
			local os = {}
			for _, p in copie:GetDescendants() do if p:IsA("Bone") then table.insert(os, p) end end
			copieX = { souples = souples(os, objet.pied.Y) }
		end
	end
	-- la matière du gros moment : des rayons (deux rubans chacun, un large et pâle, un fin et vif) derrière l'objet, et
	-- une seule bouffée d'étincelles. Aucun morceau de caisse autour de l'objet (Clément, 22/12) : ceux du mesh flip suffisent. Rien d'autre, et rien après la pose.
	local rayons = {}
	do
		local a = Random.new(7)
		local n = if TEL then D.rayons else math.ceil(D.rayons * 1.7) -- fins et nombreux plutôt que larges
		for i = 1, n do
			local r = { th = 0.22 + (PI - 0.44) * (i - 0.5 + a:NextNumber(-0.42, 0.42)) / n, l = if i % 4 == 2 then a:NextNumber(0.95, 1.20) else a:NextNumber(0.35, 0.85), g = if i % 4 == 2 then a:NextNumber(1.15, 1.45) else a:NextNumber(0.28, 0.75), -- irréguliers : un large sur quatre, des fins, des vides
				 a0 = mk("Attachment", bloc(root, { Name = "Rayon", Transparency = 1, Size = UN * 0.1, CFrame = L })), b = {} }
			r.a1 = mk("Attachment", r.a0.Parent)
			for j, x in { { 1, 0.68 }, { 0.38, 0.35 } } do
				r.b[j] = mk("Beam", r.a0.Parent, { Attachment0 = r.a0, Attachment1 = r.a1, FaceCamera = true, Segments = 1, LightInfluence = 0, LightEmission = 0.45, Enabled = false,
					Color = ColorSequence.new(if j == 1 then OR else OR:Lerp(Color3.new(1, 1, 1), 0.45)), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, x[2]), NumberSequenceKeypoint.new(0.55, mel(x[2], 1, 0.45)), NumberSequenceKeypoint.new(1, 1) }) })
			end
			rayons[i] = r
		end
	end
	local souffle = if reduced then nil else souffler({ parent = root, cf = L, teinte = OR, tel = TEL, dose = math.clamp(D.rayons / 9, 0.35, 1.2), u = HC / 4, r = RAYON * premier, h = NAT.Y * premier })
	local souffle0, souffle1 = false, false
	local jailli, matiereVue = false, false
	local TC, TS, boutique = INF, INF, nil -- la tête touche le plafond ; la caméra part vers la rue ; le magasin qui casse
	local function matiere(t, shot, centreObjet, r)
		local a = t - T.rev
		local on = a >= 0 and (D.bande or a < 1.6)
		if not on and not matiereVue then return end
		matiereVue = on
		if on and not jailli and D.bande and souffle then
			jailli = true
			souffle({ "MasseSortie", "RasSortie", "TraitsSortie" }, centreObjet)
		end
		local f = (if reduced then 0.5 else 1) * (1 - 0.25 * lisse(0.08, 0.15, a) * (1 - lisse(0.45, 0.65, a))) -- plus fins pendant qu'on reconnaît l'objet
		local ouvre = (1 - (1 - sat(a / 0.16)) ^ 3) * mel(1, if D.bande then 0.40 else 0, lisse(T.pose - 0.08, T.pose + 0.50, t)) -- ils restent, plus courts, derrière l'objet
		if TC < INF then ouvre *= 1 - lisse(TC - 0.25, TC, t) + lisse(TS + 0.8, TS + 1.4, t) end
		local fond = L * centreObjet + shot.LookVector * (r + 0.7)
		for _, x in rayons do
			local vis = on and ouvre > 0.01
			for j, b in x.b do
				if b.Enabled ~= vis then b.Enabled = vis end
				if vis then
					local l0, l1 = r * (if j == 1 then 0.10 else 0.03) * x.g, r * (if j == 1 then 0.52 else 0.15) * ouvre * f * x.g
					if x[j] ~= l1 then x[j] = l1 b.Width0, b.Width1 = l0, l1 end
				end
			end
			if vis then
				local th = x.th + 0.10 * a
				local d = shot.RightVector * cos(th) + shot.UpVector * sin(th)
				local long = r * (0.6 + 2.6 * x.l * ouvre) -- courts : un contre-jour derrière l'objet, pas un éventail qui traverse l'image
				if boutique and t < TC and d.Y > 0.05 then long = min(long, max(r * 0.4, (O.Y + boutique.ciel - 0.5 - fond.Y) / d.Y)) end -- jamais tranché par le plafond
				x.a0.Position, x.a1.Position = L:PointToObjectSpace(fond + d * (r * 0.35)), L:PointToObjectSpace(fond + d * long)
			end
		end
	end
	local function ecrire(m, s, y, h, pal, x, l) -- x : milieu, l : largeur
		local on = s ~= nil and s ~= ""
		for i = 1, 2 do
			local o, st = m[i][1], m[i][2]
			if o.Visible ~= on then o.Visible = on end
			if on then
				if o.Text ~= s then o.Text = s end
				if m.y ~= y or m.h ~= h then
					o.Size, o.Position = UDim2.fromScale(l or 0.86, h * 1.22), UDim2.fromScale(x or 0.5, y + (if i == 1 then h * 0.10 else 0))
					st.Thickness = max(2, TAILLE_E.Y * h * 0.096)
				end
			end
		end
		if on then m.y, m.h = y, h end
		if on and m.pal ~= pal then
			m.pal = pal
			local p = if type(pal) == "table" then pal else PALETTES[pal] or PALETTES.Common
			m.grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, hex(p[1])), ColorSequenceKeypoint.new(0.48, hex(p[2])), ColorSequenceKeypoint.new(1, hex(p[3])) })
		end
	end
	local PALPOIDS = {}
	for i, c in colors do PALPOIDS[i] = { c.Top, c.Mid, c.Bottom, from = c.From } end
	local function palPoids(kg)
		local r = PALPOIDS[1]
		for _, p in PALPOIDS do if kg >= p.from then r = p end end
		return r
	end

	-- ------------------------------ le cadreur (V38b) : la boîte prend `part` de la hauteur, ses pieds à `pied` de l'image
	local function cadrer(dim, yaw, az, el, fov, part, pied)
		local K0 = 2 * math.tan(math.rad(fov / 2))
		local ax = V3(sin(az) * cos(el), sin(el), cos(az) * cos(el))
		local d, y = dim.Y / part / K0 * 1.15, dim.Y * 0.45
		local C = ANG(0, yaw, 0)
		for _ = 1, 7 do
			local c = CFrame.lookAt(V3(0, y, 0) + ax * d, V3(0, y, 0))
			local h, b = 9, -9
			for i = -0.5, 0.5 do
				for j = 0, 1 do
					for k = -0.5, 0.5 do
						local p = c:PointToObjectSpace(C * V3(dim.X * i, dim.Y * j, dim.Z * k))
						local v = 0.5 - p.Y / max(0.1, -p.Z) / K0
						h, b = min(h, v), max(b, v)
					end
				end
			end
			d *= (b - h) / part
			y -= (b - pied) * K0 * d
		end
		return d, y, ax
	end

	-- ------------------------------ le magasin : ce que l'objet recouvre, puis le toit et les murs s'il le dépasse
	local monde2 = rue:Inverse() * L -- L -> R
	local KMAX = INF -- sous le seuil de casse, il ne traverse pas le plafond
	if view.magasin then
		local haut = view.plafond
		if not haut then
			for _, p in view.magasin:GetDescendants() do
				if p:IsA("BasePart") and p.Name == "Ceiling" and p.Transparency < 0.98 then
					local y = p.Position.Y - p.Size.Y / 2 - O.Y
					haut = min(haut or INF, y)
				end
			end
		end
		haut = haut or 14.2
		-- V38b : le toit casse quand sa tête touche le plafond (hauteur ≥ 14,2 studs), pour les objets lourds seulement
		if q.kg < (view.casseKg or 100) then KMAX = (haut - 0.6) / NAT.Y
		elseif NAT.Y * q.scaleAt(q.kg) >= haut then
			local a, b = T.pesee, T.poids
			for _ = 1, 30 do
				local m = (a + b) / 2
				if NAT.Y * etat(q, m, reduced).k >= haut then b = m else a = m end
			end
			TC = b
			TS = TC + 0.30
		end
		local cTC = monde2 * centre(if TC < INF then etat(q, TC, reduced).k else 1)
		boutique = casse({ magasin = view.magasin, R = rue, parent = root, tel = TEL, reduit = reduced, cacher = cacher, facade = zf, TC = TC, centre = cTC, axe = cTC.X, joueur = monde2 * PJ,
			fragment = view.fragment or function(p, sites) return game:GetService("GeometryService"):FragmentAsync(p, sites, { CollisionFidelity = Enum.CollisionFidelity.Box }) end })
		if boutique then own(function() boutique.mort = true end) end
	end
	local function vu(k) return if KMAX == INF then k else k / (1 + (k / KMAX) ^ 8) ^ (1 / 8) end

	-- ------------------------------ la fin : la salle s'assombrit derrière l'objet. Des plaques sombres translucides devant les murs, sous le
	-- plafond et sur le sol ; l'objet et le joueur, dedans, gardent toute leur lumière. Rien dans Lighting.
	local voiles = {}
	if boutique then
		local b, c, e = boutique.bord, NOIR:Lerp(OR, 0.06), 0.05
		local x0, x1, z0, z1 = b[1] + 2.4, b[2] - 2.4, b[3] + 2.4, (zf or b[4]) - 1 -- faces intérieures
		local y0, y1 = 0.085, boutique.ciel - 0.12
		local xm, zm, ym = (x0 + x1) / 2, (z0 + z1) / 2, (y0 + y1) / 2
		-- bord à bord : deux plaques qui se recouvrent, même de 0,03 stud, dessinent des tirets noirs dans les coins
		for _, x in { { V3(xm, y1 + e / 2, zm), V3(x1 - x0, e, z1 - z0), 1 }, { V3(xm, y0 - e / 2, zm), V3(x1 - x0, e, z1 - z0), 0.55 },
			{ V3(x0 - e / 2, ym, zm), V3(e, y1 - y0, z1 - z0), 1 }, { V3(x1 + e / 2, ym, zm), V3(e, y1 - y0, z1 - z0), 1 },
			{ V3(xm, ym, z0 - e / 2), V3(x1 - x0, y1 - y0, e), 1 }, { V3(xm, ym, z1 + e / 2), V3(x1 - x0, y1 - y0, e), 1 } } do
			table.insert(voiles, { p = bloc(root, { Name = "Voile", Material = Enum.Material.Neon, Color = c, Transparency = 1, Size = x[2], CFrame = rue * CF(x[1]) }), f = x[3], col = c, tr = 1, haut = #voiles == 0, rue = #voiles == 5 })
		end
	end
	local function ombre_(t) return mel(0.75, 0.42, lisse(T.pose, T.poids + 0.50, t)) end -- plafond et murs s'éclairent sans saut, de l'arrivée de l'objet à la fin
	local FOND = (view.fond or 0.24) * (if D.bande then 1 else 0.6)

	-- ------------------------------ la caméra, en repère L : œil, visée, champ, roulis
	local function oeilDedans(t)
		local u = sat((t - T.sol) / max(0.01, D.dedans))
		-- au fond, contre la paroi du dos, l'œil levé vers le bord : le couvercle s'ouvre au-dessus de nous, il se penche
		local w = PI_ * 0.5
		local e = -avantC * (w * mel(0.86, 0.78, u)) + V3(0, BORD * mel(0.30, 0.36, ease(u)), 0) + V3(avantC.Z, 0, -avantC.X) * (w * 0.10)
		local vise = PJ - avantC * 0.9 + V3(0, mel(BORD, TAILLE * 0.86, 0.60), 0)
		return e, vise, 70, 0.05 * (1 - u)
	end
	local sorti = 0
	local function versAz(a, b, w) return a + ((b - a + PI) % (2 * PI) - PI) * w end
	-- un grand objet demande du recul : elle tourne vers la rue juste assez pour rester entre les murs du magasin
	local azFin = AZ2
	if boutique and TC == INF then
		local k = vu(q.scaleAt(q.kg))
		for i = 0, 20 do
			azFin = versAz(AZ2, azRue - 0.30, i / 20)
			local d, y, ax = cadrer(NAT * k, YAW, azFin, 0.055, 50, 0.66, 0.835)
			local x = (monde2 * (centre(k) + V3(0, y, 0) + ax * d)).X
			if x > boutique.bord[1] + 3 and x < boutique.bord[2] - 3 then break end
		end
	end
	-- un objet haut déborde sur les deux barres ; un petit saute plus haut, jusqu'à celle du haut (GRAND : 0 pour un petit, 1 dès 3,8 studs)
	local GRAND = sat((NAT.Y * premier - 1.6) / 2.2)
	local BRAS_BAS = 1 - GRAND
	local SERRE, HAUTE, BASSE = 0.150, 0.19, 0.22 -- la barre du haut : serrée pendant la cote, puis pendant la sortie du cadre ; celle du bas pendant la sortie
	-- la personne qui ouvre se voit toujours : dès que l'objet est sorti, sa tête entière (cheveux compris) reste sous la barre du haut et dans l'écran.
	-- Rend de combien le plan peut grossir (ou doit réduire, sous 1) pour ça.
	local function voirTete(oeil, vise, fov, haut, pied)
		local c, K0 = CFrame.lookAt(oeil, vise), 2 * math.tan(math.rad(fov / 2))
		local p = c:PointToObjectSpace(PJ + V3(0, TAILLE + 0.60, 0))
		local z = max(0.5, -p.Z) * K0
		local v, x = 0.5 - p.Y / z, (p.X + 1.60) / z * TAILLE_E.Y / TAILLE_E.X
		return math.clamp(min((pied - haut) / max(0.01, pied - v), 0.465 / max(0.01, x)), 0.45, 2)
	end
	local function oeilObjet(t, s, k)
		local u = s.progress
		local g = lisse(T.pose - 0.10, T.pesee + 0.45, t)
		local gros = q.kg >= 100
		local part = mel(0.52, mel(0.58, 0.72, u), g)
		if FAM then part = mel(part, FAM.part, lisse(T.pose - 0.10, T.pose + FAM.nom, t)) end -- sous son nom, au-dessus de son poids
		local petit = NAT.Y * k / (TAILLE * 0.6)
		part *= petit / (1 + petit ^ 6) ^ (1 / 6) -- un petit objet n'approche pas la caméra au point de couper le joueur
		-- la vedette : la caméra le prend 31 % plus grand du bond à la pose (il déborde sur les deux barres), puis rend la place au titre quand il grossit (sa taille à lui ne change pas)
		part *= 1 + (if D.bande then 0.31 else 0.18) * lisse(T.rev + 0.02, T.rev + 0.24, t) * (1 - (if TC < INF then lisse(T.pose, TC - 0.05, t) elseif FAM then lisse(T.pose - 0.06, T.pose + FAM.nom, t) else lisse(T.pose + 0.06, T.pose + 0.50, t)))
		if FAM and FAM.recule then part *= 1 - FAM.recule * lisse(T.pose - 0.03, T.pose + 0.22, t) * (1 - lisse(T.pose + 0.24, T.pose + 0.98, t)) end -- il double de taille en 0,3 s : la caméra recule avec lui, il grandit à l'écran sans bond
		local fov = mel(40, mel(42, 50, u), g)
		local az = AZ2 + 0.10 * ease((t - T.rev) / (T.fin - T.rev))
		az = versAz(az, azFin, lisse(T.pose, T.poids, t))
		if TC < INF then az = versAz(az, azRue - 0.30, lisse(T.pose, TC, t)) end -- de face avant la casse : les plaques partent sur les côtés, jamais devant lui
		local e0, c0 = mel(0.03, 0.055, g), centre(k)
		local pied = mel(0.83, 0.835, g) + (if D.bande then 0.225 * GRAND * sin(PI * sat((t - T.rev) / D.saut)) ^ 2 else 0)
		if FAM then pied = mel(pied, if FAM.flotte then 0.865 else 0.80, lisse(T.pose - 0.10, T.pose + 0.20, t)) end
		local haut = 0.03 + (if D.bande then (HAUTE - 0.09) * (1 - lisse(T.pose - 0.12, T.pose + 0.30, t)) + 0.09 * (1 - lisse(T.pose + 0.10, T.pose + 0.80, t)) else 0)
		haut = max(haut, 0.186 * min(1, 3 * (1 - GRAND)) * lisse(T.pose - 0.30, if D.bande then T.pose + 0.02 else T.nom, t)) -- un petit objet laisse ses cheveux près du titre (il finit à 0,146) : ils restent dessous
		local droite = V3(cos(az), 0, -sin(az))
		local d, y, ax, cote_, vise, oeil
		local large = NAT.Y / sqrt(NAT.X ^ 2 + NAT.Z ^ 2) / (2 * math.tan(math.rad(fov / 2)))
		part /= (1 + (part / large) ^ 8) ^ (1 / 8) -- un objet large et plat : la caméra reste à plus d'une longueur de lui
		local voulu = part
		for i = 1, 6 do
			if i == 6 then -- le plus grand plan permis est connu : on s'y range en douceur, sans cassure
				local f = part / voulu
				part = voulu * f / (1 + f ^ 8) ^ (1 / 8)
			end
			d, y, ax = cadrer(NAT * k, YAW, az, e0, fov, part, pied)
			-- le joueur reste dans l'image, à droite, de plus en plus petit
			cote_ = mel(0.05 * d, min(NAT.X * k * 0.22, 0.10 * d), g)
			vise = c0 + V3(0, y, 0) + droite * cote_
			oeil = vise + ax * d
			if i < 6 then part = min(part * voirTete(oeil, vise, fov, haut, pied), voulu * (if FAM then mel(1.3, 1, lisse(T.pose - 0.06, T.pose + FAM.nom, t)) else 1.3)) end
		end
		if t >= TS and TC < INF then -- il dépasse le magasin : elle recule vers la rue, sans à-coup
			local w = lisse(TS, TS + 0.75, t)
			local delta = (azRue - az + PI) % (2 * PI) - PI
			local azr = az + delta * 0.72 * w
			local dr, yr, axr = cadrer(NAT * k, YAW, azr, mel(e0, 0.12, w), mel(fov, 42, w), mel(part, mel(0.56, if FAM then 0.60 else 0.68, u), w), if FAM and FAM.flotte then 0.865 else 0.835)
			vise = c0 + V3(0, yr, 0) + V3(cos(azr), 0, -sin(azr)) * mel(cote_, 0.06 * dr, w)
			oeil, fov, sorti = vise + axr * dr, mel(fov, 42, w), w
		end
		local basY = 0.7
		if oeil.Y < basY then oeil = V3(oeil.X, basY, oeil.Z) end
		if boutique and t < TC and oeil.Y > boutique.ciel - 1.2 then oeil = V3(oeil.X, boutique.ciel - 1.2, oeil.Z) end
		return oeil, vise, fov, 0
	end

	-- ce qui est devant l'action : chaque meuble entre la caméra et la scène est caché EN ENTIER, une seule fois, dès le premier plan,
	-- et rendu à la fin (même idée que Reveal/HideShelves, mais calculée sur tout le trajet de cette caméra)
	local devant = {}
	if view.magasin then
		local petits = {}
		for _, p in view.magasin:GetDescendants() do
			if p:IsA("BasePart") and p.Transparency < 0.98 then
				local c, z = L:ToObjectSpace(p.CFrame), p.Size
				local r, u, l = c.RightVector, c.UpVector, c.LookVector
				local e = V3(abs(r.X) * z.X + abs(u.X) * z.Y + abs(l.X) * z.Z, abs(r.Y) * z.X + abs(u.Y) * z.Y + abs(l.Y) * z.Z, abs(r.Z) * z.X + abs(u.Z) * z.Y + abs(l.Z) * z.Z) / 2
				local q_ = c.Position
				if q_.Y + e.Y > 0.12 and q_.Y - e.Y < 7 and e.Y < 6 and e.X < 7 and e.Z < 7 and max(abs(q_.X), abs(q_.Z)) < 45 then table.insert(petits, { p = p, q = q_, e = e }) end
			end
		end
		local pris = {}
		local function prendre(x)
			local file = { x }
			pris[x] = true
			local n, lo, hi = 1, x.q - x.e, x.q + x.e
			while #file > 0 and n < 400 do -- de proche en proche, les pièces qui se touchent, dans une boîte de meuble (14 studs)
				local a = table.remove(file)
				for _, b in petits do
					if not pris[b] and abs(a.q.X - b.q.X) < a.e.X + b.e.X + 0.1 and abs(a.q.Z - b.q.Z) < a.e.Z + b.e.Z + 0.1 and abs(a.q.Y - b.q.Y) < a.e.Y + b.e.Y + 0.15 then
						local l2, h2 = lo:Min(b.q - b.e), hi:Max(b.q + b.e)
						if h2.X - l2.X < 14 and h2.Z - l2.Z < 14 then
							lo, hi, n = l2, h2, n + 1
							pris[b] = true
							table.insert(file, b)
						end
					end
				end
			end
		end
		local stop = min(TS, T.fin)
		local t = T.dehors
		while t < stop do
			local oeil, vise, large
			if t < T.rev then oeil, vise = oeilDehors(t) large = 1.25
			else
				local s = etat(q, t, reduced)
				oeil, vise = oeilObjet(t, s, vu(s.k))
				large = if t < T.pose then 1.25 else 0.55 -- pendant la pesée, seulement le couloir central
			end
			local av = V3(vise.X - oeil.X, 0, vise.Z - oeil.Z)
			local loin = av.Magnitude
			av /= loin
			local cotes = V3(-av.Z, 0, av.X)
			for _, x in petits do
				if pris[x] then continue end
				local d = x.q - oeil
				local r = min(x.e.X, x.e.Z)
				local z = d.X * av.X + d.Z * av.Z
				local ecart = abs(d.X * cotes.X + d.Z * cotes.Z)
				if z > -3 and z < loin + 1.5 and ecart < r + min(9, 1.5 + max(0, z) * large * 0.8) then prendre(x)
				elseif t < T.pose and z > 0 and z < loin + 11 and ecart < r + 4.5 then prendre(x) end -- et le meuble collé derrière l'objet : sa silhouette se lit sur un fond vide
			end
			t += 0.12
		end
		sorti = 0
		for x in pris do table.insert(devant, x.p) end
	end
	-- V55 : la fin rappelle la caisse suivante. elle prend les colis du dossier ShelfBoxes du magasin (ou view.caisses) et choisit celui qu'on voit déjà dans le
	-- dernier plan, à côté de l'objet et du joueur. Une copie prend sa place : on cogne deux fois de l'intérieur, le couvercle bâille, sa lumière sort.
	-- Aucun dans le champ : sa lumière entre par le bord de l'image (plus bas). Toit cassé ou mode réduit : la fin de la V54, sans rien.
	local suivante, vers2, refus = nil, 0, {}
	local rayons = view.caisses
	if not rayons and view.magasin then
		local d = view.magasin:FindFirstChild("ShelfBoxes", true)
		rayons = if d then d:GetChildren() else nil
	end
	if TC == INF and not reduced and not SANS.suivante then
		rayons = rayons or {}
		local s = etat(q, T.fin, reduced)
		local oeil, vise, fov = oeilObjet(T.fin, s, vu(s.k))
		local vue, K0 = CFrame.lookAt(oeil, vise), 2 * math.tan(math.rad(fov / 2))
		local RX = TAILLE_E.X / TAILLE_E.Y
		local function ecran_(p)
			local c = vue:PointToObjectSpace(p)
			local z = max(0.1, -c.Z) * K0
			return 0.5 + c.X / z / RX, 0.5 - c.Y / z, z, -c.Z
		end
		local function dire(m, d) table.insert(refus, m.Name .. " : " .. d) end
		local xo, _, zo = ecran_(centre(vu(s.k)))
		local demi = sqrt(NAT.X ^ 2 + NAT.Z ^ 2) * vu(s.k) / 2 / zo / RX
		local xj, _, zj = ecran_(PJ)
		local pris_ = {}
		for p in caches do pris_[p] = true end
		for _, p in devant do pris_[p] = true end
		local mieux, GLISSE = 0, 0.08
		local proche, pAngle = nil, INF -- le colis fermé le plus près du champ, s'il n'y en a aucun dedans
		for _, m in rayons do
			-- Lid : une pièce, ou un Model (tous les colis de zone, L-758). La V55d n'acceptait qu'une pièce : elle refusait tous les vrais colis.
			local lid_ = if m ~= q.box and m:IsA("Model") then m:FindFirstChild("Lid", true) else nil
			local piece = if lid_ then (if lid_:IsA("BasePart") then lid_ else lid_:FindFirstChildWhichIsA("BasePart", true)) else nil
			if not piece then dire(m, "sans couvercle") continue end
			if pris_[piece] then dire(m, "caché par la scène") continue end
			local b, sz = m:GetBoundingBox()
			local p = L:PointToObjectSpace(b.Position)
			local x, y, z, loin = ecran_(p)
			local haut, large = sz.Y / z, sz.Magnitude / 2 / z / RX
			local c_ = vue:PointToObjectSpace(p)
			local angle = abs(math.atan2(c_.X, -c_.Z))
			if angle < pAngle then proche, pAngle = { m = m, cote = if c_.X < 0 then -1 else 1 }, angle end
			-- la caméra glissera vers elle, de 8 % de la largeur au plus, sans sortir le joueur ni l'objet du cadre
			local g = if x < xo then min(GLISSE, max(0, 0.97 - xj - 1.7 / zj / RX)) else -min(GLISSE, max(0, xo - demi - 0.03))
			if loin < 6 or x + g - large < 0.03 or x + g + large > 0.97 or y < 0.24 or y > 0.84 or haut < 0.035 or haut > 0.22 then dire(m, ("hors du cadre (x %.2f, y %.2f, haut %.3f, à %.0f)"):format(x, y, haut, loin)) continue end
			if abs(x - xo) < demi + large + 0.01 or abs(x - xj) < 1.7 / zj / RX + large then dire(m, ("derrière l'objet ou le joueur (x %.2f)"):format(x)) continue end
			if haut <= mieux then dire(m, "plus petit qu'un autre") continue end
			local filtre, ecarte = RaycastParams.new(), { root, view.avatar, m }
			local de, mur = L * oeil, nil
			for _ = 1, 8 do -- une pièce invisible (Bounds, repères) ou de verre ne cache rien : on la traverse
				filtre.FilterDescendantsInstances = ecarte
				local r_ = workspace:Raycast(de, (b.Position - de) * 0.98, filtre)
				if not r_ then mur = nil break end
				mur = r_.Instance
				if mur:IsA("BasePart") and mur.Transparency < 0.5 then break end
				table.insert(ecarte, mur)
			end
			if mur then dire(m, "caché derrière " .. mur.Name) continue end
			dire(m, ("bon (x %.2f)"):format(x))
			mieux = haut
			suivante = { m = m, x = x + g, g = g }
		end
		if suivante then
			local m = suivante.m
			local c = m:Clone()
			neutre(c)
			local b, sz = m:GetBoundingBox()
			local G = CF(b.Position - V3(0, sz.Y / 2, 0)) * m:GetPivot().Rotation
			local lid_, L2 = c:FindFirstChild("Lid", true), {}
			local lo, hi = V3(INF, INF, INF), V3(-INF, -INF, -INF)
			for _, p in c:GetDescendants() do
				if p:IsA("BasePart") then
					local rel, dl = G:ToObjectSpace(p.CFrame), p == lid_ or p:IsDescendantOf(lid_)
					if dl then lo, hi = lo:Min(rel.Position - p.Size / 2), hi:Max(rel.Position + p.Size / 2) end
					table.insert(L2, { p, rel, p.Transparency, dl })
					p.Transparency = 1
				end
			end
			c.Name, c.Parent = "Suivante", root
			local rang = m:GetAttribute("BoxRarity") or string.match(m.Name, "(%a+)$") -- la rareté que son étiquette montre déjà
			local coul = if TEINTE[rang or ""] then teinte(rang) else hex("FFE39A")
			local clair = coul:Lerp(BLANC, 0.45)
			suivante.G, suivante.pieces, suivante.sz, suivante.gond = G, L2, sz, V3((lo.X + hi.X) / 2, lo.Y, hi.Z)
			suivante.coeur = bloc(root, { Name = "Suivante", Material = Enum.Material.Neon, Color = neon(clair), Transparency = 1, Size = V3((hi.X - lo.X) * 0.80, 0.12, (hi.Z - lo.Z) * 0.80), CFrame = G * CF((lo.X + hi.X) / 2, lo.Y - 0.02, (lo.Z + hi.Z) / 2) })
			suivante.repos = CF((lo.X + hi.X) / 2, lo.Y - 0.02, (lo.Z + hi.Z) / 2)
			local at = mk("Attachment", suivante.coeur, { Position = V3(0, sz.Y * 0.35, -sz.Z * 0.75) })
			suivante.lampe = mk("PointLight", at, { Brightness = 0, Range = 16, Shadows = false, Color = clair })
			suivante.rais = {}
			for i = -1, 1 do
				local a0 = mk("Attachment", suivante.coeur, { Position = V3(i * (hi.X - lo.X) * 0.27, 0, -(hi.Z - lo.Z) * 0.34) })
				local a1 = mk("Attachment", suivante.coeur, { Position = a0.Position })
				suivante.rais[i + 2] = { a0 = a0, a1 = a1, d = V3(i * 0.55, 0.95, -0.75), l = sz.Y * (if i == 0 then 2.6 else 2.0), b = mk("Beam", suivante.coeur, { Attachment0 = a0, Attachment1 = a1, FaceCamera = true, Segments = 1, LightInfluence = 0, LightEmission = 0.35, Enabled = false,
					Color = ColorSequence.new(clair), Width0 = sz.X * 0.16, Width1 = sz.X * 0.70, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.5, 0.42), NumberSequenceKeypoint.new(1, 1) }) }) }
			end
			vers2 = -suivante.g
		else
			-- aucun colis dans le champ : c'est sa lumière qui entre par le bord de l'image, de son côté, au même rythme. Sans aucun colis fermé au magasin :
			-- la lueur dorée de la rue, où attendent les autres magasins. Tout est placé par rapport à l'œil : le repli tient dans n'importe quelle salle.
			local rang = proche and (proche.m:GetAttribute("BoxRarity") or string.match(proche.m.Name, "(%a+)$"))
			local clair = (if rang and TEINTE[rang] then teinte(rang) else hex("FFE39A")):Lerp(BLANC, 0.30)
			local cote = if proche then proche.cote elseif xj > 0.5 then -1 else 1
			local z = max(4, (vise - oeil).Magnitude * 0.55)
			local libre = if cote * (xj - 0.5) > 0 then sat(((if cote < 0 then xj else 1 - xj) - 1.7 / zj / RX) / 0.17) else 1 -- jamais sur le joueur
			local U = K0 * z -- une hauteur d'écran, à cette distance
			suivante = { bord = true, cote = cote, m = proche and proche.m, off = CF(cote * (0.5 * RX + 0.015) * U, -0.04 * U, -z), rais = {}, x = if cote < 0 then 0 else 1 }
			suivante.coeur = bloc(root, { Name = "Suivante", Transparency = 1, Size = V3(0.1, 0.1, 0.1) })
			for i = -1, 1 do
				local a0 = mk("Attachment", suivante.coeur, { Position = V3(0, i * 0.035 * U, 0) })
				local a1 = mk("Attachment", suivante.coeur, { Position = a0.Position })
				suivante.rais[i + 2] = { a0 = a0, a1 = a1, d = V3(-cote, 0.10 + i * 0.42, 0).Unit, l = U * libre * (if i == 0 then 0.30 else 0.24), b = mk("Beam", suivante.coeur, { Attachment0 = a0, Attachment1 = a1, FaceCamera = true, Segments = 1, LightInfluence = 0, LightEmission = 0.35, Enabled = false,
					Color = ColorSequence.new(clair), Width0 = 0.035 * U, Width1 = 0.13 * U, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.5, 0.42), NumberSequenceKeypoint.new(1, 1) }) }) }
			end
		end
	end
	local function rappeler(t, shot)
		if not suivante then return end
		local a = t - T.poids - 0.06
		if a < 0 then return end
		local x = suivante
		if x.bord then
			if not x.vu then
				x.vu = true
				for _, r_ in x.rais do r_.b.Enabled = false end -- pas de rayon lisse
			end
			x.coeur.CFrame = shot * x.off
			local jour_ = 0.35 * sin(PI * sat(a / 0.17)) + 0.45 * sin(PI * sat((a - 0.12) / 0.22)) + 0.85 * lisse(0, 0.16, a - 0.12)
			for _, r_ in x.rais do r_.a1.Position = r_.a0.Position + r_.d * (r_.l * jour_) end
			return
		end
		if not x.vu then
			x.vu = true
			for _, p in x.m:GetDescendants() do if p:IsA("BasePart") then cacher(p) end end
			for _, p in x.pieces do p[1].Transparency = p[3] end
			x.coeur.Transparency = 0
			for _, r_ in x.rais do r_.b.Enabled = false end -- pas de rayon lisse
		end
		local a2 = a - 0.12
		local c1, c2 = sin(PI * sat(a / 0.17)), sin(PI * sat(a2 / 0.22)) -- deux coups : un petit, un franc
		local ouvre = math.rad(9) * c1 + math.rad(26) * c2 + math.rad(15) * lisse(0.04, 0.20, a2)
		local jour_ = 0.35 * c1 + 0.45 * c2 + 0.85 * lisse(0, 0.16, a2)
		local cf = x.G * CF(0, x.sz.Y * (0.07 * c1 + 0.30 * c2), 0) * ANG(0, 0, 0.05 * c1 * sin(26 * a) + 0.085 * c2 * sin(24 * a2))
		for _, p in x.pieces do
			p[1].CFrame = cf * (if p[4] then CF(x.gond) * ANG(ouvre, 0, 0) * CF(-x.gond) * p[2] else p[2])
		end
		x.coeur.CFrame = cf * x.repos
		x.lampe.Brightness = 2.6 * jour_
		for _, r_ in x.rais do r_.a1.Position = r_.a0.Position + r_.d * (r_.l * jour_) end
	end
	local derniereSortie, prepare_ = false, false
	local vuNoirci = 0
	-- le plâtre du plafond : de vrais morceaux qui tombent autour de l'objet, et leur poussière, derrière lui
	local platre, nuage, PP, PC2, platreFini, platreVu, kTC = {}, nil, {}, {}, false, false, 1
	if TC < INF then
		local a = Random.new(23)
		for i = 1, if TEL then 10 else 24 do
			local az, d, z = i * 2.4 + a:NextNumber(-0.3, 0.3), a:NextNumber(1.1, 1.9) * RAYON, a:NextNumber(0.45, 1.25)
			platre[i] = { p = bloc(root, { Name = "Platre", Material = Enum.Material.Plaster, Color = hex(if i % 3 == 0 then "D9D2C4" else "EFEAE0"), Transparency = 1, Shape = if i % 2 == 0 then Enum.PartType.Wedge else Enum.PartType.Block, Size = V3(z * 1.3, z * 0.55, z) }),
				az = az, d = d, dt = a:NextNumber(0, 0.10), v = a:NextNumber(1, 4), w = V3(a:NextNumber(-7, 7), a:NextNumber(-7, 7), a:NextNumber(-7, 7)), h = z * 0.3 }
		end
		local source = bloc(root, { Name = "Nuage", Transparency = 1, Size = V3(24, 0.5, 16), CFrame = L })
		nuage = mk("ParticleEmitter", source, { Enabled = false, Rate = 0, Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(hex("EDE6DA")), LightEmission = 0, LightInfluence = 0.8, EmissionDirection = Enum.NormalId.Bottom,
			Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, Lifetime = NumberRange.new(0.8, 1.3), Speed = NumberRange.new(4, 9), Drag = 1.5, SpreadAngle = Vector2.new(25, 25), Acceleration = V3(0, -7, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.5), NumberSequenceKeypoint.new(1, 6.5) }), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.5, 0.55), NumberSequenceKeypoint.new(1, 1) }) })
	end
	local function platrer(t, c0, oeil, k)
		local a = t - TC
		if a < 0 or platreFini or not boutique then return end
		local haut = boutique.ciel - 0.4
		if not platreVu then
			platreVu = true
			kTC = k
			local loin = V3(c0.X - oeil.X, 0, c0.Z - oeil.Z).Unit -- derrière l'objet : jamais devant lui
			nuage.Parent.CFrame = L * CF(c0.X + loin.X * 7, haut, c0.Z + loin.Z * 7)
			if not reduced then nuage:Emit(if TEL then 14 else 38) end
			for _, x in platre do
				x.p.Transparency = 0
			end
		end
		platreFini = true
		table.clear(PP)
		table.clear(PC2)
		for _, x in platre do
			if x.pose then continue end -- au sol, il ne bouge plus
			local b = max(0, a - x.dt)
			local chute = sqrt((haut - x.h) / 32) -- 64 studs/s² : au sol en une demi-seconde
			local u = min(b, chute)
			if b < chute then platreFini = false else x.pose = true end
			local d = x.d * kTC + x.v * u
			table.insert(PP, x.p)
			table.insert(PC2, L * CF(c0.X + sin(x.az) * d, max(x.h, haut - 32 * u * u), c0.Z + cos(x.az) * d) * ANG(x.w.X * u, x.w.Y * u, x.w.Z * u))
		end
		if #PP > 0 then workspace:BulkMoveTo(PP, PC2, Enum.BulkMoveMode.FireCFrameChanged) end
	end
	local function choc(t) return if TC < INF then lisse(TC - 0.035, TC, t) * (1 - lisse(TC + 0.05, TC + 0.20, t)) else 0 end -- le blanc du toit qui casse : plein 0,05 s, l'image se lit à 0,15 s
	local SECOUSSES = { { T.eclat, 0.008, 0.25 }, { T.casse, 0.020, 0.38 }, { T.pose, if ECRASE then 0.030 else 0.012, 0.34 }, { TC, 0.032, 0.50 } }
	for _, e in q.etapes do table.insert(SECOUSSES, { e.f + 0.10, 0.007, 0.20 }) end
	local PAL = PALETTES[rar] or PALETTES.Common
	-- ------------------------------ OUVERTURE ENTIÈRE : le couvercle, puis l'écrasement
	local ARRIVEE = PJ - V3(cos(AZ2), 0, -sin(AZ2)) * 3.3 -- à côté du joueur, à ses pieds
	-- angle du couvercle, écrasement de la caisse, blancheur
	local function couvercle(t)
		local angle, tasse, bl = 0, 0, 0
		local n = #q.etapes
		for i, e in q.etapes do
			if t < e.o then break end
			local a, b = t - e.o, t - e.f
			local ouvre = sat(a / 0.15)
			angle = math.rad(108) * (1 - (1 - ouvre) ^ 3) + math.rad(16) * exp(-9 * max(0, a - 0.10)) * sin(max(0, a - 0.10) * 24)
			bl = 1 - lisse(0, 0.16, a) * (1 - 0.35 * (i - 1) / n)
			tasse = -0.05 * exp(-12 * a) * sin(min(PI, a * 24))
			if b >= 0 then -- il se referme d'un coup : de plus en plus vite, un petit rebond, puis plus rien
				angle = if b < 0.10 then angle * (1 - (b / 0.10) ^ 2) else math.rad(7) * exp(-30 * (b - 0.10)) * abs(sin((b - 0.10) * 60)) * (1 - lisse(0.18, 0.24, b))
				if b >= 0.10 then tasse = 0.09 * exp(-16 * (b - 0.10)) * (1 - lisse(0.24, 0.32, b)) end
				bl = max(bl, lisse(0.06, 0.22, b) * (0.45 + 0.55 * i / n))
			end
		end
		if ECRASE and t >= T.rev then angle, tasse, bl = math.rad(112) * (1 - (1 - sat((t - T.rev) / 0.11)) ^ 2), 0, 1 end -- le couvercle saute
		return angle, tasse, bl
	end
	local boule_ = if ECRASE then bloc(root, { Name = "Boule", Shape = Enum.PartType.Ball, Material = Enum.Material.SmoothPlastic, Color = hex("08070C"), Transparency = 1, Size = UN * 3.4 * KP }) else nil
	local morc, dalles, creux = {}, {}, {}
	if ECRASE then
		local a = Random.new(4)
		local bois, casse_ = cDedans or hex("5A3A22"), hex("CC9452")
		local or_ = view.plancheTeinte or OR:Lerp(BLANC, 0.25)
		local camA, joueA = AZ1, PHI
		-- jamais vers l'œil ni vers le joueur : les morceaux partent par les côtés
		local function cote_(az)
			for _, x in { { camA, 0.75 }, { joueA, 0.80 } } do
				local d = (az - x[1] + PI) % (2 * PI) - PI
				if abs(d) < x[2] then az = x[1] + (if d < 0 then -1 else 1) * (x[2] + abs(d) * 0.4) end
			end
			return az
		end
		local rot = ANG(0, LACET, 0)
		local function ajoute(nom, c, taille, coul, lid, petit)
			local w = rot * (c * KP)
			w = V3(w.X * 1.25, w.Y * 0.55, w.Z * 1.25) -- écrasée
			local az = cote_(math.atan2(w.X, w.Z) + a:NextNumber(-0.5, 0.5))
			local vh = if petit then a:NextNumber(5, 32) else (if lid then a:NextNumber(18, 30) else a:NextNumber(8, 28))
			table.insert(morc, { c = w, v = V3(sin(az) * vh, a:NextNumber(10, 27), cos(az) * vh), ax = V3(a:NextNumber(-1, 1), a:NextNumber(-1, 1), a:NextNumber(-1, 1) + 0.01), w = if petit then a:NextNumber(12, 30) else a:NextNumber(5, 15),
				bas = 0.5 * min(taille.X, taille.Y, taille.Z) * KP, t = taille * KP, petit = petit, rot = rot * (if lid then ANG(math.rad(112), 0, 0) else CFrame.identity),
				p = bloc(root, { Name = nom, Shape = if petit then Enum.PartType.Wedge else Enum.PartType.Block, Material = Enum.Material.Wood, Color = coul, Transparency = 1, Size = taille * KP }) })
		end
		for i, m in MORCEAUX do
			local c = V3(m[1], m[2], m[3])
			local lid = m[7] == 1
			if lid then c = CF(gond) * ANG(math.rad(112), 0, 0) * CF(-gond) * c end
			ajoute("Morceau_" .. (i - 1), c, V3(m[4], m[5], m[6]), or_, lid, false)
		end
		for i = 1, if TEL then 8 else 16 do
			local g = a:NextNumber(0.3, 0.6)
			local az = a:NextNumber(0, 2 * PI)
			ajoute("Echarde", V3(sin(az) * 0.8, 0.9, cos(az) * 0.8), V3(g * 0.35, g * 0.25, g), if i % 3 == 0 then OR else (if i % 3 == 1 then casse_ else bois), false, true)
		end
		for i, m in DALLES do
			if TEL and i % 2 == 0 then continue end
			creux[#creux + 1] = bloc(root, { Name = "Creux_" .. (i - 1), Material = Enum.Material.SmoothPlastic, Color = hex("1A1313"), Transparency = 1, Size = V3(m[9], 0.02, m[10]) })
			dalles[#dalles + 1] = { m = m, i = i - 1, u = V3(m[1], 0, m[2]).Unit, p = bloc(root, { Name = "Dalle_" .. (i - 1), Material = Enum.Material.SmoothPlastic, Color = hex("D9D2C4"), Transparency = 1, Size = V3(m[9], m[5 + 1], m[10]) }) }
		end
	end
	-- trois images d'arrêt juste après l'image claire : le choc se lit
	local function depuis(t) local a = t - T.pose return if a < 1 / 60 then a else max(1 / 60, a - 0.05) end
	local casseFini, MP, MC = false, {}, {}
	local function ecraser(t, k)
		if casseFini or t < T.pose then return end
		local a = depuis(t)
		if t - T.pose > 1.15 then
			casseFini = true
			for _, x in morc do x.p.Transparency = 1 end
			for i, x in dalles do x.p.Transparency, creux[i].Transparency = 1, 1 end
			return
		end
		table.clear(MP)
		table.clear(MC)
		local GR = 78
		a += 0.030 -- dès la première image, la caisse est déjà ouverte par le choc
		for _, x in morc do
			local d = (1 - exp(-3 * a)) / 3
			local h0, vy = x.c.Y - x.bas, x.v.Y
			local tl = (vy + sqrt(vy * vy + 2 * GR * max(0, h0))) / GR
			local u = min(a, tl)
			local y = x.bas + h0 + vy * u - GR / 2 * u * u
			if a > tl then
				local b = a - tl
				y = x.bas + max(0, min(7, GR * tl * 0.16) * b - GR / 2 * b * b)
			end
			local e = 1 - lisse(if x.petit then 0.50 else 0.66, 0.92, a)
			x.p.Transparency = if e > 0 then 0 else 1
			x.p.Size = x.t * max(0.02, e)
			table.insert(MP, x.p)
			table.insert(MC, L * CF(x.c.X + x.v.X * d, y, x.c.Z + x.v.Z * d) * CFrame.fromAxisAngle(x.ax, x.w * (1 - exp(-3.2 * min(a, tl + 0.08))) / 3.2) * x.rot)
		end
		local c1 = centre(k)
		a -= 0.030
		for i, x in dalles do -- le sol se fend sous le poids : chaque dalle se dresse puis se referme à sa place
			local m = x.m
			local b = a + 0.03 - 0.013 * m[3]
			local on = b > 0 and b < m[8]
			local w = lisse(0, 0.05, b) * (1 - lisse(0.20, m[8], b) ^ 1.6)
			x.p.Transparency, creux[i].Transparency = if on then 0 else 1, if on then 1 - min(1, w * 6) else 1
			local o = V3(c1.X + m[1], 0, c1.Z + m[2])
			creux[i].CFrame = L * CF(o + V3(0, 0.012, 0))
			table.insert(MP, x.p)
			table.insert(MC, L * CF(o + V3(x.u.X * 0.22 * w, 0.02 + m[5] * w - m[6] / 2, x.u.Z * 0.22 * w)) * CFrame.fromAxisAngle(V3(-x.u.Z, m[7], x.u.X), -m[4] * w))
		end
		workspace:BulkMoveTo(MP, MC, Enum.BulkMoveMode.FireCFrameChanged)
	end
	-- l'objet : une boule noire qui tourne, impossible à reconnaître ; au choc il s'ouvre et écrase la caisse. Rend sa place.
	local function arriver(t, k)
		local c0 = centre(k)
		local b = t - T.rev
		if t < T.pose then
			local y = (0.6 + 2.7 * (1 - (1 - min(1, b / 0.20)) ^ 3) + 0.15 * sin(min(1, max(0, b - 0.20) / 0.16) * PI / 2)) * U
			if b > 0.36 then y -= (y - 1.5 * U) * ((b - 0.36) / 0.07) ^ 2 end
			local e = 1 + 0.22 * (1 - lisse(0.03, 0.18, b)) + 0.30 * lisse(0.36, 0.42, b)
			boule_.Transparency = 0
			boule_.Size = V3(1 / sqrt(e), e, 1 / sqrt(e)) * 3.4 * KP
			boule_.CFrame = L * CF(c0.X, y + 1.7 * KP, c0.Z) * ANG(math.rad(-60 + 520 * (1 - (1 - b / 0.43) ^ 1.6)), math.rad(30 + 80 * lisse(0, 0.43, b)), 0)
			return c0
		end
		if boule_.Transparency ~= 1 then boule_.Transparency = 1 end
		local a = depuis(t)
		local choc = 0
		for _, x in q.segs do if t >= x.t2 then choc += 0.05 * exp(-7 * (t - x.t2)) * sin(16 * (t - x.t2)) end end
		local w = lisse(T.retour, T.retour + 0.60, t) -- il glisse jusqu'au joueur, à une taille qu'il peut avoir à ses pieds
		local e = mel(k * (1 - 0.20 * exp(-10 * a) * cos(26 * a)) * (1 + choc), min(k, 2.6 / NAT.Y), w)
		c0 = c0:Lerp(ARRIVEE, w)
		local cf = L * CF(c0 + V3(0, 0.03 + 1.1 * sin(PI * w), 0)) * ANG(0, YAW + 0.09 * exp(-8 * a) * sin(30 * a) + 0.22 * max(0, t - T.poids) ^ 2 / (max(0, t - T.poids) + 0.6), 0)
		montrer(objet, true)
		poserObjet(objet, cf, e)
		if clair then
			local v = 1 - lisse(0.03, 0.17, a)
			montrer(clair, v > 0)
			if v > 0 then
				poserObjet(clair, cf, e * 1.012)
				local noire = t - T.pose < 0.016 -- noir sur l'image très claire, puis blanc chaud
				for _, p in clair.parts do p[1].Color = if noire then NOIR else hex("FFF0BD") end
				for _, p in clair.parts do p[1].Transparency = 1 - 0.9 * v * (1 - p[2]) end
			end
		end
		return c0
	end
	-- V55 : pendant que la cote grimpe sur la dernière ombre, la salle franchit les rangs un par un et s'arrête sur le vrai (celui du serveur) :
	-- à chaque palier la lumière prend la couleur du rang, l'ombre grossit d'un cran et le garde, son liseré s'élargit. Le dernier tombe avec le mot.
	local PALIERS = {}
	if D.bande and not SANS.montee then
		local rangs = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine" }
		local rang = table.find(rangs, rar) or 1
		local n = min(rang - 1, if rang >= 6 then 4 else 3)
		for i = 1, n do PALIERS[i] = { t = T.compte - (n - i) * 0.36, r = rangs[rang - n + i], c = teinte(rangs[rang - n + i]) } end
	end
	local function palier(t) -- le rang atteint, son âge, sa force (1 au choc, 0 après), la taille de l'ombre
		local i, taille = 0, if #PALIERS > 0 then 0.90 else 1
		for j_, x in PALIERS do
			local a = t - x.t
			if a >= 0 then
				i = j_
				taille += 0.10 / #PALIERS * (1 - (1 - sat(a / 0.10)) ^ 3) + (if reduced then 0 else 0.014 * sin(PI * sat(a / 0.26)))
			end
		end
		local a = if i > 0 then t - PALIERS[i].t else 0
		return i, a, if i > 0 then exp(-6 * a) * sat(a / 0.03 + 0.34) else 0, taille
	end
	local rangVu = 0
	-- option éteinte (view.sautRarete, part des ouvertures de 0 à 1) : pendant que la cote grimpe, l'objet encore noir, le titre montre une rareté ; quand la
	-- cote se pose, la vraie claque. Tantôt c'était déjà elle, tantôt le cran d'en dessous : le joueur ne peut pas deviner. La rareté est celle du serveur ;
	-- ce tirage ne choisit que la mise en scène.
	local SAUT = tonumber(view.sautRarete) or 0
	local SOUS = if SAUT > 0 then (if Random.new():NextNumber() < SAUT then ({ Uncommon = "Common", Rare = "Uncommon", Epic = "Rare", Legendary = "Epic", Mythic = "Legendary", Secret = "Mythic", Divine = "Secret" })[rar] else nil) or rar else nil
	local SILH = if reduced or view.flash == false or not D.bande then 0 else 0.04
	-- l'arrêt sur image : l'objet monte d'un coup, reste presque immobile devant la bande, puis retombe à l'heure prévue. Les vitesses se
	-- raccordent (courbe d'Hermite) : aucun à-coup, et la durée de l'ouverture ne change pas.
	local G0, G1, H0, H1, LEN = 0.28, 0.76, 0.50, 0.57, 0.07 / 0.48
	local function gele(t)
		local x = (t - T.rev) / D.saut
		if not D.bande or reduced or x <= 0 or x >= 1 then return t end
		local a, b, p, v, m, n = G0, G1, H0, H1, LEN, LEN
		if x < G0 then a, b, p, v, m, n = 0, G0, 0, H0, 2.6, LEN elseif x > G1 then a, b, p, v, m, n = G1, 1, H1, 1, LEN, 1.6 end
		local d = b - a
		local u = (x - a) / d
		local u2, u3 = u * u, u * u * u
		return T.rev + D.saut * ((2 * u3 - 3 * u2 + 1) * p + (u3 - 2 * u2 + u) * d * m + (3 * u2 - 2 * u3) * v + (u3 - u2) * d * n)
	end
	local TB = T.pose - 0.12 -- il retombe : les barres repartent
	-- « 1 IN N » : un seul compteur, de l'éclat à la vraie cote. Il part tout en bas et roule sans jamais s'arrêter pendant les ombres (un nombre
	-- figé sur une ombre se lirait comme SA cote) ; il ralentit au faux arrêt, atteint 1 % de la cote, puis la grande montée. Il ne se pose que sur la vraie.
	-- Le jeu affiche les cotes à l'échelle de la zone (UnboxPlan.itemOddsShown : en zone 6, une vraie cote de 2 s'écrit déjà 5 milliards) : le compteur
	-- roule donc sur les nombres MONTRÉS, view.oddsShown(cote) -> nombre et view.formatShown(nombre) -> texte ; sans eux, sur les cotes telles quelles.
	local montre, ecrit = view.oddsShown or function(n) return n end, view.formatShown or view.formatOdds
	local COTE = montre(win.Odds)
	local BAS = max(COTE * 0.01, sqrt(COTE))
	local faux0, faux1, c0_ = q.slots[#q.slots - 1].at + 0.06, T.ombre, T.eclat + 0.06
	local LENT = 0.30 -- sa vitesse au faux arrêt, en part de sa vitesse normale
	local LONG = (faux0 - c0_) + (faux1 - faux0) * LENT + (T.cote - faux1)
	local function compteur(t)
		if t >= T.compte then return COTE end
		if t >= T.cote then return min(max(2, COTE - 1), floor(BAS * (COTE / BAS) ^ (1 - (1 - sat((t - T.cote) / (T.compte - T.cote))) ^ 2.2))) end
		local x = min(max(0, t - c0_), faux0 - c0_) + math.clamp(t - faux0, 0, faux1 - faux0) * LENT + max(0, t - faux1)
		return max(2, floor(BAS ^ (x / LONG))) -- « 1 in 1 » n'existe pas (Cantin, 11/12)
	end
	local function paint(s)
		local t, k = s.t, vu(s.k)
		local dedans = t >= T.sol and t < T.dehors
		local h = NAT.Y * k
		if TC < INF and boutique and not prepare_ and t >= TC then -- à l'image même où les plaques remplacent le plafond : celles qui montent passaient derrière ce toit gris (moitié de plafond grise)
			prepare_ = true
			boutique.preparer()
		end

		local PI__, PA, PF, PT = 0, 0, 0, 1
		if t >= T.ombre - 0.02 and t < T.rev then PI__, PA, PF, PT = palier(t) end

		-- caméra
		local oeil, vise, fov, roulis
		if dedans then oeil, vise, fov, roulis = oeilDedans(t)
		elseif t < T.rev then oeil, vise, fov, roulis = oeilDehors(max(t, T.dehors))
		else
			local a0, b0, f0 = oeilDehors(T.rev)
			if ECRASE and t < T.pose + 0.60 then
				-- il monte : l'œil le suit un peu, puis plonge au choc et rejoint le plan de l'objet, sans coupe
				local monte = lisse(T.rev, T.rev + 0.20, t) * (1 - lisse(T.rev + 0.36, T.pose, t))
				b0 += V3(0, 1.5 * UC * monte, 0)
				a0 += (a0 - b0).Unit * (1.6 * UC * monte)
				oeil, vise, fov, roulis = a0, b0, f0, 0
				if t > T.pose then
					local a1, b1, f1 = oeilObjet(t, s, k)
					local w = lisse(T.pose, T.pose + 0.60, t)
					oeil, vise, fov = a0:Lerp(a1, w), b0:Lerp(b1, w), mel(f0, f1, w)
				end
			else
				oeil, vise, fov, roulis = oeilObjet(gele(t), s, k)
				if not ECRASE and t < T.rev + 0.50 then -- commun : même raccord, sans coupe
					local w = lisse(T.rev, T.rev + 0.50, t)
					oeil, vise, fov = a0:Lerp(oeil, w), b0:Lerp(vise, w), mel(f0, fov, w)
				end
			end
			local w = lisse(T.retour, T.retour + 0.65, t)
			if w > 0 then -- la fin : le joueur en entier, l'objet arrive à côté de lui
				local az = AZ2
				local v1 = (PJ + ARRIVEE) / 2 + V3(0, 2.3, 0)
				oeil, vise, fov = oeil:Lerp(v1 + V3(sin(az) * 11.5, 1.6, cos(az) * 11.5), w), vise:Lerp(v1, w), mel(fov, 40, w)
			end
		end
		if vers2 ~= 0 and t > T.poids then
			local av = vise - oeil
			vise += V3(-av.Z, 0, av.X).Unit * (vers2 * lisse(T.poids, T.poids + 0.50, t) * (1 - lisse(T.retour - 0.10, T.retour + 0.55, t)) * av.Magnitude * 2 * math.tan(math.rad(fov / 2)) * TAILLE_E.X / TAILLE_E.Y)
		end
		local zoom = 1
		for i, x in q.slots do
			local a = t - x.at
			if a >= 0 and t < T.rev and i == s.slot then zoom *= 1 + (if x.arret then 0.04 else 0.02) * exp(-6 * a) * (1 - exp(-40 * a)) end
		end
		for _, x in q.segs do
			if t >= x.t2 then zoom *= 1 + 0.045 * exp(-8 * (t - x.t2)) * (1 - exp(-45 * (t - x.t2))) end
		end
		if t >= T.eclat and t < T.rev then zoom *= 1 - 0.05 * exp(-7 * (t - T.eclat)) * (1 - exp(-55 * (t - T.eclat))) end -- le souffle repousse l'image
		if ECRASE and t >= T.pose then zoom *= 1 + 0.13 * exp(-6 * (t - T.pose)) end
		zoom *= 1 + 0.045 * ease((t - T.rappel) / q.tenue * 0.8) * (1 - lisse(T.retour, T.retour + 0.5, t)) -- la fin avance encore, très lentement
		local sx, sy = 0, 0
		if not reduced then
			for _, x in SECOUSSES do
				local a = t - x[1]
				if a >= 0 and a < x[3] then
					local e = x[2] * (1 - a / x[3]) ^ 2
					sx += e * sin(a * 11 * 2 * PI)
					sy += e * cos(a * 9 * 2 * PI) * sat(a / 0.03)
				end
			end
		end
		fov = 2 * math.deg(math.atan(math.tan(math.rad(fov / 2)) / zoom))
		local shot = CFrame.lookAt(L * oeil, L * vise) * ANG(sy, sx, roulis)
		cam.CameraType = Enum.CameraType.Scriptable
		cam.CFrame, cam.FieldOfView, cam.Focus = shot, fov, shot * CF(0, 0, -10)
		s.distance = (oeil - vise).Magnitude
		if boutique and not derniereSortie then
			local z = (rue:PointToObjectSpace(shot.Position)).Z
			if z > boutique.zf - 5 then derniereSortie = true boutique.sortir() end
		end

		if boutique then boutique.suite() end
		if #devant > 0 and t >= T.sol then
			for _, p in devant do cacher(p) end
			table.clear(devant)
		end

		-- la caisse
		entrer(dedans)
		local blanc, force, ang, feu = 0, 0, 0, 0
		if t < T.eclat then
			local lacet, y = LACET, 0
			if t < T.sol then
				local u = t / T.sol
				y = 2.4 * (1 - u * u) + 0.10 * sin(PI * lisse(0.86, 1, u))
			end
			if dedans then
				local u = (t - T.sol) / D.dedans
				ang = math.rad(12 + 64 * ease(u / 0.60))
			else
				ang = math.rad(if D.dedans > 0 then 24 else 10) * (1 - lisse(T.dehors, T.dehors + 0.22, t)) * (if t < T.sol then 0 else 1)
				for i = 1, D.coups do -- des poussées de plus en plus serrées
					local a = T.dehors + D.charge * (0.16 + 0.62 * (1 - (1 - (i - 1) / D.coups) ^ 1.5))
					force += bump(t - a, 0.20) / D.coups
				end
				blanc = 0.80 * sat(force) + 0.20 * lisse(T.eclat - 0.16, T.eclat - 0.08, t) -- elle blanchit, jamais dorée ; un reste de sa matière laisse lire les gravures, puis tout blanc à l'éclat
			end
			local fin = lisse(T.eclat - 0.26, T.eclat - 0.10, t) -- elle se tasse, puis plus rien ne bouge : 0,10 s de silence avant le choc
			local gx, gy = mel(1 + 0.20 * force, 1.12, fin), mel(1 - 0.02 * force, 0.80, fin)
			local tr = if reduced then 0 else 0.014 * fin * sin(t * 2 * PI * 13) * (1 - lisse(T.eclat - 0.15, T.eclat - 0.10, t))
			if not dedans and t > T.dehors + 0.22 then feu = 0.45 * force * lisse(T.dehors + 0.22, T.dehors + 0.5, t) + 0.55 * lisse(T.eclat - 0.50, T.eclat - 0.10, t) end
			local ou, ech = L * CF(0, y, 0) * ANG(0, lacet + tr, 0), V3(gx + tr, gy, gx - tr) * KP
			local fente = 0.05 * feu + 0.17 * feu * feu -- en part de la hauteur du corps : le couvercle cède peu à peu
			poserCaisse(ou, ech, ang + math.rad(7) * fin, min(1, blanc), fente * lmi.Y, feu)
			pression(ou, ech, fente * lmi.Y * ech.Y, feu, t)
		elseif t < T.casse and t < T.pose then
			-- elle reste là : le couvercle s'ouvre comme un coffre, claque, se rouvre ; elle reblanchit à chaque fois
			local angle, tasse, bl = couvercle(t)
			local tr = if reduced then 0 else 0.012 * sin(t * 2 * PI * 13) * lisse(T.cote, T.compte, t) * (1 - lisse(T.noir - 0.06, T.noir, t))
			local v = if t >= T.rev then lisse(T.rev - 0.02, T.rev + 0.04, t) else 0
			local ou, ech = L * ANG(0, LACET + tr, 0), V3(1 + 0.6 * tasse + 0.05 * v, 1 - tasse, 1 + 0.6 * tasse + 0.05 * v) * KP
			poserCaisse(ou, ech, angle, bl, 0, 0)
			pression(nil, nil, 0, 0, t)
		else
			poserCaisse(nil)
			pression(nil, nil, 0, 0, t)
		end
		eclater(t - T.casse)
		echarder(t - T.casse)
		if ECRASE then ecraser(t, k) end
		if souffle and not ECRASE and not souffle1 and t >= T.casse then -- des étincelles nettes, jamais de fumée
			souffle1 = true
			souffle({ "Traits", "Fines" }, V3(0, HC * 0.42, 0))
		end

		-- les ombres
		local j = s.slot
		for id, x in ombres do
			local on = j > 0 and q.slots[j].f.Id == id
			if not on then montrer(x, false) border(x, false, shot, fov) end
		end
		if j > 0 then
			local sl = q.slots[j]
			local x, a = sl.obj, t - sl.at
			-- elle sort de la caisse ouverte et reste au-dessus d'elle ; quand le couvercle claque, elle y rentre
			local et = q.etapes[sl.etape]
			local rentre = ease((t - et.f) / 0.06)
			local sort = if j == et.premier then 1 - (1 - sat(a / 0.13)) ^ 3 else 1
			local but = 2.85 * U * (if j == #q.slots then 1.12 else 0.92 + 0.10 * j / #q.slots)
			local e = min(but / x.h, 3.5 * U / x.l) * (1 - 0.30 * exp(-24 * a) + 0.14 * exp(-10 * a) * sin(18 * a)) * mel(1, 0.25, rentre) * mel(0.35, 1, sort)
			local yb = mel(BORD + 0.15 * U, BORD * 0.35, max(rentre, 1 - sort))
			if j == #q.slots then e *= PT end
			if PI__ > 0 and j == #q.slots and rangVu ~= PI__ then
				rangVu = PI__
				for _, b in x.bords do for _, p in b.parts do p[1].Color = PALIERS[PI__].c:Lerp(BLANC, 0.45) end end
			end
			montrer(x, true)
			poserObjet(x, L * CF(0, yb, 0) * ANG(0, AZ1 + 0.12 + 0.30 * a, 0), e)
			border(x, true, shot, fov, 1 + 1.1 * PF)
		end

		-- l'objet gagné
		local bond, c0 = 0, centre(k)
		if ECRASE and t >= T.rev then c0 = arriver(t, k)
		elseif t >= T.rev then
			local u = sat((gele(t) - T.rev) / D.saut)
			local vol = sat((u - 0.10) / 0.90) -- une amorce, il monte vite, il retombe
			local pres, sommet = if D.bande then 0.20 else 0.08, D.haut * h
			local hA, lA_ = if FAM then h * FAM.gabarit else h, if FAM and FAM.large then FAM.large * NAT.Y else sqrt(NAT.X ^ 2 + NAT.Z ^ 2) * (if FAM and FAM.elargi then FAM.elargi else 1) -- ce qu'il occupe en l'air
			if D.bande and not reduced then
				-- il bondit vers nous jusqu'à remplir 80 % de la hauteur, sans que le joueur bouge ; au plus haut, son sommet est devant la barre du haut
				local K0, dir = 2 * math.tan(math.rad(fov / 2)), vise - oeil
				local loin = sqrt((oeil.X - c0.X) ^ 2 + (oeil.Z - c0.Z) ^ 2)
				local vue = CFrame.lookAt(oeil, vise)
				local lui, moi_ = vue:PointToObjectSpace(c0), vue:PointToObjectSpace(PJ)
				local place = max(0.05, (moi_.X - 0.9) / max(1, -moi_.Z) - lui.X / max(1, -lui.Z)) -- jusqu'à la tête du joueur, jamais dessus
				local pres_ = max(hA / (0.80 * K0), 0.46 * h / NAT.Y * lA_ / place)
				pres = math.clamp((loin - pres_) / s.distance, 0, 0.46)
				loin -= pres * s.distance
				sommet = max(0.4, oeil.Y + loin * math.tan(math.atan2(dir.Y, sqrt(dir.X ^ 2 + dir.Z ^ 2)) + math.atan(0.42 * K0)) - hA)
			end
			local avance = sin(PI * vol) * pres * s.distance
			bond = (if reduced then 0.45 else 1) * sommet * 4 * vol * (1 - vol)
			local vers = V3(oeil.X, 0, oeil.Z) - c0
			c0 += V3(vers.X, 0, vers.Z).Unit * avance
			local pousse = 1 - 0.55 * exp(-26 * (t - T.rev)) -- il jaillit en grandissant, lisse
			local choc = 0
			for _, x in q.segs do if t >= x.t2 then choc += 0.05 * exp(-7 * (t - x.t2)) * sin(16 * (t - x.t2)) end end
			-- sous le blanc, c'est encore son ombre ; il prend ses couleurs quand le blanc commence à partir
			local acteur_ = objet
			local w = lisse(T.retour, T.retour + 0.60, t)
			k = mel(k, min(k, 2.6 / NAT.Y), w)
			c0 = c0:Lerp(ARRIVEE, w)
			bond += 1.1 * sin(PI * w)
			montrer(acteur_, true)
			if FAM then
				local bascule, lacet, roulis, saut, tasse = attitude(NOMF, u, t - T.pose)
				local az = versAz(AZ2, if TC < INF then azRue - 0.30 else azFin, if TC < INF then lisse(T.pose, TC, t) else lisse(T.pose, T.poids, t))
				local e = k * pousse * (1 + choc) * (1 + 0.28 * tasse) -- écrasé, il s'élargit un peu
				if NOMF == "Vehicule" and NAT.X > NAT.Z * 1.15 then bascule, roulis = 0, bascule end -- il est rangé de profil : c'est ce côté-là qui se lève
				local A = ANG(0, 0, roulis) * ANG(bascule, 0, 0)
				local enf = (FAM.enfonce or 0) * lisse(0.6, 1, u)
				local pivot = if FAM.enfonce then mel(0.5, FAM.enfonce, lisse(0.55, 1, u)) else 0 -- en l'air elle tourne sur son milieu, au sol sur sa pointe
				local flot = (FAM.flotte or 0) * lisse(0.3, 1, u)
				bond += saut * h + min(flot * h, 1.3 * lisse(0.3, 1, u)) -- un géant flotte juste au-dessus du sol
				poserObjet(acteur_, L * CF(c0 + V3(0, 0.03 + bond - enf * h, 0)) * ANG(0, az + (if NOMF == "Vehicule" and NAT.X <= NAT.Z * 1.15 then -0.55 else FAM.lacet) + lacet + FAM.tour * lisse(T.poids, T.poids + 0.6, t), 0) * CF(appuyer(A, acteur_.sz * e, FAM, pivot)) * A, e)
				if acteur_ == objet and objet.souples then
					tasser(objet, tasse, objet.e)
					if copieX then tasser(copieX, tasse, 1) end
				end
				if NOMF == "Arme" then planter(t - T.pose, c0, h) end
			else
				local penche = if reduced then 0 else -0.16 * sin(2 * PI * vol) * (1 - lisse(0.9, 1, u))
				poserObjet(acteur_, L * CF(c0 + V3(0, 0.03 + bond, 0)) * ANG(0, YAW - 0.9 * (1 - ease(u / 0.8)) + 0.05 * sin((t - T.pose) * 1.3) * lisse(T.pose, T.pose + 0.6, t) + 0.22 * max(0, t - T.poids) ^ 2 / (max(0, t - T.poids) + 0.6) + (if TC < INF then 0 else 0.75 * lisse(T.poids + 0.02, T.poids + 0.60, t)), 0) * ANG(penche, 0, 0), k * pousse * (1 + choc))
			end
		elseif t >= T.eclat then
			montrer(objet, "chaud") -- dessiné d'avance à 98 % de transparence : pas d'objet blanc à la première image
			poserObjet(objet, L * CF(0, 0.05, 0) * ANG(0, YAW, 0), premier * 0.5)
		end

		rappeler(t, shot)
		if false then matiere(t, shot, c0 + V3(0, bond + h * 0.5, 0), max(RAYON * k, h * 0.42)) end

		-- le joueur : pieds fixes
		if dedans then
			local u = ease((t - T.sol) / D.dedans / 0.62)
			agir(mel(0.20, 0.50, u), mel(-0.05, -0.34, u), mel(1.05, 1.75, u), 0.24, mel(0.55, 0.45, u))
		elseif t < T.eclat then
			local r = lisse(T.dehors + 0.10, T.eclat - 0.1, t)
			local v = D.dedans > 0 -- dehors, il reprend exactement la pose qu'il avait vu de l'intérieur, puis son buste recule
			local w = lisse(T.dehors, T.dehors + 0.45, t)
			agir(mel(if v then 0.50 else 0.26, 0.14, w) - 0.35 * r - 0.04 * force, mel(if v then -0.34 else -0.12, -0.05, w), mel(if v then 1.75 else 1.15, 0.45, r), mel(if v then 0.24 else 0.16, 0.34, r), mel(if v then 0.45 else 0.30, 0.95, r))
		elseif t < T.rev then
			local a = t - T.eclat
			local sur = exp(-3.6 * a) * min(1, a / 0.05)
			local PG = if PI__ > 0 then (PI__ - 1 + ease(PA / 0.14)) / #PALIERS * (1 - 0.35 * lisse(0.14, 0.36, PA)) else 0 -- à chaque rang, il se redresse et ses mains montent d'un cran
			local bas = BRAS_BAS * sur -- petite caisse : la caméra est plus près, ses bras restent sous son visage
			agir(-0.05 - 0.60 * sur - 0.10 * PG, 0.02 + 0.10 * sur + 0.05 * PG, mel(-0.12, 1.35, sur) - 0.55 * bas + 0.16 * PG, mel(0.10, 0.34, sur) + 0.20 * bas + 0.12 * PG, mel(0.12, 1.25, sur) - 0.45 * bas + 0.95 * PG) -- le souffle le rejette en arrière, il se protège des bras
		else
			local a = max(0, t - (if ECRASE then T.pose else T.rev))
			local regard = math.atan2(c0.Y + bond + h * 0.85 - TAILLE * 0.9, max(2, (c0 - PJ).Magnitude)) -- il suit l'objet des yeux
			local sur = exp(-2.4 * a) * min(1, a / 0.06)
			local grand = lisse(6, 24, h)
			local fin = bump(t - T.poids, 0.25)
			-- au poids, il se retourne vers nous sur place et lève les bras (petit objet : à peine)
			local fier = if q.kg >= 250 or D.saut >= 0.88 then 1 elseif D.bande then 0.75 else 0.35
			local face = versAz(math.atan2(-PJ.X, -PJ.Z), math.atan2(oeil.X - PJ.X, oeil.Z - PJ.Z), 1) - math.atan2(-PJ.X, -PJ.Z)
			local tourne = lisse(T.poids - 0.10, T.poids + 0.35, t) * (if TC < INF then 0.42 else 0.80) * fier -- devant un géant il garde la tête levée vers lui
			local peur = if ECRASE then sur else 0 -- le choc le fait reculer, bras levés devant lui
			agir(-0.06 - 0.14 * grand * (1 - tourne) - 0.12 * sur - 0.34 * peur, mel(math.clamp(regard, -0.3, 0.80), 0.10, if TC < INF then 0 else tourne), 0.04 - 0.35 * sur + 1.55 * peur + 2.6 * fier * fin, 0.12 + 0.55 * sur + 0.20 * fin, 0.18 + 0.35 * sur, face * tourne)
		end

		-- le magasin
		if boutique and t >= T.pesee then
			if t < T.poids + 0.1 then boutique.manger(monde2 * centre(k), RAYON * k) end
			boutique.casser(t)
		end

		-- les deux barres noires, à l'écran : elles entrent, le souffle de l'éclat les repousse, elles serrent l'image pendant que la cote grimpe,
		-- se ferment, s'ouvrent d'un coup sur l'objet qui passe devant celle du haut, et repartent quand il touche le sol
		local hB, bB = 0, 0
		if D.bande then
			if t < T.noir then
				hB = 0.075 * lisse(T.dehors, T.dehors + 0.4, t)
				bB = mel(hB, 0.17, lisse(T.eclat + 0.03, T.eclat + 0.20, t)) + 0.02 * lisse(T.cote, T.cote + 0.30, t) -- « 1 IN N » tient en entier dans celle du bas
				hB += (SERRE - 0.075) * lisse(T.cote, T.cote + 0.45, t)
				local a = t - T.eclat
				if a > 0 and not reduced then
					local pousse = 0.060 * exp(-9 * a) * (1 - exp(-70 * a))
					hB -= pousse
					bB -= pousse
				end
			elseif t < T.rev then
				hB, bB = SERRE, 0.19 -- le silence : rien ne bouge
			else
				local u = 1 - (1 - sat((t - T.rev - 0.02) / 0.18)) ^ 3
				if ECRASE then
					hB = mel(SERRE, 0.11, lisse(T.pose, T.pose + 0.10, t)) * (1 - lisse(T.pesee - 0.30, T.pesee, t))
					bB = mel(0.19, 0.09, lisse(T.pose, T.pose + 0.10, t)) * (1 - lisse(T.pesee - 0.30, T.pesee, t))
				else
				hB = mel(SERRE, HAUTE, u) * (1 - lisse(TB, TB + 0.16, t))
				bB = mel(0.19, BASSE, u) * (1 - lisse(T.pose - 0.22, T.pose, t))
				end -- « 1 IN N » revient dessous, après la pose
			end
		end
		if vitre then
			local fond = if t < T.rev + 0.045 then 0.01 else lisse(T.rev + 0.035, T.rev + 0.075, t) * (1 - (if FAM and FAM.enfonce then lisse(T.pose - 0.16, T.pose - 0.08, t) else lisse(TB + 0.17, TB + 0.27, t))) -- une arme se plante : la copie ignore le sol, elle s'efface avant qu'il cache la pointe. 0.01 sous le noir : déjà dessinée une fois, pas d'image longue à l'entrée
			if ECRASE then fond = if t < T.pose then 0.01 else max(0.01, lisse(T.pose + 0.14, T.pose + 0.18, t)) * (1 - lisse(T.pesee, T.pesee + 0.12, t)) end
			local on = t >= T.noir + 0.12 and fond > 0
			if vitre.Visible ~= on then vitre.Visible = on end
			if on then
				vitre.ImageTransparency = 1 - fond
				if objet.cf then
					local rel = objet.cf:ToObjectSpace(shot)
					oeilV.CFrame, oeilV.FieldOfView = rel - rel.Position + rel.Position / objet.e, fov
				end
			end
		end
		bandeH.Size, bandeB.Size = UDim2.fromScale(1, hB), UDim2.fromScale(1, bB)
		-- les bords de l'image : sombres avant chaque choc, grands ouverts au choc
		local noirci = 0
		if t < T.eclat then noirci = 0.72 * lisse(T.eclat - 0.55, T.eclat - 0.12, t)
		elseif t < T.rev then noirci = mel(0.26, 0.34, lisse(T.eclat + 0.10, T.eclat + 0.40, t)) + 0.30 * lisse(T.cote, T.compte, t)
		else noirci = mel(0.45, 0.22, lisse(T.pose + 0.10, T.pose + 0.60, t)) * lisse(T.rev, T.rev + 0.25, t) * (if TC < INF then 1 - lisse(TC - 0.25, TC, t) else 1) end
		if abs(noirci - vuNoirci) > 0.004 then
			vuNoirci = noirci
			for _, b in bords do b.BackgroundTransparency = 1 - noirci end
		end

		-- lumière
		-- la courbe : claire dehors, sombre pendant tout le défilé, presque noire, puis la révélation. `lum` multiplie l'image (les noirs restent noirs).
		local lum, bri, con, satu = 1, -0.08, 0, 0.04
		if t < T.eclat then
			-- la salle baisse un peu pendant que la caisse force, puis la lumière qui en sort la remonte juste avant l'éclat
			local ch = T.eclat - T.dehors
			lum = if dedans then 1 else 1 - 0.13 * lisse(T.dehors + 0.10, T.dehors + 0.55 * ch, t) * (1 - lisse(T.eclat - 0.42, T.eclat - 0.05, t))
			bri = if dedans then -0.08 else mel(-0.11, -0.05, lisse(T.eclat - 0.42, T.eclat - 0.02, t))
		elseif t < T.rev then
			local a = t - T.eclat
			local nuit = lisse(0.10, 0.50, a)
			lum = mel(1, view.nuit or 0.72, nuit) -- le seul réglage du noir du défilé
			-- le sol d'un magasin est déjà à 82 % du blanc : rien ne peut l'éclaircir sans brûler. La salle reste basse et contrastée, la lumière chaude et les étincelles ressortent dessus ; l'éclair dure deux images
			local choque = (if reduced then 0.4 else 1) * (1 - nuit)
			bri = -0.15 * choque + (if BLANCHIT then 0.10 * exp(-45 * a) else 0)
			con = 0.24 * choque
			satu = mel(0.04, 0.40, nuit) -- le décor garde ses couleurs dans la pénombre
			if #PALIERS > 0 and t >= T.ombre then
				local n = #PALIERS
				lum += -0.10 * lisse(T.ombre, T.ombre + 0.20, t) * (1 - PI__ / n) + 0.21 / n * (PI__ - 1 + sat(PA / 0.08)) * (if PI__ > 0 then 1 else 0) + 0.10 * PF
			else lum += 0.21 * lisse(T.cote, T.compte + 0.05, t) end
			lum += 0.05 * exp(-6 * max(0, t - T.compte)) * lisse(T.compte - 0.03, T.compte, t) -- la salle monte avec le compteur ; « 1 IN N » touche sa valeur
			lum *= mel(1, 0.72, lisse(T.noir, T.noir + 0.10, t))
		else
			local a = t - T.rev
			bri = mel(0, -0.11, lisse(0.06, 0.62, a))
			lum, satu = if D.bande then 1 else mel(0.55, 1, lisse(0, 0.10, a)), 0.08
			if ECRASE then -- une image très claire, un creux sombre, puis le jour revient
				local b = t - T.pose
				bri = if b >= 0 and b < 0.016 then 0.10 else mel(0, -0.04, lisse(0.30, 0.90, b))
				lum = if b < 0 then 0.88 elseif b < 0.016 then 1 else 0.52 + 0.48 * lisse(0.05, 0.55, b)
			end
		end
		grade.Brightness, grade.Contrast, grade.Saturation, grade.TintColor = bri, con, satu, Color3.new(lum, lum, lum)
		if PI__ > 0 then -- la salle entière prend la couleur du rang, puis la garde à peine
			local c = PALIERS[PI__].c
			local m = max(c.R, c.G, c.B)
			local w = (if reduced then 0.6 else 1) * mel(0.14, 0.52, PF) * (1 - lisse(T.noir - 0.03, T.noir + 0.05, t))
			grade.TintColor = Color3.new(lum * mel(1, c.R / m, w), lum * mel(1, c.G / m, w), lum * mel(1, c.B / m, w))
		end
		-- la salle seule s'assombrit (plaques devant les murs) : la caisse, le joueur et l'objet gardent leur lumière, le milieu ressort
		local soir = lisse(T.pose - 0.25, T.pose + 0.45, t)
		local nuitee = if t < T.eclat then 0.62 * lisse(T.eclat - 0.55, T.eclat - 0.12, t) elseif t < T.rev then 0.22 * (1 - lisse(T.eclat + 0.20, T.eclat + 0.70, t)) else 0.50 * (1 - lisse(T.pose, T.pose + 0.5, t))
		if #voiles > 0 and (soir > 0 or t > T.eclat - 0.56) then
			local z = rue:PointToObjectSpace(shot.Position).Z
			for _, x in voiles do
				-- jamais entre l'œil et l'objet ; quand le toit casse, plus de voile
				local f = FOND * (if x.haut and TC == INF then 1.25 else 1) * soir
				f = max(f * ombre_(t), nuitee)
				if t >= TC then f = 0 end -- ils disparaissent sous l'éclair du choc, avec le toit
				local tr = if x.rue and z > boutique.zf - 3 then 1 else 1 - f * x.f
				if tr ~= x.tr then x.tr = tr x.p.Transparency = tr end
			end
		end
		if t > TC then -- le ciel est bleu : l'image se réchauffe un peu, sous l'éclair, puis revient presque au neutre dans la rue
			grade.Brightness -= 0.05 * lisse(TC, TC + 0.5, t)
			local w = lisse(TC - 0.02, TC + 0.02, t) * mel(1, 0.35, lisse(TS + 0.3, TS + 1.1, t))
			local net = if reduced or view.flash == false then 0 else choc(t) -- sous l'éclair, aucune teinte : il sort du même blanc que celui de la révélation
			w *= 1 - net
			grade.Brightness = mel(grade.Brightness, 0.05, net)
			grade.TintColor = Color3.new(lum, lum * (1 - 0.08 * w), lum * (1 - 0.18 * w))
		end
		if dedans then
			lampe(aA, lA, avantC * (PI_ * 0.18) + V3(0, BORD * 0.75, 0), hex("FFE2B0"):Lerp(OR, 0.25), 0.75 * lisse(0.1, 0.6, (t - T.sol) / D.dedans), 6.5 * U) -- la lueur de l'objet, sur ses mains et son visage
			lF.Brightness = 0
		elseif t < T.eclat then
			lampe(aA, lA, V3(0, HC * 1.4, 0) + avantC * PC * 0.8, hex("FFF6E2"), 0.22 * force + 0.22 * feu, (9 + 7 * feu) * U)
			lF.Brightness = 0
		elseif t < T.rev then
			local c = if j > 0 then teinte(q.slots[j].f.Rarity) else OR
			local a = if j > 0 then t - q.slots[j].at else 0
			if #PALIERS > 0 and t >= T.ombre then
				if PI__ > 0 then c, a = PALIERS[PI__].c, PA else c = hex("8FA6C8") end -- avant le premier rang : une salle froide, qui retient son souffle
			end
			local e = exp(-4.5 * (t - T.eclat)) -- le feu sort de la caisse, couleur de la rareté : elle dore l'intérieur des morceaux, le joueur et le sol
			if e > 0.06 and not reduced then lampe(aA, lA, V3(0, HC * 0.5, 0), hex("FFB45A"):Lerp(OR, 0.6), 0.22 + 2.4 * e ^ 1.4, 13 * U)
			else lampe(aA, lA, V3(0, 5, 0) - avantC * 5, c, (0.26 + 0.22 * exp(-9 * a) + 0.85 * PF) * (1 - lisse(T.noir, T.noir + 0.1, t)), 26) end
			-- une lueur courte reste à l'endroit où l'objet va naître : le regard ne perd jamais le centre ; puis elle glisse vers le visage du joueur
			local b = t - T.eclat
			local w = lisse(0.40, 0.80, b)
			lampe(aF, lF, (V3(0, 1.8, 0) - avantC * RECULE * 0.6):Lerp(PJ + V3(0, 3.5, 0) - avantC * 2.2, w), hex("FFC052"):Lerp(c, w), mel(if reduced then 0.3 else 1.0 * exp(-2.4 * b), 0.12, w), 9)
		else
			local a = t - T.rev
			local vers = (V3(oeil.X, 0, oeil.Z) - c0).Unit
			if TC < INF then platrer(t, c0, oeil, k) end
			lampe(aA, lA, c0 + vers * (RAYON * k + 4) + V3(0, h * 0.9 + 2, 0), hex("FFF4DC"), 0.08 + 0.16 * exp(-4 * a) + (if TC < INF and t > TC then 0 else 0.15 * lisse(T.pose, T.pose + 0.4, t)), min(34, 14 + 1.2 * h))
			lampe(aF, lF, c0:Lerp(PJ, 0.45) - vers * 0.8 + V3(0, h * 0.75 + 0.6, 0), OR:Lerp(hex("FFF4DC"), 0.45), 0.12 + 2.8 * exp(-2.4 * a), min(48, 28 + 1.2 * h)) -- entre l'objet et le joueur : elle dore le joueur, le sol et les murs
		end
		local eclair = 0 -- un éclair court à la révélation, un écran blanc quand le toit casse ; view.flash = false (ou le mode réduit) les retire
		if not reduced and view.flash ~= false and D.bande then
			if ECRASE then eclair = if t >= T.pose and t < T.pose + 0.016 then 0.50 else 0 elseif t >= T.rev then eclair = 0.42 * (1 - lisse(T.rev + 0.02, T.rev + 0.09, t)) end -- deux ou trois images, entre les barres seulement : le joueur et la salle se lisent dessous
			if TC < INF then eclair = max(eclair, 0.94 * choc(t)) end -- la lumière du ciel arrive en une image : elle change dessous
		end
		local etage = if t < TC - 0.04 then 0 else 3 -- à la révélation, l'éclair reste sous les barres : elles gardent leur noir. Quand le toit casse, il les couvre
		if flash.ZIndex ~= etage then flash.ZIndex = etage end
		flash.BackgroundTransparency = 1 - eclair
		if eclat_ then
			local a, b = t - T.eclat, t - T.rev
			local v = if reduced then 0 elseif b >= 0 then (if ECRASE then 0 else 0.9 * exp(-3.5 * b)) elseif a >= 0 then 0 else 0.55 * lisse(T.eclat - 0.5, T.eclat - 0.1, t)
			local w = if b >= 0 and t < TC then mel(0.12, 0.60, 1 - lisse(T.pose + 0.10, T.pose + 0.90, t)) elseif b < 0 then 0.35 * lisse(T.cote, T.compte, t) else 0 -- la salle floue dès que la cote grimpe, au plus fort à la sortie
			if eclat_.Enabled ~= (v > 0.02) then eclat_.Enabled = v > 0.02 end
			if v > 0.02 then eclat_.Intensity = v end
			if flou.Enabled ~= (w > 0.01) then flou.Enabled = w > 0.01 end
			if w > 0.01 then flou.FarIntensity, flou.FocusDistance, flou.InFocusRadius = w, s.distance, 3 + RAYON * k * 1.5 end
		end

		-- textes : dans le tiers haut et le tiers bas, jamais sur l'objet
		local TN = if FAM then T.pose + FAM.nom + (if FAM.flotte and q.kg >= 250 then 0.40 else 0) elseif ECRASE then T.pose + 0.34 elseif D.bande then TB + 0.14 else T.nom -- le nom en grand : quand la barre qui le portait est partie
		if D.bande then -- pendant la sortie : le nom et la rareté sur la barre du haut, de part et d'autre de l'objet, qui passe devant eux aussi
			local on = not ECRASE and t >= T.rev + 0.22 and t < TB + 0.16
			local g = 0.8 + 0.2 * bump(t - T.rev - 0.22, 0.20)
			ecrire(nomG, if on then win.DisplayName:upper() else nil, hB - HAUTE / 2, 0.078 * g, PAL, 0.174, 0.205) -- 61 px du bord : jamais sous l'encoche
			ecrire(nomD, if on then rar:upper() else nil, hB - HAUTE / 2, 0.078 * g, PAL, 0.826, 0.205)
		end
		if t >= T.cote and t < min(T.rev, T.casse) then
			-- « 1 IN N » grimpe et prend la couleur de chaque rareté franchie ; à la valeur, la rareté claque en haut
			local u = sat((t - T.cote) / (T.compte - T.cote))
			local n = compteur(t)
			local pal = q.slots[1].f.Rarity
			for _, x in q.slots do if n >= montre(x.n) then pal = x.f.Rarity end end
			if #PALIERS > 0 and not SOUS then pal = if PI__ > 0 then PALIERS[PI__].r else "Cote" end
			if SOUS and u < 1 and pal == rar then pal = SOUS end
			local c = max(0, t - T.compte)
			local claque = if u >= 1 then 0.06 * exp(-9 * c) else 0.07 * PF -- au plus fort, il reste 8 px au-dessus et au-dessous
			ecrire(cote, ecrit(n):upper(), mel(0.915, 0.898, lisse(T.cote, T.cote + 0.30, t)), (if u >= 1 then mel(0.112, 0.1245, lisse(0, 0.07, c)) else mel(0.089, 0.112, lisse(0, 1, u))) * (1 + claque), pal)
			if SOUS and u < 1 then
				ecrire(titre, SOUS:upper(), SERRE / 2 + 0.002, 0.058 * (0.85 + 0.15 * lisse(T.cote, T.cote + 0.12, t)), SOUS)
			else
				ecrire(titre, if u >= 1 then rar:upper() else nil, SERRE / 2 + 0.002, 0.074 * (0.7 + 0.3 * bump(c, 0.20)) * (if SOUS and SOUS ~= rar then 1 + 0.12 * exp(-9 * c) else 1), PAL)
			end
			ecrire(sous, nil)
		elseif j > 0 and j < #q.slots and t < T.ombre then
			local sl = q.slots[j]
			local g = 1 + 0.16 * exp(-11 * (t - sl.at))
			ecrire(titre, sl.f.Rarity:upper(), 0.118, 0.078 * g, sl.f.Rarity)
			ecrire(sous, nil)
			ecrire(cote, if t >= T.eclat + 0.20 then ecrit(compteur(t)):upper() else nil, 0.915, 0.066, "Cote")
		elseif t >= T.ombre and t < T.cote then -- la dernière ombre, sans sa rareté : le compteur roule encore
			ecrire(titre, nil)
			ecrire(sous, nil)
			ecrire(cote, ecrit(compteur(t)):upper(), 0.915, mel(0.066, 0.089, lisse(T.ombre, T.cote, t)), "Cote")
		elseif t >= T.rev + 0.10 then
			local n0 = win.Odds
			local n = if t >= T.poids then q.odds else min(q.odds, floor(n0 + (q.odds - n0) * s.progress))
			if n0 >= q.odds then n = q.odds end
			local parti = t >= T.retour -- il revient au joueur : les textes s'en vont, rien sur lui
			if parti then ecrire(titre, nil) ecrire(sous, nil) ecrire(cote, nil) else
			local mut = if t >= T.titre and t < T.rappel and view.mutationLabel then view.mutationLabel(q.mut) else nil
			if mut and mut ~= "" then
				ecrire(titre, mut:upper() .. "!", 0.104, 0.108 * (0.75 + 0.25 * bump(t - T.titre, 0.22)), palPoids(q.kg))
			elseif t >= TN then
				local depuis = if t >= T.rappel and T.rappel > T.titre then T.rappel else TN
				ecrire(titre, win.DisplayName:upper(), 0.100, 0.092 * (0.80 + 0.20 * bump(t - depuis, 0.22)), PAL)
			else
				ecrire(titre, nil)
			end
			local dernierChoc = 0
			for _, x in q.segs do if t >= x.t2 then dernierChoc = x.t2 end end
			local g = 1 + (if dernierChoc > 0 then 0.20 * exp(-9 * (t - dernierChoc)) else 0)
			local TK = if ECRASE then T.pesee - 0.10 elseif FAM then T.pose + 0.10 else T.pose - 0.02 -- au choc, rien ne le touche ; son poids tombe juste après
			ecrire(sous, if t >= TK then view.formatWeight(max(s.shownMass, min(1, q.kg))) else nil, 0.872, 0.074 * g * (0.7 + 0.3 * bump(t - TK, 0.22)), palPoids(s.shownMass))
			if t < T.pose - 0.22 then ecrire(cote, nil) -- l'objet passe aussi devant la barre du bas : aucun texte sur lui
			else ecrire(cote, if t >= TK + 0.08 then view.formatOdds(n):upper() else nil, 0.951, 0.044 * (0.7 + 0.3 * bump(t - TK - 0.08, 0.20)), "Cote") end
			end
		else
			ecrire(titre, nil) ecrire(sous, nil) ecrire(cote, nil)
		end
	end
	local function cue(name, gain, at, t)
		if view.onCue then view.onCue(name, gain, at, t) end
	end
	view.film = { T = T, D = D, TC = TC, TS = TS, boutique = boutique, joueur = moi, objet = objet, grade = grade, vitre = vitre, TB = TB, suivante = suivante, refus = refus, paliers = PALIERS } -- lecture seule, pour le lanceur
	return paint, cue
end

local function play(view,result,reduced): Session
 local q=preparer(result)
 local score=reperes(q,view.arcade)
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
    paint,cue=construire(view,q,reduced,own)
   end
   if view.onPlan and q.plan then view.onPlan(q.plan) end
  end
  if closed then return true end
  local t=math.min(elapsed,q.len)
  local sample=etat(q,t,reduced)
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
return table.freeze({play=play,timeline=chronologie,pick=pick,prime=prime,capture=capture})
