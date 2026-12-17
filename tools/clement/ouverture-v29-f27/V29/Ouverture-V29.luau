-- V29 prototype / DEV Play Client only. Three fixtures, no grant or remote.
local Run=game:GetService("RunService")
assert(Run:IsStudio() and Run:IsClient() and game.PlaceId==131580149465482)
local R=game.ReplicatedStorage
local S,A=R.Shared,R.Assets
local I,W,O,M=require(S.Config.Items),require(S.ItemWeight),require(S.ItemOdds),require(S.Config.Mutations)
-- Match CarryService.scaleVisual and DisplayService.SizeScale without importing server code on the client.
local WC=require(S.Config.Weight)
local DS=require(S.Config.DisplaySize)
local sizes={}
local medians={}
local function extent(template)
 if not template then return 0 end
 if template:IsA("BasePart") then return template.Transparency<1 and math.max(template.Size.X,template.Size.Y,template.Size.Z) or 0 end
 if not template:IsA("Model") then return 0 end
 local origin=template:GetPivot()
 local low,high=Vector3.one*1e9,-Vector3.one*1e9
 for _,part in template:GetDescendants() do
  if part:IsA("BasePart") and part.Transparency<1 then
   local h=part.Size*.5
   for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
    local pos=origin:PointToObjectSpace(part.CFrame*(h*Vector3.new(x,y,z)))
    low=low:Min(pos) high=high:Max(pos)
   end end end
  end
 end
 local side=high-low
 return math.max(0,side.X,side.Y,side.Z)
end
local function factor(def)
 if not DS.Everywhere then return nil end
 if medians[def.Rarity]==nil then
  local list={}
  for _,item in I.ById do
   if item.Rarity==def.Rarity then
    local n=extent(A.Items:FindFirstChild(item.Asset,true))
    sizes[item.Id]=n
    if n>0 then table.insert(list,n) end
   end
  end
  medians[def.Rarity]=DS.Median(list) or 0
 end
 return DS.BaseFactor(def.Rarity,sizes[def.Id],medians[def.Rarity])
end
local function itemScale(def,kg,mut)
 local weight=W.Effective(math.max(WC.Min,kg),mut and mut.Size)
 local ratio=M.Scale(mut,weight,if WC.HugeSize then WC.CarryMaxScale else nil)
 local base=factor(def)
 if base then ratio=math.max(ratio,base*DS.GrowthFor(def.Rarity,weight)) else ratio=math.min(ratio,WC.CarryMaxScale) end
 return math.abs(ratio-1)<.001 and 1 or ratio
end

local p=game.Players.LocalPlayer
local gui=p.PlayerGui
assert(not gui:FindFirstChild("Audit29"))
local cam=workspace.CurrentCamera
local V,C,U,hex=Vector3.new,CFrame.new,UDim2.fromScale,Color3.fromHex
local pi,sin,cos,exp=math.pi,math.sin,math.cos,math.exp
local function sat(x) return math.clamp(x,0,1) end
local function ease(x) x=sat(x) return x*x*(3-2*x) end
local function pop(x) return 1-exp(-8*math.max(0,x))*cos(12*math.max(0,x)) end
local function mk(k,parent,props)
 local o=Instance.new(k)
 for a,v in props do o[a]=v end
 o.Parent=parent return o
end
local center=Vector2.new(.5,.5)
local function prepare(shelf,id,kg,ground)
 local zone=assert(shelf:GetAttribute("Zone"))
 local win=assert(I.ById[id])
 assert(win.Zone==zone and W.IsValidKg(kg))
 local big=kg>=10
 local pool={}
 for _,f in I.List do
  if f.Zone==zone and f.DrawWeight>0 and not f.Exclusive and not f.OutOfDraw and not f.TutorialOnly then
   local odds=O.OneIn(f.Id,nil)
   if odds and A.Items:FindFirstChild(f.Asset,true) then table.insert(pool,{f=f,n=odds}) end
  end
 end
 table.sort(pool,function(a,b) if a.n==b.n then return a.f.Id<b.f.Id end return a.n<b.n end)
 local last
 for j,u in pool do if u.f.Id==id then last=j end end
 assert(last,"Winning item not in zone pool")
 local slots={}
 local count=math.min(big and 9 or 5,last)
 for i=1,count do slots[i]=pool[count==1 and last or 1+math.floor((last-1)*(i-1)/(count-1)+.5)] end
 local size=W.SizeMutationFor(kg)
 local mut=M.Sanitize({Size=size})
 local finalOdds=assert(O.OneIn(id,mut))
 local reveal=if last==1 then .38 else (big and 2.64 or 1.49)
 local length=reveal+(if kg>=10000 then 11.76 elseif kg>100 then 5.96 elseif kg>10 then 3.41 elseif kg==10 then 2.11 else 1.36)
 local start=big and .68 or .42
 for j,u in slots do
  local h=(j-1)/count
  u.at=start+(reveal-start)*(.55*h+.45*h*h*h)
 end
 return {box=shelf,ground=ground,win=win,kg=kg,big=big,slots=slots,odds=finalOdds,mut=mut,r=reveal,len=length,start=start}
