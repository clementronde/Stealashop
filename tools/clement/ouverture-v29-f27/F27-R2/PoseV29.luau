-- L-953. Centre et orientation de la boîte englobante du vrai gagnant.
-- base = le result.Base du film (position ET rotation), hauteur = win.sz.Y * sample.k.
-- age = elapsed - timeline.reveal. Avant révélation : aucun volume de gain.
return function(base,hauteur,age)
 if age<0 then return nil end
 local centre=base.Position+Vector3.new(0,hauteur*(.54+.045*math.exp(-age*5)),0)
 local espace=base.Rotation*CFrame.Angles(0,math.pi,0)
 local yaw=.125-.62*math.exp(-age*10)+.035*math.sin(age*2.7)
 local roll=.045*math.sin(age*14)*math.exp(-age*4)
 return CFrame.new(centre)*espace*CFrame.Angles(0,yaw,roll)*CFrame.Angles(0,math.rad(173),0)
end
