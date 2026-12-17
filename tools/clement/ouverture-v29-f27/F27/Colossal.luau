-- F21. World-space fan, split pressure wave and ballistic streaks.
-- All allocations belong to parent. No tasks, camera changes or external assets.
local V,C=Vector3.new,CFrame
local sin,cos,pi=math.sin,math.cos,math.pi
local function smooth(x)
 x=math.clamp(x,0,1)
 return x*x*(3-2*x)
end
local function pulse(t,life)
 if t<0 or t>=life then return 0 end
 return smooth(t/.047)*(1-smooth(t/life))
end
local function radial(a,r)
 return V(cos(a)*r,sin(a)*r,0)
end
local gold=ColorSequence.new(Color3.fromRGB(255,253,202),Color3.fromRGB(255,151,23))
local frost=ColorSequence.new(Color3.fromRGB(246,255,255),Color3.fromRGB(58,219,255))
local white=ColorSequence.new(Color3.fromRGB(255,255,253),Color3.fromRGB(255,234,110))
local function beam(root,color,steps)
 local a,b=Instance.new("Attachment"),Instance.new("Attachment")
 a.Parent=root b.Parent=root
 local e=Instance.new("Beam")
 e.Enabled=false
 e.Attachment0=a e.Attachment1=b e.FaceCamera=true
 e.LightEmission=.47 e.LightInfluence=0 e.Color=color
 e.Segments=steps e.Parent=root
 return {a=a,b=b,e=e}
end
local function light(q,alpha,cache)
 local n=math.clamp(math.floor(alpha*32+.5),0,32)
 if q.n==n then return end
 q.n=n
 q.e.Enabled=n>0
 if n>0 then q.e.Transparency=cache[n] end
end
local function draw(q,from,to,w0,w1)
 q.a.Position=from q.b.Position=to
 q.e.Width0=w0 q.e.Width1=w1
end
local function bow(q,a,b,r,width)
 -- Cubic approximation of a circular arc. Attachments supply both tangents.
 local t0=V(-sin(a),cos(a),0)
 local t1=V(-sin(b),cos(b),0)
 q.a.CFrame=C.fromMatrix(radial(a,r),t0,Vector3.zAxis)
 q.b.CFrame=C.fromMatrix(radial(b,r),t1,Vector3.zAxis)
 local handle=4*r*math.tan((b-a)*.25)/3
 q.e.CurveSize0=handle q.e.CurveSize1=handle
 q.e.Width0=width q.e.Width1=.025*width
end
return function(parent)
 local root=Instance.new("Part")
 root.Name="CouronneColossale"
 root.Size=V(.1,.1,.1)
 root.Transparency=1 root.Anchored=true root.CastShadow=false
 root.CanCollide=false root.CanQuery=false root.CanTouch=false
 root.Parent=parent
 local ramp,flat={},{}
 for n=1,32 do
  local p=n/32
  ramp[n]=NumberSequence.new({
   NumberSequenceKeypoint.new(0,1-.42*p),
   NumberSequenceKeypoint.new(.16,1-p),
   NumberSequenceKeypoint.new(.62,1-.48*p),
   NumberSequenceKeypoint.new(1,1)})
  flat[n]=NumberSequence.new(1-p)
 end
 local rays,arcs,dust={},{},{}
 local rng=Random.new(20420)
 for side=0,1 do
  for j=-3,3 do
   local q=beam(root,j%2==0 and gold or white,7)
   q.angle=side*pi+j*.318+rng:NextNumber(-.056,.056)
   q.reach=rng:NextNumber(.47,.87)
   q.span=j%2==0 and .164 or .028
   table.insert(rays,q)
  end
  for k=1,3 do
   local q=beam(root,k==1 and white or k==2 and gold or frost,14)
   q.angle=side*pi q.layer=k
   table.insert(arcs,q)
  end
  for j=1,9 do
   local q=beam(root,j%3==0 and frost or white,1)
   q.angle=side*pi+({-.61,.03,.69})[math.ceil(j/3)]+rng:NextNumber(-.164,.164)
   q.delay=rng:NextNumber(0,.154)
   q.life=rng:NextNumber(.48,.97)
   q.depth=rng:NextNumber(-.084,.055)
   q.scale=rng:NextNumber(.64,1.42)
   table.insert(dust,q)
  end
 end
 local onset
 return function(t,kg,cf,centre,dist,size)
  if not onset then
   if kg<2500 then return end
   onset=t
  end
  if not root.Parent then return end
  local age=t-onset
  local final=kg>=10000
  local dt=t-9.98
  local release=final and smooth(dt/.065) or 0
  local drawIn=smooth((t-9.59)/.34)*(1-release)
  local strike=pulse(age,.57)+.45*pulse(t-8.39,.38)+(final and pulse(dt,.91) or 0)
  local strength=smooth(age/.088)*(1-.83*drawIn)*(1-.68*smooth((t-11.02)/.52))
  local depth=math.clamp(size.Magnitude*.36,.16*dist,.47*dist)
  local d=dist+depth
  root.CFrame=C.new(centre+cf.LookVector*depth)*cf.Rotation
  local r=d*(.239+.016*sin(age*3.1)+.043*strike-.047*drawIn+.047*release)
  for i,q in rays do
   local a=q.angle+age*.123+.052*sin(age*2.7+i)
   local length=d*q.reach*(.83+.31*strike+.18*release-.36*drawIn)
   local width=d*q.span*(.86+.73*strike+.37*release)
   draw(q,radial(a,r*.51),radial(a,length),.002*d,width)
   light(q,strength*(.61+.26*strike+.09*release),ramp)
  end
  for _,q in arcs do
   local k=q.layer
   local at=final and dt or (t>=8.39 and t-8.39 or age)
   local travel=1-(1-math.clamp(at/.71,0,1))^3
   local drift=.11*sin(2.93*age+k)
   local a=q.angle+drift+.236*math.sin(age*3.6+k)
   if k==1 then
    bow(q,a-1.10,a+.87,r,.007*d*(1+.56*strike))
    light(q,.78*strength,flat)
   elseif k==2 then
    bow(q,a+1.16,a-.93,r+.018*d,.038*d*(1+.54*release))
    light(q,.52*strength,flat)
   else
    bow(q,a-1.25,a+1.21,d*(.18+.467*travel),d*(.008+.025*(1-travel)))
    light(q,pulse(at,.81)*(final and 1 or .52),flat)
   end
  end
  for _,q in dust do
   local since=final and dt or (t>=8.39 and t-8.39 or age)
   local u=(since-q.delay)/q.life
   if u<=0 or u>=1 then
    light(q,0,flat)
   else
    local v=1-(1-u)^2
    local a=q.angle+.115*v
    local reach=(.153+(.34+.096*release)*v*q.scale)*d
    local tail=(.009+.066*(1-u)^2)*d*q.scale
    local dz=V(0,-.077*d*u*u,d*q.depth*v)
    draw(q,radial(a,reach-tail)+dz,radial(a,reach)+dz,.0003*d,.006*d*q.scale)
    light(q,(.78+.22*release)*smooth(u/.10)*(1-smooth((u-.38)/.62)),flat)
   end
  end
 end
end
