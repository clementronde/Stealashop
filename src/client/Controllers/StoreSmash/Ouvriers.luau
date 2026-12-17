-- F20. origin is a CFrame. All poses, tools and sparks stay in shop space.
-- Caller stops updates and removes parent. No tasks, contacts or global effects.
return function(parent,origin,beats)
 local k=1.42
 local R=CFrame.Angles
 local function C(x,y,z)
  if not x then return CFrame.new() end
  return CFrame.new(k*x,k*y,k*z)
 end
 local function V(x,y,z) return Vector3.new(k*x,k*y,k*z) end
 local smooth,neon=Enum.Material.SmoothPlastic,Enum.Material.Neon
 local function ease(t)
  local x=math.clamp(t,0,1)
  return x*x*(3-2*x)
 end
 local function builder(dir)
  local group=Instance.new("Folder")
  group.Name=dir==1 and "CharpentierBabord" or "CharpentierTribord"
  group.Archivable=false
  local base=origin
  local skin=dir==1 and "FFBD79" or "AD603A"
  local ink,navy,hat,vest="281B22","1B3255","FFCC13","FF670B"
  local chest,head,arm,tool,free,sparks={},{},{},{},{},{}
  local function add(set,name,color,size,offset,shape,mat)
   local p=Instance.new("Part")
   p.Name=name
   p.Anchored=true
   p.CanCollide=false
   p.CanTouch=false
   p.CanQuery=false
   p.Archivable=false
   p.CastShadow=not (set==sparks)
   p.Material=mat or smooth
   p.Color=Color3.fromHex(color)
   if shape then p.Shape=shape end
   p.Size=size
   p.CFrame=base*offset
   p.Transparency=1
   p.Parent=group
   table.insert(set,{p,offset})
   return p
  end
  local function disc(set,name,col,r,h,y,z)
   add(set,name,col,V(h,2*r,2*r),C(0,y,z)*R(0,0,math.pi*.5),Enum.PartType.Cylinder)
  end
  local function pose(set,cf,fade)
   for _,piece in set do
    local p=piece[1]
    p.CFrame=cf*piece[2]
    if p.Transparency~=fade then p.Transparency=fade end
   end
  end
  for _,s in {-1,1} do
   add(chest,"Gilet",vest,V(.66,1.58,1.12),C(s*.59,.98,0))
   add(chest,"Bande","FFF883",V(.21,1.48,.055),C(s*.59,1.01,.57))
   add(head,"Oeil",ink,V(.112,.225,.07),C(s*.30,.055,.636))
   add(head,"Sourcil",ink,V(.235,.062,.059),C(s*.30,.273,.636)*R(0,0,s*.16))
   add(head,"Oreille",skin,V(.21,.32,.38),C(s*.766,-.015,0))
  end
  add(chest,"Chemise",navy,V(1.78,1.88,1.01),C(0,.98,0))
  add(chest,"Reflet","FFF883",V(1.86,.19,.06),C(0,.73,.60))
  add(chest,"Ceinture",ink,V(1.96,.29,1.21),C(0,.22,0))
  add(chest,"Boucle","FFB32E",V(.49,.29,.09),C(0,.22,.62))
  add(chest,"Sacoche","80402A",V(.47,.52,.52),C(-dir*.91,.15,.4))
  add(chest,"Cou",skin,V(.74,.53,.74),C(0,2,0))
  add(head,"Visage",skin,V(1.48,1.31,1.23),C())
  add(head,"Sourire",ink,V(.39,.075,.054),C(0,-.24,.63)*R(0,0,.11*dir))
  add(head,"Cheveux",ink,V(1.52,1.21,.56),C(0,.06,-.4))
  disc(head,"Bord","E98D0B",1.01,.115,.50,.095)
  disc(head,"Visiere",hat,1.035,.13,.59,.11)
  add(head,"Casque",hat,V(1.85,1.35,1.8),C(0,.64,0),Enum.PartType.Ball)
  add(head,"Crete","FFE144",V(.28,.65,1.41),C(0,1,0))
  add(head,"Insigne",navy,V(.41,.36,.085),C(0,.86,.873))
  add(head,"InsigneOr","FFF7D6",V(.225,.135,.04),C(0,.86,.932))
  add(free,"BrasAppui",navy,V(.74,1.4,.84),C(0,-.50,0))
  add(free,"Poignet",vest,V(.78,.23,.88),C(0,-1.03,0))
  add(free,"GantAppui","49303A",V(.74,.60,.81),C(0,-1.44,.05))
  add(arm,"BrasMarteau",navy,V(1.37,.78,.85),C(dir*.51,0,0))
  add(arm,"Poignet",vest,V(.24,.81,.88),C(dir*1.04,0,0))
  add(arm,"GantMarteau","49303A",V(.68,.75,.80),C(dir*1.47,0,0))

  local grip,drill,saw,axe,chain,bit={},{},{},{},{},{}
  add(grip,"Poignee","713E22",V(1.13,.31,.31),C())
  add(tool,"MancheBois","BA6434",V(.96,.29,.29),C(dir*1.04,0,0))
  add(tool,"Virole","FFE065",V(.22,.38,.38),C(dir*.90,0,0))
  add(tool,"Masse","364B69",V(.89,.94,.87),C(dir*1.47,0,0))
  add(tool,"Bague","FFBF00",V(.55,.995,.91),C(dir*1.47,0,0))
  for _,s in {-1,1} do
   add(tool,s<0 and "Frappe" or "Acier","D1EAFF",V(.98,.18,.98),C(dir*1.47,s*.51,0))
  end
  local tools={hammer=tool,axe=axe,drill=drill,saw=saw}
  local activeTool
  local function block(set,name,c,x,y,w,h,d,z)
   return add(set,name,c,V(w,h,d),C(dir*x,y,z or 0))
  end
  -- Fire axe. Two tapered shoulders and a bright cutting edge.
  block(axe,"MancheHache","C1712B",1,0,1.25,.285,.28)
  block(axe,"Hache","D92322",1.56,.04,.69,.85,.56)
  block(axe,"Talon","6A2430",1.56,.45,.53,.27,.54)
  block(axe,"Lame","F13B17",1.56,-.32,1.08,.32,.49)
  block(axe,"Tranchant","FCFAED",1.56,-.53,1.36,.14,.4)
  block(axe,"Rivet","FFC628",1.56,.13,.2,.2,.6)
  -- A blue power drill with a rotating fluted tip.
  block(drill,"Crosse","182641",.25,.27,.39,1,.6)
  block(drill,"Batterie","1E82FA",.24,-.43,.93,.34,.8)
  block(drill,"Perceuse","009CFA",.6,.64,1.59,.78,.81)
  block(drill,"Mandrin","1C2A42",1.51,.64,.48,.58,.67)
  block(drill,"BagueForet","95E8FF",1.79,.64,.16,.43,.45)
  for j=0,2 do block(drill,"Event","123859",.04+j*.18,.63,.084,.37,.84) end
  block(bit,"Foret","F6FBFF",.53,0,1.13,.14,.14)
  for j=1,5 do
   add(bit,"Spire","4B6681",V(.095,.25,.18),C(dir*(.145+j*.152),0,0)*R(j*.8,0,.26*dir))
  end
  -- Green chainsaw and moving teeth.
  block(saw,"Moteur","7BE637",.77,.08,1.22,1.02,.92)
  block(saw,"Carter","245029",.77,-.32,1.27,.28,1)
  block(saw,"Tronconneuse","162635",2.32,.08,2.1,.56,.45)
  block(saw,"Guide","CBDFE9",2.31,.08,2.08,.35,.47)
  block(saw,"Arceau","172B38",.78,.96,.96,.16,.38)
  for _,side in {-1,1} do
   block(saw,"Montant","172B38",.78+.4*side,.74,.16,.54,.38)
   for j=0,5 do
    block(chain,"Dent","233549",1.47+.31*j,side*.334,.15,.15,.39)
   end
  end
  for j=1,3 do block(saw,"Grille","155228",.36+j*.185,.15,.09,.43,.97) end
  local legs={}
  add(chest,"Hanches",navy,V(1.81,.49,1.01),C(0,-.116,0))
  for _,s in {-1,1} do
   local thigh,shin,foot={},{},{}
   table.insert(legs,{s,thigh,shin,foot})
   local suffix=s==1 and "D" or "G"
   add(thigh,"Cuisse"..suffix,"21477E",V(.84,1.07,.92),C(0,-.37,0))
   add(thigh,"Poche"..suffix,"345E94",V(.17,.43,.66),C(s*.39,-.32,0))
   add(shin,"Jambe"..suffix,navy,V(.79,.98,.85),C(0,-.33,0))
   add(shin,"Genou"..suffix,"3F689A",V(.68,.42,.23),C(0,0,.39))
   add(foot,"Botte"..suffix,"41282A",V(.885,.55,1.17),C(0,-.09,.135))
   add(foot,"Bout"..suffix,"81513B",V(.9,.24,.46),C(0,-.22,.53))
   add(foot,"Semelle"..suffix,"130F1F",V(.93,.155,1.25),C(0,-.395,.16))
  end
  for i=1,7 do
   local angle=-.23+(i-1)*.595
   local star=i%3==2
   local offset=R(0,0,angle)
   add(sparks,star and "Etoile" or "Rayon",i%2==0 and "FFDA13" or "FFF6A1",
    V(star and .89 or 1,.13,.14),offset,nil,neon)
   if star then add(sparks,"Croix","FFF7B0",V(.13,1.21,.14),offset,nil,neon) end
  end
  group.Parent=parent
  local wasActive=false
  return function(t)
   local b,best=nil,math.huge
   for _,row in beats do
    if row.dir==dir then
     local hits=row.hits
     local gap=math.max(hits[1]-t,t-hits[#hits],0)
     if gap<(row.hits[#row.hits]>4.18 and row.y>7 and .51 or .32) and gap<best then best=gap b=row end
    end
   end
   if not b then
    if wasActive then
     for _,p in group:GetChildren() do p.Transparency=1 end
     wasActive=false
    end
    return
   end
   wasActive=true
   local hits=b.hits
   local first,last=hits[1],hits[#hits]
   local late=last>4.18 and b.y>7
   local emerge=ease((t-first+.32)/.25)*(1-ease((t-last-(late and .16 or .041))/(late and .34 or .248)))
   local fade=1-ease(emerge/.55)
   local away=1-emerge
   local depth=(b.depth or 10.4)+.61+.34*math.sin(13*(t-first))
   local work=origin*CFrame.new(b.x+dir*away*(b.reach or 3),b.y+(b.y>7 and -3.4 or 2.4)*away,depth-7.5*away)*R(0,dir*(b.yaw or 0),0)
   local prev,nextHit=nil,nil
   for _,h in hits do
    if h<=t then prev=h else nextHit=h break end
   end
   local d=prev and t-prev or 99
   local lift
   if not prev then
    lift=.55+.45*ease((t-first+.32)/.16)-ease((t-first+.125)/.125)
   elseif nextHit then
    local u=d/(nextHit-prev)
    lift=.14*ease(u/.13)+.86*ease((u-.13)/.41)-ease((u-.57)/.43)
   else lift=.54*ease(d/.15) end
   local kind=tools[b.tool] and b.tool or "hammer"
   local selected=tools[kind]
   if activeTool~=selected then
    for _,set in {activeTool or {},chain,bit} do
     for _,pair in set do pair[1].Transparency=1 end
    end
    activeTool=selected
   end
   local power=math.max(0,1-d/.20)
   local buzz=power*math.sin(113*d)
   if kind=="axe" then lift=lift^1.32 end
   -- The working shoulder is the hinge. Tilt the torso while keeping the tool's downswing vertical.
   local tilt=dir*math.rad((b.angle or 0)+6*lift-10*away+2*math.sin(13*(t-first)))
   local pivot=work*C(dir*.99,.60+.25*lift,.29)
   local body=pivot*R(0,0,tilt)*C(-dir*.99,-1.60,-.29)
   pose(chest,body,fade)
   local kick=math.sin(11*(t-first)+dir*.6)
   for _,leg in legs do
    local s=leg[1]
    local stride=s*dir*kick
    local femur=body*C(s*.473,-.16,0)*R(-.38-.43*stride-.22*lift,0,s*(.19+.23*away+.11*stride))
    local tibia=femur*C(0,-.784,0)*R(.52+.28*stride+.39*away+.19*lift,0,-s*.1)
    local sole=tibia*C(0,-.701,0)*R(-.19-.24*stride,s*.14,0)
    pose(leg[2],femur,fade)
    pose(leg[3],tibia,fade)
    pose(leg[4],sole,fade)
   end
   pose(head,body*C(0,2.60,.045)*R(.23-.17*lift,dir*.38,-tilt*.23-dir*.045*(1-lift)),fade)
   pose(free,body*C(-dir*1.204,1.58,0)*R(-.26,0,-dir*(.12+.35*lift)),fade)
   local armAngle=dir*.98*lift
   local angle=dir*1.53*lift
   if kind=="drill" then
    armAngle=dir*(.53*lift-.17+.025*buzz)
    angle=dir*(-.24+.28*lift+.022*buzz)
   elseif kind=="saw" then
    armAngle=dir*(.65*lift+.02*buzz)
    angle=dir*(.78*lift-.10+.04*buzz)
   elseif kind=="axe" then
    angle=dir*1.74*lift
   end
   local swing=pivot*R(0,0,armAngle)
   pose(arm,swing,fade)
   local glove=swing*C(dir*1.47,0,0)
   local mount=glove*R(0,0,angle-armAngle)
   pose(grip,mount,fade)
   pose(selected,mount,fade)
   local impact=mount*C(dir*(kind=="axe" and 1.56 or 1.47),-.6,0)
   if kind=="drill" then
    local chuck=mount*C(dir*1.82,.64,0)
    pose(bit,chuck*R(95*t,0,0),fade)
    impact=chuck*C(dir*1.095,0,0)
   elseif kind=="saw" then
    pose(chain,mount*C(dir*((t*17)%1)*.31,.08,0),fade)
    impact=mount*C(dir*3.07,-.24,0)
   end
   for _,pair in sparks do
    local p=pair[1]
    if d<.208 then
     local u=d/.208
     p.CFrame=impact*C(0,-.4*u*u,.92)*pair[2]*C(.53+2.01*(1-(1-u)^2),0,0)*R(0,0,.42*u)
     p.Transparency=math.max(fade,ease((u-.37)/.63))
    elseif p.Transparency~=1 then p.Transparency=1 end
   end
  end
 end
 local left,right=builder(1),builder(-1)
 return function(age)
  left(age)
  right(age)
 end
end