end
p:SetAttribute('Audit29Report',nil)
local folder=workspace.Map.Zone_2.Navires.ENV_Z2_Navire_Maillages
local store=folder.STORE_Z2_NavireSud
local function sample(rarity)
 for _,b in store.ShelfBoxes:GetChildren() do if b:GetAttribute("BoxRarity")==rarity and b:FindFirstChild("Lid") then return b end end
 return assert(A.Boxes:FindFirstChild("BOX_Z2_"..rarity),"Missing Z2 crate")
end
local origin=V(237,.56,-88)
local cases={prepare(sample("Common"),"Z2_TonneauDeRhum",1.6,origin),prepare(sample("Rare"),"Z2_Kraken",500,origin),prepare(sample("Rare"),"Z2_Kraken",10000,origin)}
local selection=p:GetAttribute('Audit29Only')
if selection and cases[selection] then cases={cases[selection]} end
local oldCam,oldF,oldType=cam.CFrame,cam.FieldOfView,cam.CameraType
local root=mk("Folder",workspace,{Name="Audit29Scene"})
local screen=mk("ScreenGui",gui,{Name="Audit29",IgnoreGuiInset=true,DisplayOrder=9900,ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Global})
local function frame(z,c)
 return mk("Frame",screen,{AnchorPoint=center,Size=U(1,1),Position=U(.5,.5),BorderSizePixel=0,BackgroundColor3=hex(c),ZIndex=z})
end
local colors=require(S.Config.Unbox).RevealVfx.WeightColors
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
 local m=src:Clone() clean(m,black)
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
local function build(q)
 q.crate=actor(q.box,false)
 local m=q.crate.m
 q.hinge=m:GetPivot():ToObjectSpace(m.Lid:GetPivot())
 q.tint={}
 for _,v in m:GetDescendants() do if v:IsA("BasePart") then table.insert(q.tint,{v,v.Color}) end end
 for _,u in q.slots do u.obj=actor(A.Items:FindFirstChild(u.f.Asset,true),true) end
 factor(q.win)
 q.gain=actor(A.Items:FindFirstChild(q.win.Asset,true),false)
end
local cueSheets={
 Commun={{0.015,"Unlock",0.56},{0.323,"Lid",0.48},{0.42,"Roll0",0.31},{0.57465,"Roll1",0.3475},{0.77444,"Roll2",0.385},{1.06451,"Roll3",0.4225},{1.49,"Prize",0.7}},
 Huge={{0.015,"Unlock",0.56},{0.583,"Lid",0.48},{0.68,"Roll0",0.31},{0.80099,"Roll1",0.32666666666666666},{0.92923,"Roll2",0.3433333333333333},{1.072,"Roll3",0.36},{1.23654,"Roll4",0.37666666666666665},{1.43012,"Roll5",0.3933333333333333},{1.66,"Roll6",0.41},{1.93343,"Roll7",0.42666666666666664},{2.25768,"Roll8",0.44333333333333336},{2.64,"Prize",0.7},{2.8,"Rise10",0.245},{3.66,"Hit10",0.48},{3.97,"Rise100",0.284},{4.96,"Hit100",0.57},{5.38,"Rise500",0.36},{7.12,"Final500",0.72}},
 Colossal={{0.015,"Unlock",0.56},{0.583,"Lid",0.48},{0.68,"Roll0",0.31},{0.80099,"Roll1",0.32666666666666666},{0.92923,"Roll2",0.3433333333333333},{1.072,"Roll3",0.36},{1.23654,"Roll4",0.37666666666666665},{1.43012,"Roll5",0.3933333333333333},{1.66,"Roll6",0.41},{1.93343,"Roll7",0.42666666666666664},{2.25768,"Roll8",0.44333333333333336},{2.64,"Prize",0.7},{2.8,"Rise10",0.245},{3.66,"Hit10",0.48},{3.97,"Rise100",0.284},{4.96,"Hit100",0.57},{5.38,"Rise500",0.36},{7.12,"Hit500",0.72},{7.64,"Rise1000",0.33},{8.85,"Hit1000",0.68},{9.2,"Rise5000",0.365},{10.47,"Hit5000",0.77},{10.97,"Rise10000",0.415},{12.65,"Final10000",0.945}},
}
local kit=A.Sounds:FindFirstChild("Opening29")
local function loadCues(q)
 local track=if q.kg==10000 then "Colossal" elseif q.kg==500 then "Huge" else "Commun"
 q.audio={}
 if not kit then return end
 for _,cue in cueSheets[track] do
  local src=kit:FindFirstChild(cue[2])
  if src and src:IsA("Sound") and src.SoundId~="" then
   local copy=src:Clone()
   copy.Volume=cue[3] copy.Looped=false copy.Parent=root
   table.insert(q.audio,{cue[1],copy})
  end
 end
