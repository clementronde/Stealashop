-- LAB display proposal only. No RNG, no profile access and no change to odds.
local S=game.ReplicatedStorage.Shared
local Items=require(S.Config.Items)
local Boxes=require(S.Config.ShelfBoxes)
local Open=require(S.Config.ShelfOpen)
local Weight=require(S.Config.Weight)
local W=require(S.ItemWeight)
local M=require(S.Config.Mutations)
local rank={Common=1,Uncommon=2,Rare=3,Epic=4,Legendary=5,Mythic=6,Secret=7,Divine=8}
local cache={}
local function distribution(zone)
 if cache[zone] then return cache[zone] end
 local by,total={},0
 for _,entry in (Open.Reveal.TableLuck and Open.LuckTable or {{Luck=1,Weight=1}}) do
  for box,p in Boxes.ZoneOdds[zone] or {} do
   local pool=Boxes.ContentWeights(box,entry.Luck,zone) or {}
   local sum=0
   for _,w in pool do sum+=w end
   if sum>0 then
    for r,w in pool do by[r]=(by[r] or 0)+entry.Weight*p*w/sum end
    total+=entry.Weight*p
   end
  end
 end
 local tails={}
 for r,p in by do
  if p>0 and rank[r] then
   local v=0
   for other,n in by do if rank[other] and rank[other]>=rank[r] then v+=n end end
   tails[r]=100*v/total
  end
 end
 cache[zone]=tails
 return tails
end
local function grade(p)
 if not p or p<=0 then return 0 end
 return p<=.1 and 4 or p<=1 and 3 or p<=5 and 2 or p<=20 and 1 or 0
end
local function evaluate(zone,def,kg,effect)
 local size=W.SizeMutationFor(kg)
 local byMass=if kg>=Weight.Max then 4 elseif size=="Colossal" then 3 elseif size=="Huge" then 2 elseif kg>=100 then 1 else 0
 local byItem=0
 if def and def.Zone==zone and not def.OutOfDraw and not def.TutorialOnly and (def.DrawWeight or 0)>0 then
  byItem=grade(distribution(zone)[def.Rarity])
 end
 local mod=effect and M.EffectById[effect]
 local level=math.max(byMass,byItem,grade(mod and mod.Chance))
 return level,size,({"LUCKY!","SUPER LUCKY!","ULTRA LUCKY!","INSANELY LUCKY!"})[level]
end
local function index(zone,final)
 local pool={}
 for _,v in Items.ById do
  if v.Zone==zone and v.Id~=final and not v.OutOfDraw and not v.TutorialOnly and not v.Exclusive and v.DrawWeight>0 and rank[v.Rarity] and game.ReplicatedStorage.Assets.Items:FindFirstChild(v.Asset,true) then table.insert(pool,v) end
 end
 table.sort(pool,function(a,b)
  if a.Rarity==b.Rarity then return a.Id<b.Id end
  return rank[a.Rarity]<rank[b.Rarity]
 end)
 local list,seen={},{}
 for _,v in pool do if not seen[v.Rarity] then table.insert(list,v) seen[v.Rarity]=true end end
 for _,v in pool do if #list>=3 then break end if not table.find(list,v) then table.insert(list,v) end end
 while #list>3 do table.remove(list,2) end
 return list
end
return {evaluate=evaluate,index=index,distribution=distribution}
