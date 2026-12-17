-- Independent cosmetic sequence. All clients consume the server's chosen poses.
local pattern={
 {dir= 1,x=-15,y=4.2,angle=41,hits={.61,.94}},
 {dir=-1,x= 13,y=10.4,angle=48,hits={1.14,1.31}},
 {dir= 1,x=-8,y=9.0,angle=31,hits={1.63,1.96}},
 {dir=-1,x=16,y=3.7,angle=37,hits={2.21,2.38}},
 {dir= 1,x=-17,y=6.9,angle=51,hits={2.64,2.87}},
 {dir=-1,x=9,y=11.2,angle=39,hits={3.08,3.24}},
 {dir= 1,x=-10,y=4.2,angle=26,hits={3.64,3.81,3.975}},
 {dir=-1,x=10,y=5.0,angle=34,hits={4.12,4.274}},
}
return function(seed)
 local rng=Random.new(seed)
 local rows={}
 local tools={'hammer','drill','axe','saw'}
 for i=4,2,-1 do local j=rng:NextInteger(1,i) tools[i],tools[j]=tools[j],tools[i] end
 local mirrored=rng:NextInteger(0,1)==1 and -1 or 1
 local flipY=rng:NextInteger(0,1)==1
 local last={}
 local prior
 for i,v in pattern do
  local dir=v.dir*mirrored
  local high=(v.y>7)~=flipY
  local y=high and rng:NextNumber(8.7,13.3) or rng:NextNumber(3.2,6)
  local x=-dir*rng:NextNumber(9.25,17.1)
  if i>6 then x=-dir*rng:NextNumber(8.4,11.8) y=i==7 and 4 or 8.5 end
  local best,margin=0,-1
  for _=1,16 do
   local candidate=rng:NextInteger(11,63)
   local score=math.min(math.abs(candidate-(last[dir] or -90)),math.abs(candidate-(prior or -90)))
   if score>margin then best,margin=candidate,score end
   if score>=17 then break end
  end
  last[dir]=best prior=best
  local times={}
  local dt=rng:NextNumber(-.016,.016)
  for j,h in v.hits do
   times[j]=i>=7 and h or h+dt+rng:NextNumber(-.009,.009)
  end
  rows[i]={tool=tools[({1,2,3,4,2,1,4,3})[i]],dir=dir,x=x,y=y,angle=best,hits=times,yaw=rng:NextNumber(-.22,.31),depth=rng:NextNumber(9.84,10.6),reach=rng:NextNumber(3.7,6.1)}
 end
 return rows
end
