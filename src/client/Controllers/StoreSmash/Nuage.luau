-- F20. Turbulent core plus feathered edges and a built-in fallback.
local function ease(t) t=math.clamp(t,0,1) return t*t*(3-2*t) end
local function density(x,y,s)
 local n=math.noise
 local a=n(x*1.7,y*1.7,s)
 local b=n(3*x+.94*a,3*y-.38*a,s+1.23)
 local c=n(x*7+b,y*7-a,s+3.1)
 local fine=n(17*x+2*c,17*y+b,s+5.3)
 local d=.71-math.sqrt(x*x+y*y)+.235*a+.155*b+.056*c+.021*fine
 return d, .41*a+.35*b+.19*c+.06*fine
end
local function paint(img,n,seed)
 local rgba=buffer.create(n*n*4)
 for j=0,n-1 do for i=0,n-1 do
  local x,y=(i+.5)*2/n-1,(j+.5)*2/n-1
  local z,noise=density(x,y,seed)
  local mask=ease((z+.23)/.44)*ease((1-math.max(math.abs(x),math.abs(y)))/.145)
  local v=math.clamp(199+noise*124-28*y+18*ease((.23-z)/.22),125,255)
  local k=(i+j*n)*4
  buffer.writeu8(rgba,k,v)
  buffer.writeu8(rgba,k+1,math.min(255,v+1))
  buffer.writeu8(rgba,k+2,math.min(255,v+4))
  buffer.writeu8(rgba,k+3,255*mask)
 end end
 img:WritePixelsBuffer(Vector2.zero,Vector2.new(n,n),rgba)
 return Content.fromObject(img)
end
local function texture(seed)
 local n=128
 -- Fail before generating pixels when image permissions or memory are unavailable.
 local img=game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(n,n)})
 if not img then return nil end
 local ok,content=pcall(paint,img,n,seed)
 if not ok or not content then img:Destroy() return nil end
 return {image=img,content=content}
end
local images={}
local started=false
local function prepare()
 if started then return end
 started=true
 -- One shared cache per client. No scene references or work at require time.
 task.defer(function()
  for i,seed in {7.13,11.44,15.77} do
   if i>1 then task.wait() end
   local ok,img=pcall(texture,seed)
   if not ok or not img then break end
   table.insert(images,img)
  end
 end)
end
local function apply(d,entry)
 d.ColorMapContent=entry.content
