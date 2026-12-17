-- ADAPT L-953 (1) : module du jeu (Shared/StoreSmash/Volume, lu par StoreSmashService et, par Controllers/StoreSmash/Volume, par Navire).
-- Copie de tools/clement/ouverture-v29-f27/F27/Volume.luau (Clément, commit 7d24343a7f41dd031d871fee55f2c0888eba16c5, SHA-256
-- fins de ligne LF 0a5e171b787db667b6821d46f33cc77dbf5d033ecf75bad38cf83b6fb0905989). Toute ligne hors d'un bloc « ADAPT L-953 »
-- est la sienne (banc l953casse, qui déclare chaque bloc) ; dans un bloc, les lignes « --| » sont les siennes, les autres
-- les remplacent. 5e argument `real` (facultatif) : { Anchor = CFrame du pied de l'objet, Mutation = mutation du serveur,
-- Film = chronologie du film V29 quand il est allumé (Shared/StoreSmash/Film.For, bloc (5)) }.
--!nocheck
-- FIN ADAPT
-- Shared motion function for the preview and the volume checked on the server.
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


  local keys={{2.38,1},{2.64,4},{2.83,8},{2.97,9},{3.15,10},{3.47,10},
   {3.60,11},{3.70,12},{3.80,13},{4.02,44},{4.17,90},{4.28,98},{4.41,99},{4.57,100},
   {4.90,100},{5.00,101},{5.09,102},{5.16,103},{5.27,104},{5.50,275},{5.65,462},{5.77,498},{5.91,499},
   {6.06,500},{6.46,500},{6.78,860},{6.94,998},{7.06,999},{7.20,1000},{7.46,1000},{7.83,3020},{7.99,4600},{8.10,4998},{8.23,4999},{8.39,5000},{8.76,5000},{9.20,8030},{9.46,9690},{9.63,9998},{9.79,9999},{9.98,10000}}
  local steps={{2.38,3.15,10},{3.47,4.57,100},{4.90,6.06,500},{6.46,7.20,1000},{7.46,8.39,5000},{8.76,9.98,10000}}
  -- Shape-preserving Hermite in log space. No overshoot, no stop at each digit.
  local logs,span,secant,slope={},{},{},{}
  for i,key in keys do
   logs[i]=math.log(key[2])
   slope[i]=0
   if i>1 then
    span[i-1]=key[1]-keys[i-1][1]
    secant[i-1]=(logs[i]-logs[i-1])/span[i-1]
   end
  end
  for i=2,#keys-1 do
   local a,b=secant[i-1],secant[i]
   if a*b>0 then
    local x,y=2*span[i]+span[i-1],span[i]+2*span[i-1]
    slope[i]=(x+y)/(x/a+y/b)
   end
  end
  local function sample(clock)
   if clock<keys[1][1] then return 1,1 end
   for i=1,#keys-1 do
    local left,right=keys[i],keys[i+1]
    if clock<right[1] then
     local from,to=left[2],right[2]
     if from==to or clock==left[1] then return from,from end
     local u=(clock-left[1])/span[i]
     local v=1-u
     local kg=math.exp(logs[i]+u*u*(3-2*u)*(logs[i+1]-logs[i])
      +span[i]*u*v*(v*slope[i]-u*slope[i+1]))
     local readout=if to>from then math.clamp(math.floor(kg),from,to-1) else math.clamp(math.ceil(kg),to+1,from)
     return kg,readout
    end
   end
   return keys[#keys][2],keys[#keys][2]
  end

-- ADAPT L-953 (2) : table des six masses remplacée par la courbe (demande de Clément, README « Point bloquant ») : instant où sa courbe atteint le poids, tout poids
--| local times={[10]=3.15,[50]=4.06,[100]=4.57,[500]=6.06,[1000]=7.20,[10000]=9.98}
local function markFor(mass)
 if mass<=keys[1][2] then return keys[1][1] end
 for i=2,#keys do
  if keys[i][2]>=mass then
   if keys[i][2]==mass then return keys[i][1] end
   local a,b=keys[i-1][1],keys[i][1]
   for _=1,40 do local m=(a+b)*.5 if (sample(m))>=mass then b=m else a=m end end
   return b
  end
 end
 return keys[#keys][1]
end
-- FIN ADAPT
local gap=require(S.Config.Balance).Carry.HeadGap
-- ADAPT L-953 (3) : pose et mutation réelles fournies par le jeu (5e argument facultatif)
--| local function shape(id,mass,frame,effect)
local function shape(id,mass,frame,effect,real)
-- FIN ADAPT
 local def=assert(I.ById[id])
 local model=assert(A.Items:FindFirstChild(def.Asset,true))
 local box,sz=model:GetBoundingBox()
 local attach=model:FindFirstChild("CarryAttachment",true)
 local grip=box:ToObjectSpace(attach and attach.WorldCFrame or model:GetPivot())
-- ADAPT L-953 (2) : poids non tabulés : instant lu sur la courbe
--|  local mark=assert(times[mass])
 local mark=markFor(mass)
-- FIN ADAPT
 -- Compress the anticipation, never the final three drum detents or the contact interval.
 local variant=if mass>=2500 then "rupture" elseif effect or mass>=100 or def.Rarity~="Common" and def.Rarity~="Rare" then "lock" else "snap"
 local lead=if variant=="snap" then 1.08 elseif variant=="lock" then 1.76 else 2.38
 local function score(t) return if t<lead then t*2.38/lead else (t-lead)+2.38 end
-- ADAPT L-953 (2) : poids au-delà de 10 000 kg : la fin du film à 10 000 kg
--|  local length=mark-2.38+lead+(variant=="snap" and .74 or mass==10000 and 1.56 or 1.04)
 local length=mark-2.38+lead+(variant=="snap" and .74 or mass>=10000 and 1.56 or 1.04)
-- FIN ADAPT
-- ADAPT L-953 (2) : échelle finale avec la mutation du serveur (même échelle que le film et le portage)
--|  local scale=itemScale(def,mass,nil)
 local scale=itemScale(def,mass,real and real.Mutation or nil)
-- FIN ADAPT
-- ADAPT L-953 (5) : film V29 allumé (real.Film, Shared/StoreSmash/Film ; Cantin 17/12 tard : la casse se cale sur le film) : avance, repère et durée de la chronologie du film ; sans film, les siens
 local film=real and real.Film and real.Film(function(kg) return itemScale(def,kg,real.Mutation) end)
 if film then lead,mark,length=film.reveal,2.38+film.mark-film.reveal,film.duration end
-- FIN ADAPT
 local function position(t,head,headSize)
  t=score(t)
-- ADAPT L-953 (5) : film V29 allumé : poids et échelle de l'instant du film (t−2,38+avance) ; sans film, sa courbe
--|   local kg=if t>=mark then mass else math.min(mass,(sample(t)))
--|   local k=if t>=mark then scale else itemScale(def,kg,nil)
  local kg,k
  if film then
   kg,k=film.at(t-2.38+lead)
  else
   kg=if t>=mark then mass else math.min(mass,(sample(t)))
   k=if t>=mark then scale else itemScale(def,kg,nil)
  end
-- FIN ADAPT
  local cf
  if head then
   cf=head*CFrame.new(0,headSize*.5+gap,0)*(CFrame.new(grip.Position*k)*grip.Rotation):Inverse()
-- ADAPT L-953 (3) : pose simulée du tournage remplacée par le pied réel de l'objet (README : « la pose simulée ») ; sans `real`, la sienne
--|   else
  elseif real and real.Anchor then
   cf=real.Anchor*CFrame.new(0,sz.Y*k*.5,0)
  else
-- FIN ADAPT
   local level=0
   for i,b in steps do
    local prev=i==1 and 1 or steps[i-1][3]
    level+=math.clamp(math.log(kg/prev)/math.log(b[3]/prev),0,1)
   end
   cf=frame*CFrame.new(0,.56+sz.Y*k*.5,-23.76)*CFrame.Angles(0,math.rad(172)+.11*math.sin(math.min(t,2.38)+level*.83),0)
  end
  return cf,sz*k,k,kg
 end
 return {pose=position,lead=lead,variant=variant,score=score,length=length,mark=mark,model=model,offset=box:ToObjectSpace(model:GetPivot()),scale=model:GetScale(),asset=def.Asset}
end
return shape
