-- F16. Existing game sounds only. One-shot accents, no always-on rolling bed.
local rs=game.ReplicatedStorage
local soundService=game:GetService("SoundService")
return function(s,owner)
 local bank={}
 for _,v in rs:GetDescendants() do if v:IsA("Sound") and v.SoundId~="" then bank[v.Name]=v end end
 local music={}
 local function lower(o)
  if owner and o:IsA("Sound") and o.Name:match("^MUS_") then
   if music[o]==nil then music[o]=o.Volume end
   o.Volume=0
  end
 end
 local active={}
 local room=Instance.new("SoundGroup")
 room.Name="ChantierReflets" room.Parent=soundService
 local reverb=Instance.new("ReverbSoundEffect")
 reverb.DecayTime=.68 reverb.Density=.77 reverb.Diffusion=.87 reverb.DryLevel=0 reverb.WetLevel=-15 reverb.Parent=room
 local played,loaded=0,0
 local function note(name,volume,pitch,duration,offset)
  local motor=name=="Spin"
  local source=bank[motor and "Unbox_Drill" or name]
  if not source then return end
  local a=source:Clone()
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
   a.SoundGroup=room
   if name=="Unbox_TierNote" and duration>.34 then volume*=1.32 a.Volume=volume end
  end
  a.Parent=soundService
  a:Play()
  played+=1
  active[a]={os.clock(),duration,false,volume,name,pitch}
 end
 local score={
 {0,"Unbox_BoxSlide",.36,1.12,.4},{.4,"Unbox_Open",.57,1.04,.47},
 {.63,"Bubble_Pop",.38,.88,.17},{.82,"Bubble_Pop",.42,1.11,.16},{1.07,"Bubble_Pop",.48,1.28,.2},
 {1.56,"Unbox_Swing",.46,1.12,.32},{2.05,"Reveal_Land",.48,1.05,.27},{2.085,"Bubble_Pop",.56,1.22,.18},{2.135,"Unbox_InspectDing",.41,1.12,.55}}
 local repair={{0,"Unbox_Rattle",.38,.73,.43},{.06,"Unbox_Swing",.58,1.12,.47},{4.59,"Unbox_TierNote",.40,1.26,.49},{4.74,"Unbox_InspectDing",.46,1.36,.74},{4.165,"Unbox_InspectDing",.24,1.38,.25}}
 for i,b in s.beats do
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
 end
 local last=-5
 local index=0
 local function tick(t,age)
  if owner then
   local finish=(s.variant=="snap" and index==0 and t>=s.length) or age>=5.17
   if not finish then
    for _,m in soundService:GetChildren() do lower(m) end
   else
    local fade=math.clamp((s.variant=="snap" and index==0 and t-s.length or age-5.17)/(s.variant=="snap" and .465 or .79),0,1)
    for m,vol in music do if m.Parent then m.Volume=vol*fade*fade end end
   end
  end
  for a,v in active do
   local remain=v[2]-(os.clock()-v[1])
   if not v[3] and a.IsLoaded and a.TimePosition>0 then v[3]=true loaded+=1 end
   local tail=v[5]=="Reveal_LandColossal" and .18 or .045
   if remain<=0 then active[a]=nil a:Destroy()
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
  local lead=s.lead or 2.38
  local cadence=if t<lead then t*2.38/lead else t-lead+2.38
  if owner then
   for _,q in ipairs(score) do
    if not q.done and cadence>=q[1] then q.done=true if cadence-q[1]<.24 and not (s.mass>=2500 and t>7.53 and t<7.74 or s.mass>=10000 and t>9.64 and t<9.975) then note(q[2],q[3],q[4],q[5],q[6]) end end
   end
  end
  while index<#s.impacts and s.impacts[index+1].at<=t do
   index+=1
   local h=s.impacts[index]
   if h.full and s.mass>=2500 and t>7.5 and t<8.16 then score.delayed=true end
   if not (s.mass>=2500 and t>7.5 and t<8.16) and t-h.at<.28 and (t-last>.58 or h.full or h.sign) then
    last=t
    local gain=1
    for _,at in {3.15,4.57,6.06,7.20,7.75,8.39,9.98} do
     if cadence>=at-.48 and cadence<at+.23 then gain=.63 break end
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
  if score.delayed and t>=8.17 then
   score.delayed=false
   note("Ceiling_Crash",.35,1.06,.24,.16)
   note("Glass_BreakShatter",.16,1.25,.21)
  end
  if s.collapse and t>=s.length and not score.land then
   score.land=true
   if t-s.length<.23 then
    note("Glass_BreakThud",.59,.77,.71)
    note("Unbox_Rattle",.39,.87,.41)
   end
  end
  if s.collapse and t>=s.length+.68 and not score.settle then
   score.settle=true
   if t-s.length<.93 then note("Unbox_CrowbarWedge",.38,.79,.43) end
  end
  if s.collapse and t>=s.length+1.06 and not score.chips then
   score.chips=true
   if t-s.length<1.32 then note("Glass_BreakThud",.34,1.21,.34) end
  end
  if s.collapse and t>=s.length+1.57 and not score.fall then
   score.fall=true
   if t-s.length<1.84 then note("Unbox_CrowbarWedge",.21,1.29,.19) end
  end
  if age>=0 and index>0 then
   for _,q in repair do
    if not q.done and age>=q[1] then q.done=true if age-q[1]<.14 then note(q[2],q[3],q[4],q[5],q[6]) end end
   end
  end
 end
 if s.mass>=2500 then
  for _,q in {{7.74,"Reveal_LandColossal",.61,1.32,.68,.052},{7.75,"Reveal_Land",.75,.85,.39},{7.78,"Unbox_TierNote",.57,1,.46},{7.89,"Unbox_TierNote",.59,1.26,.61}} do table.insert(score,q) end
 end
 if s.mass>=10000 then
  for _,q in {{9.98,"Reveal_LandColossal",.71,.97,.85,.053},{10.12,"Reveal_RarityHigh",.205,1.18,1.26,.05},{9.98,"Reveal_Land",.83,.74,.72},{10.02,"Unbox_TierNote",.67,1,.77},{10.135,"Unbox_TierNote",.61,1.26,.84},{10.24,"Unbox_TierNote",.53,1.51,1.12},{10.26,"Unbox_InspectDing",.55,.92,1.32}} do table.insert(score,q) end
 end
 if s.variant=="snap" then
  table.remove(score,5) table.remove(score,3)
 elseif s.variant=="lock" then
  table.insert(score,{.285,"Unbox_OddsTick",.4,.84,.14})
  table.insert(score,{.375,"Unbox_OddsTick",.48,1.24,.14})
 elseif s.variant=="rupture" then
  table.insert(score,{9.30,"Unbox_Windup",.66,1.05,.40})
 end
 if s.mass>=1000 then
  table.insert(score,{6.94,"Unbox_InspectDing",.25,.78,.26,.02})
 end
 local prior=2.38
 for i,x in {3.15,4.57,6.06,7.20,8.39,9.98} do
  x=math.min(s.mark,x)
  if i<=4 then
   local count=math.min(4,1+i)
   for j=1,count do
    local frac=1-(1-j/(count+1))^.84
    local key=if i==1 or i==2 and j==count then "Bubble_Pop" else "Unbox_OddsTick"
    table.insert(score,{prior+(x-prior)*frac,key,(key=="Unbox_OddsTick" and .42 or .32)+.04*(j/count),.68+.12*j+.073*i,.14})
   end
  elseif i==6 then
   table.insert(score,{8.96,"Unbox_TierNote",.34,1.27,.36})
   table.insert(score,{9.23,"Unbox_TierNote",.36,1.53,.29})
  end
  if i==3 and s.mass>=1000 then
   table.insert(score,{x+.087,"Unbox_TierNote",.34,1.38,.387})
  elseif i==4 and s.mass>=2500 then
   table.insert(score,{x+.075,"Unbox_TierNote",.37,1.42,.406})
   table.insert(score,{x+.137,"Unbox_InspectDing",.25,1.44,.391})
  end
  if x==9.98 then break end
  table.insert(score,{x,"Unbox_TierNote",.46+.039*i,.82+.084*i,.36})
  if x==s.mark then
   if s.mass>=500 then
    table.insert(score,{x,"Reveal_LandColossal",.39,1.52,.64,.04})
    table.insert(score,{x+.10,"Unbox_TierNote",.45,1.54,.59})
    table.insert(score,{x+.17,"Unbox_InspectDing",.34,1.35,.76})
   else table.insert(score,{x+.03,"Cash_Collect",.48,1.22,.55}) end
   break
  end
  prior=x+.24
 end
 return tick,function()
  for a in active do a:Destroy() end
  room:Destroy()
  for m,v in music do if m.Parent then m.Volume=v end end
  return played,loaded
 end
end