end
local air=game.Lighting:FindFirstChildOfClass("Atmosphere")
local density=air and air.Density
local haze=air and air.Haze
local mask=require(p.PlayerScripts.Client.Controllers.UI.HudMask)
local glints={}
local coneFolder=workspace:FindFirstChild('GuardLightCones')
local muted,hidden,worldText={},{},{}
local extra={}
local occluded={}
local function conceal(v)
 if v:IsA('BasePart') and occluded[v]==nil then occluded[v]=v.LocalTransparencyModifier v.LocalTransparencyModifier=1 end
end
local report={}
local function play(q)
 local big,r,start=q.big,q.r,q.start
 local bg=frame(1,"110D30")
 local maxError=0
 local readings={}
 local seen={}
 local flash=frame(10,"FFFADF")
 local top,bot=frame(15,"090611"),frame(15,"090611")
 local name,rar,kg,odds=label(12),label(12),label(12),label(12)
 local cf=cam.ViewportSize
 local aspect=cf.X/cf.Y
 local box=q.crate
 local win=q.gain
 local origin=q.ground
 local facing=CFrame.Angles(0,math.rad(173),0)
 local act
 local tint=big and "73E9FF" or "FFF2C2"
 local dof=mk("DepthOfFieldEffect",cam,{FarIntensity=.78,NearIntensity=0,InFocusRadius=3})
 table.insert(extra,dof)
 local light=mk("PointLight",box.m.Body,{Brightness=0,Color=hex("FFF8C6"),Range=12})
 local last=-1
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
 -- Hold each reached decade. The displayed mass never anticipates a stop.
 local steps=big and {{.16,1.02,0,10},{1.33,2.32,10,100},{2.74,4.48,100,if q.kg>=10000 then 500 else q.kg}} or {{.06,.30,0,q.kg}}
 if q.kg>=10000 then
  table.insert(steps,{5,6.21,500,1000})
  table.insert(steps,{6.56,7.83,1000,5000})
  table.insert(steps,{8.33,10.01,5000,q.kg})
 end
 if big and q.kg<=100 then table.remove(steps) steps[2][4]=q.kg end
 if q.kg==10 then table.remove(steps) end
 local peak,occ=0,0

 local vignette=frame(2,"140922")
 vignette.Position=U(.5,.83) vignette.Size=U(1,.34)
 mk("UIGradient",vignette,{Rotation=-90,Transparency=NumberSequence.new(.24,1)})
 local cuts={}
 for _,v in folder:GetDescendants() do
  if v:IsA("Decal") and v.Name=="FX_WindowGlints" then glints[v]=glints[v] or v.Transparency v.Transparency=1 end
 end
 local function addCut(v,d)
  if v:IsA("BasePart") and v.Transparency<1 and v.Position.Y>1 then
   occluded[v]=occluded[v] or v.LocalTransparencyModifier
   table.insert(cuts,{v,d})
  end
 end
 for _,v in store:GetDescendants() do
  if v:IsA("BasePart") then
   if v.Position.Z>-69 or v.Name:find("ENV_Z2") then addCut(v,15)
   elseif v.Position.Y>12 or v.Name:find("Lanterne") or v.Name:find("LampeColis") then addCut(v,25) end
  end
 end
 if q.kg>=10000 then for _,v in folder.STORE_Z2_NavireNord:GetDescendants() do addCut(v,103) end end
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
 table.insert(extra,grade)
 local prev=-1
 local nextCue=1
 local t0=os.clock()
 local frames=0
 while last<q.len do
  if last>=0 then Run.RenderStepped:Wait() end
  if coneFolder then for _,v in coneFolder:GetDescendants() do conceal(v) end end
  for v in hidden do if v.Parent then v.Enabled=false end end
  for v in worldText do if v.Parent and v.Enabled then v.Enabled=false end end
  local t=math.min(os.clock()-t0,q.len)
  while q.audio[nextCue] and q.audio[nextCue][1]<=t do
   q.audio[nextCue][2]:Play() nextCue+=1
  end
  frames+=1
  local age=t-r
  local b=t/start
  local open=ease((b-.33)/.49)
  local band=.024*ease(t/.12)*(1-ease((t-q.len+.15)/.15))
  top.Size=U(1,band) bot.Size=top.Size top.Position=U(.5,band*.5) bot.Position=U(.5,1-band*.5)
  local target=origin+V(0,1.22+.45*open,0)
  local distance=7.1
  local j=0
  local a=0
  for i,u in q.slots do if t>=u.at then j=i a=t-u.at end end



  local mass,progress,stage,phase,tension=0,0,0,age,0
  for i,s in steps do
   if age>=s[1] then
    local f=sat((age-s[1])/(s[2]-s[1]))
    local u=ease(f)
    mass=s[3]+(s[4]-s[3])*u
    progress=(i-1+u)/#steps
    if age<s[2] then tension=ease((f-.52)/.48) end
    if age>=s[2] then stage=i phase=age-s[2] end

   end
  end
  local beat=if stage>0 then exp(-phase*9)*sin(phase*26) else 0
  local slam=if stage>0 and big then exp(-phase*11) else 0
  local swing=.12*beat+.05*tension
  local shownMass=math.floor(mass*10)/10
  if stage>0 and mass==steps[stage][4] then shownMass=mass end
  if shownMass>=100 then shownMass=math.floor(shownMass) end
  local real=itemScale(q.win,mass,q.mut)
  local k=real
  local h=win.sz.Y*k

  local decade=progress*#steps
  local theta=.24*cos(t*.81)
  local axis=V(sin(theta),.19+.08*ease(t/start),cos(theta)).Unit
  distance=distance+.32*open-1.35*ease(t/start)+.5*ease((t-start)/1.1)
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
  local eye=target+axis*distance
  peak=math.max(peak,distance)
  if win.m:IsDescendantOf(workspace) then occ+=1 end
  local shake=if t>r then .018*exp(-age*15) else .009*exp(-math.abs(t-start)*18)
  cam.CameraType=Enum.CameraType.Scriptable
  cam.FieldOfView=fov
  cam.CFrame=CFrame.lookAt(eye,target)*CFrame.Angles(0,0,(shake+.012*slam+.003*tension)*sin(t*93))
  dof.FocusDistance=distance dof.InFocusRadius=math.max(3,span*.7)
  local new

  if t<start and t<r then
   new=box.m
   local s=math.min(1,distance/6.4)*(1-.075*sin(pi*sat(b/.42))+.21*open)
   local ang=CFrame.Angles(0,.47, .06*sin(t*60)*(1-open))*facing
   box:set(origin+V(0,box.sz.Y*s*.5,0),s,ang)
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
   o:set(target,sk,CFrame.Angles(0,theta+.37*exp(-a*16)-.13,0)*facing)
   put(rar,u.f.Rarity:upper(),.154,.071,tint)
   put(odds,O.Format(u.n):upper(),.831,.068,"FFFFFF")
  else
   new=win.m
   win:set(centre,k,CFrame.Angles(0,.125-.62*exp(-age*10)+.035*sin(age*2.7),.045*sin(age*14)*exp(-age*4))*facing)
   local absolute=win.m:GetScale()
   maxError=math.max(maxError,math.abs(absolute-win.native*real))
   if (shownMass==10 or shownMass==100 or shownMass==500 or shownMass==1000 or shownMass==5000 or shownMass==q.kg) and not seen[shownMass] then
    seen[shownMass]=true
    table.insert(readings,{shownMass,absolute,win.m:GetExtentsSize().X})
   end
   local punch=.75+.25*pop(age/.24)
   put(name,q.win.DisplayName,.082,.061*punch,"FFFFFF")
   put(rar,q.win.Rarity:upper()..((age>=steps[#steps][2] and M.Label(q.mut)) and ("  •  "..M.Label(q.mut)) or ""),.143,.048*punch,tint)
   put(kg,if shownMass==0 then "0 kg" else W.Format(shownMass),.861,.068*(1+swing),shownMass)
   local n=q.slots[#q.slots].n
   local shown=if stage==#steps then q.odds else math.min(q.odds-1,math.floor(n+(q.odds-n)*progress))
   if n>=q.odds then shown=q.odds end
   put(odds,O.Format(shown):upper(),.925,.05,"FFFFFF")
  end
  if act~=new then if act then act.Parent=nil end new.Parent=root act=new end
  local wave=t-start
  local impact=math.max(1-math.abs(wave)/.115,1-math.abs(age)/.094,0)
  flash.BackgroundTransparency=1-math.max(.76*impact^2,.29*slam)
  bg.BackgroundTransparency=1-(.02+.11*ease(wave/.15)*(1-ease(age/.24))+.24*tension)
  for _,e in edges do e.BackgroundTransparency=.24+.39*ease(age/.37) end
  local dt=if big and stage>0 then phase else age
  local finalWave=stage==6 and 1 or 0
  local impactPower=if stage>0 then exp(-phase*3.4) else 0
  local charge=tension*(1-slam)
  grade.Brightness=-.04*power-.115*charge+.065*slam
  grade.Contrast=.04+.08*charge
  glow.Position=centre+V(0,h*.4,width*.65)
  key.Brightness=if age>=0 then (if big then .25 else 1.2)+.64*impactPower+.22*charge else (if t>=start then 1.15 else 0)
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
   v.CFrame=C(centre+V(x,y,-.09)*span)*CFrame.Angles(a,0,side*(.785+a))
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
   local pos=centre+V(x,y,z)*span
   local scale=if fan then .016+.009*extraPower+.014*finalWave else .018+.012*sin(i*7)^2
   local len=if fan then (.32+.07*extraPower+.30*finalWave)*strength else scale*1.65
   v.Size=V(scale,len,scale*.54)*span
   v.CFrame=C(pos)*CFrame.Angles(if fan then 0 else j+f*7,0,if fan then side*(angle-pi*.5) else j+f*10)
   v.Color=hex(if (j+stage)%3==0 then "FFF6B7" elseif stage>=4 or j%3==0 then "42EBD2" else "FFB646")
   v.Transparency=1-strength*(if fan then .62 else .94)
  end
  last=t
 end
 table.insert(report,{q.win.Id,q.len,frames,q.odds,peak,occ,readings,maxError})
 dof:Destroy()
 grade:Destroy() burst:Destroy() for _,pair in cuts do pair[1].LocalTransparencyModifier=occluded[pair[1]] end
 for _,v in screen:GetChildren() do v:Destroy() end
 box.m:Destroy() win.m:Destroy()
 for _,u in q.slots do u.obj.m:Destroy() end
end
local function session()
 for _,q in cases do build(q) loadCues(q) end
 local preload=root:GetChildren()
 for _,q in cases do
  for _,u in q.slots do table.insert(preload,u.obj.m) end
  table.insert(preload,q.crate.m) table.insert(preload,q.gain.m)
 end
 game:GetService("ContentProvider"):PreloadAsync(preload)
 for i,m in preload do if m:IsA("Model") then
   m.Parent=root
   m:PivotTo(cam.CFrame*C((i%5-2)*1.5,0,-12))
   for _,v in m:GetDescendants() do if v:IsA("BasePart") then v.LocalTransparencyModifier=.999 end end
 end end
 task.wait(.53)
 for _,m in preload do if m:IsA("Model") then
  m.Parent=nil for _,v in m:GetDescendants() do if v:IsA("BasePart") then v.LocalTransparencyModifier=0 end end
 end end
 mask.Push("Audit29",{KeepScreens={}})
 for _,base in {gui,workspace} do
  for _,v in base:GetDescendants() do
   if v:IsA("Beam") and v.Name:find("GuardLightCone") and v.Enabled then hidden[v]=true end
   if v:IsA("Humanoid") and base==workspace then for _,part in v.Parent:GetDescendants() do conceal(part) end end
   if v:IsA("BillboardGui") or v:IsA("SurfaceGui") then
    worldText[v]=v.Enabled
    v.Enabled=false
   end
  end
 end
 for _,v in game.SoundService:GetDescendants() do if v:IsA("Sound") and v.Name:match("^MUS_") then muted[v]=v.Volume v.Volume=0 end end
 for _,q in cases do play(q) end
end
task.spawn(function()
 local ok,e=xpcall(session,debug.traceback)
 cam.CameraType=oldType
 if air then air.Density=density air.Haze=haze end cam.CFrame=oldCam cam.FieldOfView=oldF
 for v,alpha in glints do if v.Parent then v.Transparency=alpha end end
 for v in muted do if v.Parent then v.Volume=muted[v] end end
 mask.Pop("Audit29")
 for v,was in occluded do v.LocalTransparencyModifier=was end
 for v,was in worldText do if v.Parent then v.Enabled=was end end
 for v in hidden do if v.Parent then v.Enabled=true end end
 for _,v in extra do v:Destroy() end
 root:Destroy() screen:Destroy()
 p:SetAttribute("Audit29Report",ok and game.HttpService:JSONEncode(report) or tostring(e))
end)
return "preview"
