-- F27 : une seule trajectoire par morceau, calée sur l'impact envoyé par le serveur.
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local function ease(t) t=math.clamp(t,0,1) return t*t*(3-2*t) end
local function extent(cf,size)
 return (cf.XVector:Abs()*size.X+cf.YVector:Abs()*size.Y+cf.ZVector:Abs()*size.Z)*.5
end
return function(folder,shop,frame)
 local split=require(script.Parent.Decoupe)
 local stage=Instance.new("Folder")
 stage.Name="FragmentsOriginaux"
 stage.Parent=folder
 local bounds=shop.Bounds
 local width=extent(frame:ToObjectSpace(bounds.CFrame),bounds.Size).X
 local groups={}
 local budget=70
 local serial=0
 local function launch(p,hit,board)
  serial+=1
  local home=frame:ToObjectSpace(p.CFrame)
  local sign=if serial%2==0 then 1 else -1
  local sz=p.Size
  local flat=if sz.Z<sz.X and sz.Z<sz.Y then R(-math.pi*.5,0,0) elseif sz.X<sz.Y then R(0,0,math.pi*.5) else CFrame.identity
  local gui=board and p:FindFirstChildWhichIsA("SurfaceGui")
  if gui then
   -- Texte vers le haut, lisible depuis la rue (+Z du magasin).
   local normal=Vector3.FromNormalId(gui.Face)
   local top=if normal.Y~=0 then Vector3.zAxis*normal.Y else Vector3.yAxis
   flat=CFrame.fromMatrix(Vector3.zero,top:Cross(normal),normal,-top):Inverse()
  end
  local main=p.Name=="EnseigneTombee_SignPart"
  local spin=if main then .08 elseif board then sign*.21 else sign*((serial*1.94)%math.pi)
  local rot=R(0,spin,0)*flat
  local radius=extent(rot,sz)
  local x=if main then 0 else sign*math.min(math.max(0,width-radius.X),7+radius.X+(serial*7)%14)
  local z=math.max(radius.Z+1,if main then 9 else 4+(serial*11)%16)
  local land=C(x,radius.Y+.045,z)*rot
  local a=p.Transparency
  table.insert(groups,{p=p,at=hit.at,home=home,land=land,alpha=a,side=sign,
   life=if board then .86 else .81+(serial%6)*.07,
   high=if board then 2.4 else 4+serial%7,back=if board then 3.42 else 1.24+(serial%10)*.22})
  p.Parent=stage
 end
 local function receive(hit)
  if budget<=0 then return end
  local ranked={}
  for _,p in hit.hits do
   local board=p.Name=="SignPart" or p:FindFirstChildWhichIsA("SurfaceGui")~=nil
   local span=math.max(p.Size.X,p.Size.Y,p.Size.Z)
   if not p.Parent or not p.Archivable or (not board and (span<.65 or p.Transparency>=.995)) then continue end
   local priority=if p.Name=="SignPart" then -1 elseif board then 0 elseif p:IsA("MeshPart") or p:IsA("UnionOperation") then 1 elseif p.Material==Enum.Material.Glass then 2 else 3
   local d=(p.Position-hit.cf.Position).Magnitude
   table.insert(ranked,{p=p,board=board,rank=priority,d=d,key=p:GetFullName()..tostring(p.CFrame)})
  end
  table.sort(ranked,function(a,b)
   if a.rank~=b.rank then return a.rank<b.rank end
   if a.d~=b.d then return a.d<b.d end
   return a.key<b.key
  end)
  local left=if hit.full then 36 else 6
  local perKind={}
  for _,r in ranked do
   if left==0 or budget==0 then break end
   -- Garder de la place pour la chute de l'enseigne et la ruine finale.
   local reserve=if hit.full then 0 elseif r.board then 24 else 28
   local quota=math.min(budget-reserve,left,(if hit.full then 12 else 4)-(perKind[r.rank] or 0))
   if quota<=0 then continue end
   local parts=split(r.p,hit,quota,r.board)
   for _,p in parts do launch(p,hit,r.board) end
   perKind[r.rank]=(perKind[r.rank] or 0)+#parts
   budget-=#parts left-=#parts
  end
  folder:SetAttribute("Torn",70-budget)
 end
 local function step(t,age)
  for _,g in groups do
   if g.done or t<g.at or (g.settled and age<g.back) then continue end
   if age>=g.back+.46 then g.p:Destroy() g.done=true continue end
   local u=math.clamp((t-g.at)/g.life,0,1)
   local fade=ease((age-g.back)/.46)
   local arc=4*u*(1-u)
   g.p.CFrame=frame*(g.home:Lerp(g.land,u)+V(0,arc*g.high-2.5*fade,0))*R(.48*arc,g.side*arc*.34,g.side*arc*.96)
   g.p.Transparency=g.alpha+(1-g.alpha)*fade
   g.settled=u==1
  end
 end
 return step,receive
end