end
return function(folder,frame,builders,wide,beats)
 prepare()
 if folder==nil then return end -- optional cloud() during scene setup
 local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
 beats=beats or require(script.Parent.Cadence)(1549)
 local crew=builders(folder,frame,beats)
 local rng=Random.new(202612)
 local layers={}
 local span=wide and 1 or .82
 folder:SetAttribute("FumeeTextures",#images)
 local function plane(name,x,y,z,w,h,opacity,color,b)
  local p=Instance.new("Part")
  p.Name=name p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
  p.Transparency=1 p.Size=V(.1,.1,.02) p.Parent=folder
  local d=Instance.new("Decal")
  d.Face=Enum.NormalId.Back
  if #images>0 and (name=="Densite" or name=="Volute" or name=="Coeur")
   and pcall(apply,d,images[#layers%#images+1]) then
   opacity*=name=="Volute" and .53 or .82
  else d.Texture="rbxasset://textures/particles/smoke_main.dds" end
  d.Transparency=1 d.Color3=Color3.fromHex(color) d.Parent=p
  local phase=rng:NextNumber(0,6.28)
  table.insert(layers,{p=p,d=d,x=x,y=y,z=z,w=w,h=h,b=b,alpha=opacity,phase=phase,spin=rng:NextNumber(-.24,.24),delay=.005*math.abs(x)+rng:NextNumber(0,.085)})
 end
 -- Dense inner wall covers the window, back-lit ridges drift up more slowly.
 for i=-2,2 do
  local x=span*11*i
  plane("Coeur",x,8,1+i*.12,30,31,1,"F3F2EF")
  plane("Ombre",x,6,2.1-i*.17,29,21,.93,"C1B5A8")
  plane("Volute",x-1,12+3*math.cos(i*2),3.7+i*.13,23,20,.89,"FFFBF5")
 end
 for i=-3,3 do
  plane("Remous",i*8.15*span,7+2*math.sin(4*i),5.2+.15*i,22,20,.89,"FFF7E8")
  plane("Sol",i*8*span,1.3,7+.14*i,24,12,.94,"EAE3D9")
 end
 for j=0,2 do
  for i=-2,2 do
   local x=(10.5*i+2*math.sin(1.7*i+j))*span
   plane("Densite",x,4+j*4.9,2.4+.22*j+i*.052,31,26,1,j==0 and "CBBCAA" or "F5ECDC")
   plane("Souffle",x,5+j*4.4,4.4+.22*j+i*.05,24,24,.92,j==1 and "DECEB5" or "FFFAED")
  end
 end
 for i=-1,1 do
  local x=i*15.8*span
  plane("Volute",x,14.4+(i==0 and 4 or 0),8.09+i*.07,27,22,.95,"FFF9E8")
  plane("Densite",x-1,9.3,8.35+i*.09,24,21,.9,"DFD7CC")
  plane("Coeur",x,11.1,8.61+i*.12,21,19,.9,"FAF6F1")
 end
 for _,b in beats do
  plane("Lisiere",b.x,b.y-2.3,11.95,15,7.7,.98,"FFFAF1",b)
  plane("PoussiereBasse",b.x+b.dir*1.1,b.y-3.85,11.87,10,5.7,.42,"EFE3D0",b)
  plane("Ceinture",b.x,b.y-1.6,12.12,12,5.7,.67,"F3E9D7",b)
  plane("Brume",b.x+.4*b.dir,b.y-1.28,12.21,10,5.4,.61,"FFF6EA",b)
  plane("Brume",b.x-.7*b.dir,b.y-1.47,12.5,12,5.9,.55,"EDE4D9",b)
  plane("Voile",b.x-b.dir*2,b.y-1.6,12.37,11,6.7,.87,"F6F1E9",b)
 end
 return function(age)
  crew(age)
  for _,q in layers do
   local t=age-q.delay
   local grow=ease(t/.31)
   local disperse=ease((age-4.28+.078*math.cos(q.phase)-.085*math.cos(q.x*.27))/.49)
   local u=q.phase+age*1.87
   local a=q.alpha*grow*(1-ease((disperse-.12)/.77))
   local drift=age*.29+math.sin(u)*2.34
   local x=q.x*(.52+.48*grow)+2.4*math.cos(u)+math.sign(q.x)*(12*disperse)
   local y=q.y+drift+disperse*(5+2*math.sin(u))
   local size=(.70+.30*grow)*(.99+.085*math.sin(u))*(1+.18*disperse)
   local roll=.27*math.sin(u*.63)+q.spin*age*.62
   if not q.b and q.z>8 then
    local crest=age*3.1+q.x*.27
    y+=2.46*math.sin(crest) x+=3.18*math.cos(crest) size*=1+.113*math.sin(crest+.6)
   end
   if q.b then
    local h=q.b.hits
    local cover=ease((age-h[1]+.35)/.2)*(1-ease((age-h[#h]-.13)/.37))
    local pulse=0
    for _,at in h do pulse+=math.sin(math.clamp((age-at)/.32,0,1)*math.pi) end
    a*=cover x=q.x+.54*q.b.dir+.57*math.sin(u)-q.b.dir*pulse*.83
    y=q.y-.89+.33*math.sin(u)+.32*pulse
    roll*=.24 size*=1+.12*pulse
   elseif q.p.Name=="Sol" then y=1+.8*math.sin(u)+disperse*2 roll*=.34
   end
   q.p.Size=V(math.max(.05,q.w*size),math.max(.05,q.h*size),.035)
   q.p.CFrame=frame*C(x,y,q.z)*R(0,0,roll)
   q.d.Transparency=1-math.clamp(a,0,1)
  end
 end
end
