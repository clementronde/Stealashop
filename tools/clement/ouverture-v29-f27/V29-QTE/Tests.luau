-- L-953 • Vérification isolée avec la CLI Luau. Aucun accès à Studio ni au jeu.
local R=require("./Rendu")
local A=require("./PartitionArcade")
local sons=require("./Sons")
local used,ids,count,total={},{},0,0
for _,sheet in A do
 for _,cue in sheet do
  assert(sons[cue[2]],cue[2])
  used[cue[2]]=true
  total+=1
 end
end
for name,uri in sons do
 assert(used[name] and uri:match("^rbxassetid://[1-9]%d*$") and not ids[uri],name)
 ids[uri]=true
 count+=1
end
assert(count==25 and total==49)
print("Arcade V29",count,"URI distinctes",total,"repères")
local D=require("./Donnees")
local demo=require("./Demo")
assert(type(demo.play)=="function")
local function data(kg,rank,goal)
 local index={{Id="OtherZone",Zone=3,Odds=1}}
 for i=1,rank do table.insert(index,{Id=tostring(i),Odds=i,Zone=2}) end
 return {ItemId=tostring(rank),Zone=2,Index=index,Weight=kg,Odds=goal or 10000,
  Mutation={Size="Huge"},Plan={Steps={{Action="A",Rarity="Common"}},Luck=7,Hits={"Tap"}},
  ScaleAt=function(kgNow) return 1+kgNow/100 end}
end
local function run(kg,rank,hz,reference,reduced)
 local x=data(kg,rank)
 local events,previous,paint,clears,plans={},-1,0,0,0
 local last
 local v={arcade=A,observe=function(s)
  assert(s.mass>=previous and s.mass<=kg+1e-8 and s.k>0)
  previous=s.mass last=s paint+=1
  if reduced then assert(s.slam==0 and s.swing==0 and s.tension==0) end
 end,onCue=function(n,g,at,now)
  assert(now>=at and (not events[#events] or at>events[#events][1]))
  table.insert(events,{at,n,g})
 end,onPlan=function(p)
  assert(p.Steps[1].Action=="A" and p.Hits[1]=="Tap" and p.Luck==7)
  plans+=1
 end,clear=function() clears+=1 end}
 local session=R.play(v,x,reduced)
 assert(session.duration>=4 and session.reveal==2.64)
 local tl=R.timeline(x)
 assert(paint==0 and plans==0 and #events==0)
 x.Weight=21 x.Plan.Steps[1].Action="Changed" x.Plan.Hits[1]="Changed" x.Plan.Luck=33
 if reference then
  assert(math.abs(session.duration-D.cases[reference].Duration)<1e-6)
  assert(session.reveal==2.64)
 end
 for i=0,math.ceil(session.duration*hz)+1 do
  local t=i/hz
  local done=session.step(t)
  assert(last.mass==tl.sample(t).mass)
  local n=paint
  assert(session.step(t)==done and paint==n)
  if done then break end
 end
 assert(plans==1 and last.mass==kg and last.shownMass==kg and last.k==1+kg/100)
 assert(session.step(session.duration+1))
 session.close() session.close()
 assert(clears==1 and session.step(0))
 if reference then
  local track=({A.Commun,A.Huge,A.Colossal})[reference]
  assert(#events==#track)
  for i,c in events do for j=1,3 do assert(c[j]==track[i][j]) end end
 end
 return #events
end
for n=1,6 do
 local d=data(1.6,n)
 d.ItemId="1"
 local tl=R.timeline(d)
 assert(tl.duration==4 and tl.sample(0).lift==1.28 and tl.sample(.32).lift==0)
 local ids={}
 for _,cue in A.Commun do
  if cue[2]:match("^Roll") then
   local s=tl.sample(cue[1]+1e-6)
   assert(s.slot==#ids+1 and s.indexId~="OtherZone")
   if n>1 then assert(ids[#ids]~=s.indexId) end
   table.insert(ids,s.indexId)
  end
 end
 assert(#ids==4 and ids[4]=="1" and tl.sample(2.64).slot==0)
end
local cases=0
for _,hz in {15,24,30,60,120,240} do
 for i,c in D.cases do
  run(c.Weight,if i==1 then 4 else 11,hz,i,false)
  cases+=1
 end
end
for _,kg in {.1,1.6,9.95,10,10.15,49.5,50,99,100,100.45,349,500,700,1000,2500,5000,9999,10000,12000} do
 for _,rank in {1,2,4,5,9,24} do
  run(kg,rank,30,nil,false)
  run(kg,rank,15,nil,true)
  cases+=2
 end
end
local t=R.timeline(data(10000,10))
for i,k in {10,100,500,1000,5000,10000} do
 local at=({3.66,4.96,7.12,8.85,10.47,12.65})[i]
 local s=t.sample(at)
 assert(math.abs(s.mass-k)<.00001 and s.stage==i)
end
local a,b,hits,clean=0,0,0,0
local function clear() clean+=1 end
local function plus() hits+=1 end
local function nop() end
local function stub(cb)
 return {arcade=A,observe=cb,onCue=plus,clear=clear}
end
local u=R.play(stub(function() a+=1 end),data(10000,9))
local v=R.play(stub(function() b+=1 end),data(500,9))
u.step(0) v.step(0)
assert(not pcall(u.step,-1) and not pcall(u.step,0/0) and not pcall(u.step,math.huge))
assert(u.step(200) and hits==24)
u.close() u.close()
assert(a==2 and b==1 and clean==1)
v.step(.1)
assert(hits==25 and not pcall(v.step,.05))
v.close()
local w=R.play(stub(nop),data(80,4))
w.close()
assert(w.step(1) and clean==3)
local f=R.play(stub(function() error("simulated failure") end),data(500,9))
assert(not pcall(f.step,2))
f.close()
assert(clean==4 and hits==25)
local cancel
cancel=R.play(stub(function() cancel.close() end),data(500,9))
assert(cancel.step(3) and clean==5 and hits==25)
local invalid=data(100,3)
invalid.ItemId="OtherZone"
assert(not pcall(R.play,stub(nop),invalid))
print(cases,"lectures de chronologie, 6 cadences, 49 repères par cadence, 6 paliers, arrêt et erreurs OK")
