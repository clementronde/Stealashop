-- F27 / L-953. Seuls les impacts physiques et les outils du chantier sont joués.
-- Navire fournit smashFrame et smashFolder. Sans ces champs, repli sur le dernier impact.
return function(s,_owner)
 local rs=game:GetService("ReplicatedStorage")
 local soundService=game:GetService("SoundService")
 local shared=rs:FindFirstChild("Shared")
 local config=shared and shared:FindFirstChild("Config")
 local function setting(module,key,fallback)
  local src=config and config:FindFirstChild(module)
  if src and src:IsA("ModuleScript") then
   local ok,data=pcall(require,src)
   if ok and type(data)=="table" and data[key]~=nil then return data[key] end
  end
  return fallback
 end
 local groupName=setting("Settings","SfxGroup","SFX")
 local radius=setting("StoreSmash","HearDistance",150)
 local bank={}
 local function sample(name)
  local v=bank[name]
  if v and v.Parent and v.SoundId~="" then return v end
  local assets=rs:FindFirstChild("Assets")
  local sounds=assets and assets:FindFirstChild("Sounds")
  v=sounds and sounds:FindFirstChild(name,true)
  if v and v:IsA("Sound") and v.SoundId~="" and v.Archivable then
   bank[name]=v
   return v
  end
 end
 local active={}
 local played,loaded=0,0
 local closed=false
 local anchor
 local point
 local function note(name,volume,pitch,duration,offset)
  local group=soundService:FindFirstChild(groupName)
  if not (point and group and group:IsA("SoundGroup")) then return end
  local motor=name=="Spin"
  local source=sample(motor and "Unbox_Drill" or name)
  if not source then return end
  if not anchor then
   anchor=Instance.new("Part")
   anchor.Name="ChantierAudio"
   anchor.Size=Vector3.new(.1,.1,.1)
   anchor.Anchored=true
   anchor.CanCollide=false
   anchor.CanQuery=false
   anchor.CanTouch=false
   anchor.CastShadow=false
   anchor.Transparency=1
   anchor.Position=point
   anchor.Parent=s.smashFolder or workspace
  end
  local emitter=Instance.new("Attachment")
  emitter.Position=point-anchor.Position
  emitter.Parent=anchor
  local a=source:Clone()
  a.SoundGroup=group
  a.RollOffMode=Enum.RollOffMode.Linear
  a.RollOffMaxDistance=radius
  a.RollOffMinDistance=math.min(24,radius*.5)
  a.PlayOnRemove=false
  a.Looped=false a.Volume=volume a.PlaybackSpeed=pitch a.TimePosition=offset or 0
  if motor then
   a.PlaybackRegionsEnabled=true
   a.PlaybackRegion=NumberRange.new(1.11,1.31)
   a.LoopRegion=NumberRange.new(1.11,1.1183)
   a.TimePosition=1.11 a.Looped=true
   local eq=Instance.new("EqualizerSoundEffect")
   eq.HighGain=-22 eq.MidGain=-3 eq.LowGain=3 eq.Parent=a
  elseif name=="Unbox_Drill" then
   local eq=Instance.new("EqualizerSoundEffect")
   eq.HighGain=-16 eq.MidGain=1.5 eq.LowGain=3 eq.Parent=a
  elseif name=="Unbox_TierNote" or name=="Unbox_InspectDing" or name=="Unbox_CrowbarWedge" or name=="Unbox_OddsTick" then
   local reverb=Instance.new("ReverbSoundEffect")
   reverb.DecayTime=.68 reverb.Density=.77 reverb.Diffusion=.87 reverb.DryLevel=0 reverb.WetLevel=-15 reverb.Parent=a
   if name=="Unbox_TierNote" and duration>.34 then volume*=1.32 a.Volume=volume end
  end
  a.Parent=emitter
  a:Play()
  played+=1
  active[a]={os.clock(),duration,false,volume,name,pitch,emitter}
 end
 local score={}
 local repair={{0,"Unbox_Rattle",.38,.73,.43},{.06,"Unbox_Swing",.58,1.12,.47},{4.59,"Unbox_TierNote",.40,1.26,.49},{4.74,"Unbox_InspectDing",.46,1.36,.74},{4.165,"Unbox_InspectDing",.24,1.38,.25}}
 for i,b in s.beats do
  local start=#repair
  for j,h in b.hits do
   local finishing=i==8 and j==2
   if b.tool=="drill" then
    if j==1 then
     table.insert(repair,{h-.12,"Spin",.293,1.30,b.hits[#b.hits]-h+(i<5 and .245 or .174),1.11})
     table.insert(repair,{h-.012,"Unbox_Drill",.106,.84,b.hits[#b.hits]-h+.11,1.10}) end
   elseif b.tool=="saw" then
    local interval=(b.hits[j+1] or h+.23)-h
    table.insert(repair,{h-.025,"Unbox_Saw",j==2 and .37 or .57,j==2 and 1.06 or .96,math.min(.20,interval-.015),j==2 and .76 or .17})
   elseif b.tool=="axe" then
    table.insert(repair,{h,"Unbox_CrowbarCrack",j==1 and .264 or finishing and .14 or .185,.79+.07*j,.23})
    table.insert(repair,{h,"Glass_BreakThud",j==1 and .29 or finishing and .16 or .225,1.3,.28})
   else
    table.insert(repair,{h,"Unbox_CrowbarWedge",j==2 and .46 or .58,b.dir>0 and 1.03+.04*j or 1.19+.04*j,.18})

   end
  end
  if s.smashFrame then
   local at=s.smashFrame*Vector3.new(b.x,b.y,(b.depth or 10.4)+.61)
   for k=start+1,#repair do repair[k].point=at end
  end
 end
 local last=-5
 local index=0
 local collapseAt
 local function close()
  closed=true
  if anchor then anchor:Destroy() anchor=nil end
  table.clear(active)
  table.clear(bank)
  return played,loaded
 end
 local function tick(t,age)
  if closed then return end
  if age>=5 then close() return end
  for a,v in active do
   local remain=v[2]-(os.clock()-v[1])
   if not v[3] and a.IsLoaded and a.TimePosition>0 then v[3]=true loaded+=1 end
   local tail=.045
   if remain<=0 then active[a]=nil v[7]:Destroy()
   else
    if v[5]=="Spin" then
     local dt=v[2]-remain
     local pickup=math.min(1,dt/.106)
     a.PlaybackSpeed=v[6]*(.56+.53*pickup+.044*math.sin(42*dt)-.43*math.max(0,1-remain/.087))
     a.Volume=v[4]*math.min(1,dt/.042)
    end
    if v[5]=="Unbox_Drill" then
     local dt=v[2]-remain
     a.PlaybackSpeed=v[6]*(.67+.34*math.min(1,dt/.088)+.051*math.sin(33*dt))
    end
    if remain<tail then a.Volume=v[4]*remain/tail end
   end
  end
  while index<#s.impacts and s.impacts[index+1].at<=t do
   index+=1
   local h=s.impacts[index]
   if h.full and not collapseAt then collapseAt=h.at end
   point=h.cf.Position
   if t-h.at<.28 and (t-last>.58 or h.full or h.sign) then
    last=t
    local gain=1
    -- Le volume encode mark dans le temps de score, quelle que soit la version du film.
    if s.mark and s.lead then
     local dt=t-(s.mark-2.38+s.lead)
     if dt>=-.48 and dt<.23 then gain=.63 end
    end
    if h.full then
     note("Ceiling_Crash",gain*.34,.9,.49)
     note("Glass_BreakShatter",gain*.24,1.15,.62)
    elseif h.sign then
     note("Unbox_Rattle",gain*.39,.86,.54)
     note("Glass_BreakThud",gain*.69,.75,.43)
    elseif h.glass then
     note("Glass_BreakShatter",gain*.24,1.21,.38)
    elseif index%2==0 then
     note("Unbox_CrowbarWedge",gain*.52,.8,.33)
    else
     note("Unbox_CrowbarCrack",gain*.38,.85+.09*(index%4),.37)
     note("Glass_BreakThud",gain*.57,1.19,.47)
    end
   end
  end
  if index==0 then return end
  if s.smashFrame then point=s.smashFrame*Vector3.new(0,5,0) end
  -- Les retombées suivent la chute. Pas de rattrapage si la session commence tard.
  if collapseAt and age<0 then
   local dt=t-(collapseAt+.86)
   if dt>=0 and not score.land then
    score.land=true
    if dt<.23 then
     note("Glass_BreakThud",.59,.77,.71)
     note("Unbox_Rattle",.39,.87,.41)
    end
   end
   if dt>=.68 and not score.settle then
    score.settle=true
    if dt<.93 then note("Unbox_CrowbarWedge",.38,.79,.43) end
   end
   if dt>=1.06 and not score.chips then
    score.chips=true
    if dt<1.32 then note("Glass_BreakThud",.34,1.21,.34) end
   end
   if dt>=1.57 and not score.fall then
    score.fall=true
    if dt<1.84 then note("Unbox_CrowbarWedge",.21,1.29,.19) end
   end
  end
  if age>=0 and age<5 then
   local center=point
   for _,q in repair do
    if not q.done and age>=q[1] then
     q.done=true
     if age-q[1]<.14 then
      point=q.point or center
      note(q[2],q[3],q[4],q[5],q[6])
     end
    end
   end
   point=center
  end
 end
 return tick,close
end
