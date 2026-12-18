-- Se lance à côté de Rendu avec la CLI Luau.
local R=require("./Rendu")
local function data(kg,rank,goal)
 local index={{Id="OtherZone",Zone=3,Odds=1}}
 for i=1,rank do table.insert(index,{Id=tostring(i),Odds=i,Zone=2}) end
 return {ItemId=tostring(rank),Zone=2,Index=index,Weight=kg,Odds=goal or 10000,
  Mutation={Size="Huge"},Plan={Steps={{Action="A",Rarity="Common"}},Luck=7,Hits={"Tap"}},
  ScaleAt=function(kgNow) return 1+kgNow/100 end}
end

local runs=0
for _,hz in {15,24,30,60,120,240} do
 for _,scale in {1,1.08,1.16,1.24,1.32} do
  for _,reduced in {false,true} do
   local x=data(1.6,1)
   x.PickScale=scale
   local last=1.28
   local player=R.play({arcade=require("./PartitionArcade"),onCue=function() end,observe=function(p)
    assert(p.fall<=last+1e-8 and p.lift>=0)
    if p.t>=.32 then assert(p.fall==0 and p.lift<=.0350001) end
    if p.t>=.414 then assert(p.lift==0) end
    if reduced then assert(p.lift==p.fall) end
    last=p.fall
   end},x,reduced)
   for i=0,hz do player.step(i/hz) end
   assert(player.duration==4 and player.reveal==2.64)
   player.close()
   runs+=1
  end
 end
end
local tl=R.timeline(data(1.6,1))
local function y(t) return tl.sample(t).lift end
local h=1e-6
for _,t in {0,.32,.414} do
 local left=if t==0 then 0 else (y(t)-y(t-h))/h
 local right=(y(t+h)-y(t))/h
 print(t,y(t),left,right)
 assert(math.abs(left)<.001 and math.abs(right)<.001)
end
print(runs,"trajectoires OK")
