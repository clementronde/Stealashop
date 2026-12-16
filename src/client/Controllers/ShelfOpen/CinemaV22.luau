-- ADAPT L-912 (6) : module du jeu. Copie conforme de tools/clement/colis_ouverture_v22_demo.luau, validée par Clément le
-- 15/12 : commit 974707dd0d9b938c34b38f788e8af71a2d5b521e, blob git 380283610f0c50cd9f9769e972566b3392bd159c, SHA-256 (fins de
-- ligne LF) 6a07037b4dc98f8bff24ef482d8d3146de6e9a823cb343537aa52d2c2981d2b4. Toute ligne hors d'un bloc « ADAPT L-912 » est
-- la sienne (banc cinemav22, qui déclare aussi chaque bloc) ; dans un bloc, les lignes « --| » sont les siennes, les autres
-- les remplacent. options.reference (CinemaV22Scene.Reference) rejoue ses trois films avec ses données (supérette, tirages de
-- tournage) pour comparer démo et jeu. Branché par ShelfOpen/CinemaV22Scene (RevealController).
--!nocheck
-- FIN ADAPT
-- VFX-011 · v15c · séquence de révélation en Edit, supérette DEV.
-- Coller une fois avec DRY_RUN = true. Installe les commandes et valide les données.
-- _G.VFX015_DEMO("Commun") / "Or" / "Grosse". {} en deuxième argument désactive la simulation.
-- _G.VFX015_TAP() utilise la même horloge. _G.VFX015_ETAT() / _G.VFX015_ARRET().
-- Seul Workspace/_PROTO_VFX011_ASTRA/V15 est créé puis retiré.
-- L-912 : en production, Cantin valide les entrées et effectue le tirage sur le serveur.
local BONUS={PERFECT=2,GOOD=1} -- V0, unités de New.HitLuck.Step
-- Mesures v2 du 13/12 à la rupture, en studs, selon la caisse de départ.
local LARGEURS={Common=3.20,Uncommon=10.04,Rare=10.86,Epic=10.92,Legendary=11.70,Mythic=11.94,Secret=12.36}
local QTE={perfect=100,good=200,decalage=0,preavis=36}
-- Les neuf rangs renvoient à la sélection SON-010 du 14/12.
local PRISES={
    1, -- Nappe
    1, -- Grondement
    1, -- Cœur
    1, -- Tic
    1, -- Grave de révélation
    1, -- Matière de révélation
    1, -- Mutation
    1, -- Poids
    1, -- Verrou
}
-- ADAPT L-912 (5) : Studio seulement (essai à blanc)
--| local DRY_RUN = true
-- FIN ADAPT
local CAS="Commun"
local CADRE=nil
-- ADAPT L-912 (5) : dossier local du client à la place du dossier _PROTO_ de Workspace
--| local NOM = "_PROTO_VFX011_ASTRA"
local NOM = "CinemaV22"
-- FIN ADAPT
local UI = NOM .. "_UI"
-- ADAPT L-912 (5) : Studio seulement (DEV en Edit)
--| local function verifierDev()
--|     assert(game.PlaceId==131580149465482 and game:GetService("RunService"):IsEdit(),"DEV en Edit uniquement")
--| end
--| verifierDev()
-- FIN ADAPT
local catalogue={
    {cle="Nappe",
        {id=9040554805,nom="Throb Pounders Rise 1",auteur="APMOfficial",duree=10.39673,depart=0,pic=0.8637,centre=2047,bas=0.143,amorce=3.3277,queue=8.7989},
        {id=1846131529,nom="Visual Support E1",auteur="APMOfficial",duree=10.24143,depart=0,pic=0.8542,centre=1017,bas=0.274,amorce=0.1454,queue=9.0822},
        {id=9043335213,nom="SWELL 10",auteur="APMOfficial",duree=10.24000,depart=0,pic=0.9093,centre=1087,bas=0.025,amorce=0.7867,queue=7.8836}
    },
    {cle="Grondement",
        {id=9114343503,nom="Energy Presence 6 (SFX)",auteur="ProSoundEffects",duree=6.54933,depart=1.49,pic=0.6934,centre=559,bas=0.912,amorce=0.9533,queue=5.1693},
        {id=9125546261,nom="Energy By Synth Drone Deep Pulsing Sub Rumbl (SFX)",auteur="ProSoundEffects",duree=4.37333,depart=1.43,pic=0.5253,centre=483,bas=0.919,amorce=1.3577,queue=3.0157},
        {id=9043355570,nom="ONE SHOT-LOW DRONE 05",auteur="APMOfficial",duree=7.18367,depart=0.05,pic=0.8984,centre=560,bas=0.589,amorce=0.0891,queue=3.3492}
    },
    {cle="Coeur",
        {id=1839090417,nom="Heart Beat OL",auteur="APMOfficial",duree=5.77306,depart=0.333,pic=0.9035,centre=679,bas=0.893,amorce=0.3589,queue=5.7689},
        {id=9119879867,nom="Synth Whomps 9 (SFX)",auteur="ProSoundEffects",duree=0.94310,depart=0.004,pic=0.2416,centre=674,bas=0.894,amorce=0.0296,queue=0.2619},
        {id=9113535176,nom="Body Slam Low End Thump 1 (SFX)",auteur="ProSoundEffects",duree=1.25717,depart=0,pic=0.6541,centre=511,bas=0.853,amorce=0.0138,queue=0.4580}
    },
    {cle="Tick",
        {id=15675032796,nom="Roblox_UI_Small_Click",auteur="Roblox",duree=.133396,depart=0,pic=.34},
        {id=15675059323,nom="Roblox_UI_Bright_Click",auteur="Roblox",duree=0.37102,depart=0,pic=0.5058,centre=2278,bas=0.068,amorce=0.0024,queue=0.0777},
        {id=9119981676,nom="Temple Blocks Impact Some Double Hits 21 (SFX)",auteur="ProSoundEffects",duree=0.47719,depart=0,pic=0.3092,centre=1000,bas=0.008,amorce=0.0071,queue=0.0908}
    },
    {cle="RevGrave",
        {id=1837830360,nom="BOOM-Simple Ambient Thump 08",auteur="APMOfficial",duree=3.78828,depart=0,pic=0.9084,centre=569,bas=0.856,amorce=0.0205,queue=2.5365},
        {id=9125401684,nom="Boom Impact Deep Distant Thumping Hits Boomi (SFX)",auteur="ProSoundEffects",duree=2.93038,depart=0,pic=0.7047,centre=599,bas=0.818,amorce=0.0205,queue=2.3044},
        {id=9038129641,nom="Ghosting The Machine Boom",auteur="APMOfficial",duree=4.38857,depart=0.105,pic=0.8558,centre=488,bas=0.882,amorce=0.1382,queue=2.5407}
    },
    {cle="RevMatiere",
        {id=15675043410,nom="Roblox_UI_Tonal_Stinger",auteur="Roblox",duree=1.47185,depart=0,pic=0.5057,centre=995,bas=0.083,amorce=0.0075,queue=0.7196},
        {id=1848272916,nom="Twisted Escapade - Hit",auteur="APMOfficial",duree=2.59084,depart=0.002,pic=0.9345,centre=2075,bas=0.290,amorce=0.0167,queue=1.1426},
        {id=15675085146,nom="Roblox_UI_Indicator",auteur="Roblox",duree=3.37208,depart=0.07,pic=0.5045,centre=1652,bas=0.069,amorce=0.0920,queue=1.3835}
    },
    {cle="Mutation",
        {id=9117886252,nom="Power Up Sweeteners 12 (SFX)",auteur="ProSoundEffects",duree=1.10242,depart=0.012,pic=0.5427,centre=1309,bas=0.479,amorce=0.0368,queue=0.5617},
        {id=9117886786,nom="Power Up Sweeteners 17 (SFX)",auteur="ProSoundEffects",duree=1.94150,depart=0.013,pic=0.5386,centre=950,bas=0.576,amorce=0.0410,queue=0.9572},
        {id=9117886560,nom="Power Up Sweeteners 15 (SFX)",auteur="ProSoundEffects",duree=1.12019,depart=0.008,pic=0.5233,centre=973,bas=0.531,amorce=0.0320,queue=0.4577}
    },
    {cle="Poids",
        {id=9119669380,nom="Suction Pop 4 (SFX)",auteur="ProSoundEffects",duree=0.47323,depart=0,pic=0.3292,centre=1633,bas=0.027,amorce=0.0119,queue=0.1246},
        {id=16480568611,nom="Audio/Roblox_Pinball_Bumper_Soft_Click_02",auteur="Roblox",duree=0.69273,depart=0,pic=0.7048,centre=1985,bas=0.238,amorce=0.0128,queue=0.1804},
        {id=9119976507,nom="Temple Blocks Impact Single Soft Strikes 6 (SFX)",auteur="ProSoundEffects",duree=0.72531,depart=0,pic=0.2503,centre=1037,bas=0.008,amorce=0.0120,queue=0.0576}
    },
    {cle="Impact",
        {id=9120794340,nom="Wood Bang Bang On Wood Box Hollow 14 (SFX)",auteur="ProSoundEffects",duree=1.42933,depart=0.12,pic=0.6610,centre=607,bas=0.844,amorce=0.1477,queue=0.8625},
        {id=9114304068,nom="Elevator Door Knock 9 (SFX)",auteur="ProSoundEffects",duree=2.02667,depart=0.245,pic=0.5536,centre=1407,bas=0.437,amorce=0.2670,queue=0.8207},
        {id=9113535098,nom="Body Slam 2 (SFX)",auteur="ProSoundEffects",duree=1.21933,depart=0,pic=0.6614,centre=1106,bas=0.474,amorce=0.0172,queue=0.8208}
    }
}
-- ADAPT L-912 (5) : Studio seulement (séance de la barre de commande, _G)
--| local precedent=_G.VFX015_SESSION
--| assert(not precedent or not precedent.occupe,"Attendre la fin du film")
-- FIN ADAPT
local seance={occupe=false,annule=false,etat="Prêt",mesures={}}

local function juger(ms)
    local ecart=math.abs(ms-QTE.decalage)
    if ecart<=QTE.perfect then return "PERFECT" end
    if ecart<=QTE.good then return "GOOD" end
    return nil
end
local function bancTaps(temps)
    local oracle="-----GGGGGGGGGGPPPPPPPPPPPPPPPPPPPPPGGGGGGGGGG-----"
    local n=0
    for _,f in temps do
        for i=1,51 do
            local t=f/30+(i-26)*.01
            local verdict=juger(math.round((t-f/30)*1000000)/1000)
            assert((verdict and verdict:sub(1,1) or "-")==oracle:sub(i,i),"QTE "..i)
            n+=1
        end
    end
    return n
end
local function montage(mode)
    local q=table.clone(mode)
    q.pose=15
    q.ombre=q.eclat+q.profils[#q.profils]
    q.couleur=q.ombre+11
    q.nom=q.couleur+11
    q.pesee=q.nom+12
    q.paliers={}
    q.tirage=(q.annonce or q.eclat-5)-1
    if q.evenement then
        q.gel=q.pesee+74
        q.reprise=q.gel+31
        for i,d in {11,22,34,45} do q.paliers[i]=q.reprise+d end
        q.fixe=q.reprise+57
        q.blanc=q.fixe+13
        q.mutation=q.blanc+6
        q.taille=q.mutation+19
        q.pause=q.taille+18
    elseif q.annonce then
        q.paliers={q.pesee+17}
        q.fixe=q.pesee+34
        q.blanc=q.fixe+7
        q.mutation=q.blanc+7
        q.pause=q.mutation+13
    else
        q.pause=q.pesee+12
    end
    q.hud=q.pause+30
    q.fin=q.hud+10
    return q
end
-- Les graines de tournage reproduisent les tirages, jamais de gain imposé.
local plans={
    Commun={graines={4,3958,1},forts={54,90,126},sol=137,eclat=197,
        profils={0,7,18},
        bois={{21,25},{37,41},{48,50},{54,56}}},
    Or={graines={3811,3921,3},forts={60,105,150},sol=161,annonce=218,eclat=238,
        profils={0,3,6,10,12,15,20,26,33,43,56},
        bois={{22,25},{37,40},{47,49},{51,53},{68,70}}},
    Grosse={graines={926,1630,143},forts={66,141,216},
        sol=234,evenement=264,second=306,annonce=374,eclat=392,
        profils={0,2,4,6,10,12,15,21,25,33,43,55},
        bois={{19,25},{38,42},{45,49},{61,65},{69,73}}},
}
local function film(options)
-- ADAPT L-912 (5) : Studio seulement (DEV en Edit)
--|     verifierDev()
-- FIN ADAPT
    local cas=options.rarete or CAS
    local q=montage(assert(plans[cas],"Cas inconnu"))
-- ADAPT L-912 (3) : colis du rayon ouvert (1re rareté du plan du serveur) au lieu du colis Commun de la démo
--|     q.boite="Common"
    q.boite=if options.reference then "Common" else options.boite
-- FIN ADAPT
    local orFin=cas=="Or"
    local grand=cas=="Grosse"
    local SONS_CHOISIS={}
    for n,g in catalogue do SONS_CHOISIS[g.cle]=assert(g[PRISES[n]],g.cle) end
    SONS_CHOISIS.Compteur=SONS_CHOISIS.Tick
    local EQ_AIGUS=-5
local R = game:GetService("ReplicatedStorage")
local A, S = R.Assets, R.Shared
local C = S.Config
local U, W, raretes = require(C.Unbox), require(C.Weight), require(C.Rarities)
local items, plan, odds = require(C.Items), require(S.UnboxPlan), require(S.ItemOdds)
local rayon = require(C.ShelfOpen)
local N, V, K, cine = U.New, U.RevealVfx, U.Crate, U.Cinema

local function sat(x) return math.clamp(x,0,1) end
local function out(x) return 1-(1-sat(x))^3 end
local function doux(x) x=sat(x) return x*x*(3-2*x) end
local function courbe(points,t)
    for i=2,#points do
        local a,b = points[i-1],points[i]
        if t<=b[1] then return a[2]+(b[2]-a[2])*sat((t-a[1])/(b[1]-a[1])) end
    end
    return points[#points][2]
end
    local ItemWeight=require(S.ItemWeight)
local function modele(id)
    local f=assert(items.ById[id],id)
    assert(not f.OutOfDraw and not f.Exclusive and not f.TutorialOnly,id)
    return assert(A.Items:FindFirstChild(f.Asset,true),f.Asset)
end
local mutations=require(C.Mutations)

    local tiers=require(S.LuckTiers)
    local display=require(C.DisplaySize)
    local boitesJeu=require(C.ShelfBoxes)
-- ADAPT L-912 (4) : la LUCK part de la vraie luck de l'ouverture avant le crochetage (serveur), montrée à l'échelle de la zone
--|     local baseChance=rayon.LuckTable[1].Luck
    local baseChance=if options.reference then rayon.LuckTable[1].Luck else options.depart
-- FIN ADAPT
    local hit=N.HitLuck
    local function chanceSon(luck)
        local n=sat((luck/baseChance-1)/hit.MaxBonus)
        return .8*2^n,.24+.31*n,11-6*n
    end
    local function poidsSon(kg)
        local n=sat(math.log(kg/W.Min)/math.max(.0001,math.log(q.poids/W.Min)))
        return .79*2^(.85*n),.24+.28*n
    end
    local verdicts=bancTaps(q.forts)
    local fiche,classe,mutation,coteJeu,gain
    local marches,pool,serie,couleurs={},{},{},{}
    for _,f in items.List do
-- ADAPT L-912 (2) : index de la zone de l'objet tiré (magasin du joueur) au lieu de la zone 1 ; « 1 IN » montré à l'échelle de la zone
--|         if f.Zone==1 and f.DrawWeight>0 and not f.Exclusive and not f.OutOfDraw and not f.TutorialOnly then
--|             local val=odds.OneIn(f.Id,{})
--|             if val and A.Items:FindFirstChild(f.Asset,true) then
--|                 table.insert(pool,{id=f.Id,rare=f.Rarity,cote=val,fab=f})
        if f.Zone==(if options.reference then 1 else options.zone) and f.DrawWeight>0 and not f.Exclusive and not f.OutOfDraw and not f.TutorialOnly then
            local val=odds.OneIn(f.Id,{})
            if val and A.Items:FindFirstChild(f.Asset,true) then
                table.insert(pool,{id=f.Id,rare=f.Rarity,cote=if options.reference then val else options.vue1in(val),fab=f})
-- FIN ADAPT
            end
        end
    end
    table.sort(pool,function(a,b) return a.cote<b.cote end)
    assert(#pool>0)
-- ADAPT L-912 (3) : le résultat du serveur (objet, poids, mutation d'effet) au lieu du tirage de tournage
--|     local function tirer(luck)
--|         local rng=Random.new(q.graines[1])
--|         local w=assert(boitesJeu.ContentWeights(q.boite,luck,1))
--|         local liste,total={},0
--|         for r,v in w do if v>0 then table.insert(liste,r) total+=v end end
--|         table.sort(liste)
--|         local reste=rng:NextNumber()*total
--|         local choix=liste[#liste]
--|         for _,r in liste do reste-=w[r] if reste<=0 then choix=r break end end
--|         local item=assert(items.Pick(1,choix,rng))
--|         local kg=ItemWeight.Roll(Random.new(q.graines[2]),luck)
--|         local effet=mutations.Roll(Random.new(q.graines[3]),luck)
--|         return item,kg,effet and effet.Effect
--|     end
    local function tirer(luck)
        if not options.reference then
            return assert(items.ById[options.objet],options.objet),options.poids,options.effet
        end
        local rng=Random.new(q.graines[1])
        local w=assert(boitesJeu.ContentWeights(q.boite,luck,1))
        local liste,total={},0
        for r,v in w do if v>0 then table.insert(liste,r) total+=v end end
        table.sort(liste)
        local reste=rng:NextNumber()*total
        local choix=liste[#liste]
        for _,r in liste do reste-=w[r] if reste<=0 then choix=r break end end
        local item=assert(items.Pick(1,choix,rng))
        local kg=ItemWeight.Roll(Random.new(q.graines[2]),luck)
        local effet=mutations.Roll(Random.new(q.graines[3]),luck)
        return item,kg,effet and effet.Effect
    end
-- FIN ADAPT
    local H=q.eclat/30
    local fin=q.fin/30
-- ADAPT L-912 (2) : scène posée au sol de l'allée du magasin où le joueur ouvre le colis (au lieu de la supérette écrite en dur) ;
-- la pièce modèle des panneaux, fragments et repères est une Part neuve aux réglages de FridgeShelf_1 (bloc SmoothPlastic)
--|     local interieur=workspace.Map.Zone_1.STORE_Z1_Superette.Interior
--|     local rayonReel=interieur.RayonsMuraux.RayonMural_2
--|     local sol=interieur.FloorShop
--|     local ancrage=rayonReel:GetPivot().Position
--|     local base=CFrame.new(ancrage.X+7.5,sol.Position.Y+sol.Size.Y*.5,ancrage.Z+6.6)*CFrame.Angles(0,-math.pi/2,0)
    local interieur=if options.reference then workspace.Map.Zone_1.STORE_Z1_Superette.Interior else {FridgeShelf_1=Instance.new("Part")}
    local base=options.base
    if options.reference then
        local rayonReel=interieur.RayonsMuraux.RayonMural_2
        local sol=interieur.FloorShop
        local ancrage=rayonReel:GetPivot().Position
        base=CFrame.new(ancrage.X+7.5,sol.Position.Y+sol.Size.Y*.5,ancrage.Z+6.6)*CFrame.Angles(0,-math.pi/2,0)
    else
        interieur.FridgeShelf_1.Material=Enum.Material.SmoothPlastic
    end
-- FIN ADAPT

    local statut=string.format("%s · %d tests · index au tirage · %.3f s",cas,verdicts,fin)
    if options.sec then return statut end
local racine=workspace:FindFirstChild(NOM)
if not racine then
    racine=Instance.new("Folder")
    racine.Name=NOM
    racine.Parent=workspace
end
local ancien=racine:FindFirstChild("V15")
assert(not ancien,"V15 déjà active")
-- ADAPT L-912 (1) : écran sous le PlayerGui du joueur au lieu de CoreGui
--| local core=game:GetService("CoreGui")
local core=game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
-- FIN ADAPT
local cam=workspace.CurrentCamera
local vue=options.cadre or CADRE or cam.ViewportSize
local decalage=(cam.ViewportSize-vue)*.5
assert(decalage.X>=0 and decalage.Y>=0,"Cadre plus grand que la vue de Studio")
local avant,fov=cam.CFrame,cam.FieldOfView
assert(not core:FindFirstChild(UI),"Cadrage déjà en cours")
assert(not ancien or not ancien:FindFirstChild(UI,true),"Attendre la libération de la photo")
local function nouveau(cl,nom,parent)
    local o=Instance.new(cl)
    o.Name=nom
    o.Parent=parent
    return o
end
local banc=nouveau("Folder","V15",nil)
banc:SetAttribute("VFX011","Astra15")
banc:SetAttribute("Essai",statut)
local function copie(o,parent,rig)
    local m=assert(o:Clone())
    local tous=m:GetDescendants()
    table.insert(tous,m)
    for _,x in tous do
        if x:IsA("LuaSourceContainer") or x:IsA("Highlight") or x:IsA("Sound")
            or x:IsA("Light") or x:IsA("ParticleEmitter") or x:IsA("Beam") or x:IsA("Trail")
            or x:IsA("LayerCollector") or x:IsA("ProximityPrompt") then
            x:Destroy()
        else
            for _,tag in x:GetTags() do x:RemoveTag(tag) end
            if x:IsA("BasePart") then
                x.Anchored=not rig or x.Name=="HumanoidRootPart"
                x.CanCollide=false
                x.CanTouch=false
                x.CanQuery=false
                if x.Material==Enum.Material.Neon then x.Material=Enum.Material.SmoothPlastic end
            end
        end
    end
    m.Parent=parent
    return m
end
-- Masquer uniquement les anciennes doublures signées dans le même prototype.
local masque={}
local ecran,actif
local voix={}
local busFinal
local function restaurer()
    -- Même en cas d'erreur, couper seulement après extinction du bus.
    if busFinal and busFinal.Parent and busFinal.Volume>0 and next(voix) then
        local fondu=game:GetService("TweenService"):Create(busFinal,TweenInfo.new(.095),{Volume=0})
        fondu:Play()
        fondu.Completed:Wait()
    end
    for _,v in voix do
        v.f.Volume=0
        v.p:Stop()
    end
    table.clear(voix)
    if ecran then ecran:Destroy() ecran=nil end
    for p,a in masque do if p.Parent then p.LocalTransparencyModifier=a end end
    seance.tap=nil
    banc:Destroy()
    if not actif then return end
    actif=false
-- ADAPT L-912 (5) : caméra d'Edit (Fixed) ; en jeu, RevealController rend la caméra du joueur après le film (options.hote : le film ne rend que le champ de vision, RevealController rend type, sujet et place dans la même image)
--|     cam.CFrame,cam.FieldOfView,cam.CameraType=avant,fov,Enum.CameraType.Fixed
--|     task.delay(1,function()
--|         if workspace.CurrentCamera==cam and seance.banc==banc and not actif then
--|             cam.CameraType=Enum.CameraType.Fixed
--|         end
--|     end)
    if options.hote then cam.FieldOfView=fov else cam.CFrame,cam.FieldOfView=avant,fov end
-- FIN ADAPT
end
    local function jouer()
    local boites=nouveau("Folder","Colis",banc)
    local objets=nouveau("Folder","Objets",banc)
    local fx=nouveau("Folder","Effets",banc)
    local sons=nouveau("Folder","Son",banc)
-- ADAPT L-912 (3) : modèle du colis ouvert (zone du colis du rayon, options.modele) au lieu de BOX_<Rareté> ; largeur visée de sa rareté inchangée
--|         local box=copie(A.Boxes["BOX_"..q.boite],boites)
        local box=copie(if options.reference or not options.modele then A.Boxes["BOX_"..q.boite] else options.modele,boites)
-- FIN ADAPT
        local haut,cible=LARGEURS[q.boite]*box:GetExtentsSize().Y/(1.08*box:GetExtentsSize().X),1.08
    local ancre=copie(interieur.FridgeShelf_1,fx)
    ancre.Name="Origine"
    ancre.Transparency=1
    ancre.Size=Vector3.one*.1
    ancre.CFrame=base
    -- FX_Clover_Single, Decal 127876663591185. La texture vient du DEV.
    local unique=A.FX.FX_Event_Cloverfall.RainCell.Clover_Main.Texture
    local trefle=copie(A.UI.BB_ShelfOpen.Row.LuckIcon,nil)
    trefle.Name="TrefleUnique"
    trefle.Image=unique
    trefle.BackgroundTransparency=1
    trefle.Size=UDim2.fromOffset(70,70)
    trefle.ScaleType=Enum.ScaleType.Fit
    trefle.AnchorPoint=Vector2.new(.5,.5)
    -- Le trèfle reste lisible devant les rayons du palier, même en mode Sibling.
    local premierPlan=nouveau("ImageLabel","Feuille",trefle)
    premierPlan.Image=unique
    premierPlan.BackgroundTransparency=1
    premierPlan.Size=UDim2.fromScale(1,1)
    premierPlan.ZIndex=math.max(trefle.Halo.ZIndex,trefle.Rays.ZIndex)+1
    trefle.ImageTransparency=1
    local pre={trefle,premierPlan}
    local sortieAudio=nouveau("AudioDeviceOutput","Sortie",sons)
    local analyseur=nouveau("AudioAnalyzer","Mesure",sons)
    analyseur.SpectrumEnabled=true
    local bus=nouveau("AudioFader","MixOuverture",sons)
    local function relier(a,b)
        local fil=nouveau("Wire","Liaison",sons)
        fil.SourceInstance=a
        fil.TargetInstance=b
    end
    -- SON-010 : les tics et la nappe montent en hauteur, donc en brillance. Léger filtre d'aigus sur le bus (0 pour le couper).
    local aigus=nouveau("AudioEqualizer","Aigus",sons)
    aigus.LowGain=0
    aigus.MidGain=0
    aigus.HighGain=EQ_AIGUS
    relier(bus,aigus)
    busFinal=nouveau("AudioFader","SortieGenerale",sons)
-- ADAPT L-912 (1) : réglage du joueur au lieu de la séance de Studio : volume SOUND EFFECTS (SfxVolume) sur le bus final du film (options.volume), la démo jouant hors de ses groupes de sons
--|     busFinal.Volume=options.muet and 0 or 1
    busFinal.Volume=options.muet and 0 or (options.volume or 1)
-- FIN ADAPT
    relier(aigus,busFinal)
    relier(busFinal,sortieAudio)
    relier(aigus,analyseur)
    local lecteurs,portes,analyse={},{},{}
    local bandes={Grondement="grave",Coeur="grave",Impact="grave",RevGrave="grave",PoidsFort="grave",
        Nappe="milieu",Poids="attaque",Chance="attaque",Tick="attaque",Compteur="attaque",TickFinal="attaque",RevMatiere="attaque"}
    local SOURCES={}
    SONS_CHOISIS.Harmonie=SONS_CHOISIS.Nappe
    bandes.Harmonie="milieu"
    for k in SONS_CHOISIS do SOURCES[k]=k end
    for cle,nomSon in SOURCES do
        local p=nouveau("AudioPlayer",cle,sons)
        local choisi=SONS_CHOISIS[cle]
        if choisi then
            p.Asset="rbxassetid://"..choisi.id
        end
        p.Volume=0
        p.PlaybackSpeed=1
        local porte=nouveau("AudioFader","Fondu_"..cle,sons)
        porte.Volume=0
        portes[cle]=porte
        local eq=nouveau("AudioEqualizer","Bande_"..cle,sons)
        local bande=bandes[cle]
        if bande=="grave" then eq.MidGain=-12 eq.HighGain=-24
        elseif bande=="milieu" then eq.LowGain=-12 eq.HighGain=-10
        elseif bande=="attaque" then eq.LowGain=-14
        end
        relier(p,porte)
        relier(porte,eq)
        analyse[cle]=nouveau("AudioAnalyzer","Sonde_"..cle,sons)
        analyse[cle].SpectrumEnabled=false
        relier(porte,analyse[cle])
        relier(eq,bus)
        lecteurs[cle]=p
        table.insert(pre,p)
    end
    local function point(n,x,y,z)
        local at=nouveau("Attachment",n,ancre)
        at.Position=Vector3.new(x,y,z)
        return at
    end
    local function trait(n)
        local b=nouveau("Beam",n,fx)
        b.Attachment0=point(n.."A",0,0,0)
        b.Attachment1=point(n.."B",0,0,0)
        b.FaceCamera=true
        b.LightEmission=1
        b.LightInfluence=0
        b.Segments=10
        b.Enabled=false
        table.insert(pre,b)
        return b
    end
    local rayonsCoffre={}
    for i=1,3 do rayonsCoffre[i]=trait("Echappee") end
    local gerbes={}
    local function sourceFx(objet,at)
        local e=objet:Clone()
        e.Enabled=false
        e.Drag=9
        e.Rate=0
        e.Parent=at
        table.insert(pre,e)
        return e
    end
    for _,i in {-1,1} do
        local fumee=sourceFx(A.FX.FX_Unbox_Chips:FindFirstChild("ChipDust",true),point("Poussiere",i,1,0))
        gerbes[i]={fumee=fumee}
    end
    local etoiles=sourceFx(A.FX.FX_Unbox_SuperLuck.Root.Burst.Stars,point("Etincelles",0,1,0))
    -- Roqer : attaque fine, expansion puis extinction, avec un double sombre en retrait.
    etoiles.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.026),
        NumberSequenceKeypoint.new(.09,.165),NumberSequenceKeypoint.new(.34,.094),NumberSequenceKeypoint.new(1,0)})
    etoiles.Lifetime=NumberRange.new(.28,.65)
    etoiles.SpreadAngle=Vector2.new(160,160)
    etoiles.Speed=NumberRange.new(8.5,17)
    etoiles.Drag=11
    etoiles.Acceleration=Vector3.new(0,-5,0)
    etoiles.Brightness=3.2
    etoiles.Transparency=NumberSequence.new(.04,1)
    etoiles.LightEmission=.88
    etoiles.LightInfluence=0
    local double=sourceFx(etoiles,point("Contreforme",0,1,0))
    double.Brightness=.24
    double.ZOffset=-.12
    double.Drag=10
    double.Lifetime=NumberRange.new(.31,.72)
    double.LightEmission=0
    double.Transparency=NumberSequence.new(.22,1)
    local coeur=sourceFx(etoiles,point("Coeur",0,1,0))
    coeur.ZOffset=.12
    coeur.Speed=NumberRange.new(3,5)
    coeur.Lifetime=NumberRange.new(.075)
    coeur.Size=NumberSequence.new(.46,0)
    coeur.Color=ColorSequence.new(Color3.new(1,1,1))
    coeur.LightEmission=1
    coeur.Brightness=55
    local onde=sourceFx(A.FX.FX_Unbox_Chips:FindFirstChild("ChipDust",true),point("Contact",0,.66,0))
    onde.Texture="rbxasset://textures/particles/smoke_main.dds"
    onde.LightEmission=1
    onde.Size=NumberSequence.new(1.1,1.55)
    onde.Speed=NumberRange.new(0)
    onde.Lifetime=NumberRange.new(.10)
    onde.Transparency=NumberSequence.new(.19,1)
    box:ScaleTo(box:GetScale()*haut/box:GetExtentsSize().Y)
    local repos=box:GetPivot()
    local taille=box:GetExtentsSize()
    local corps=box.Body
    local corpsSize=corps.Size
    local bord=repos:PointToObjectSpace(corps.Position)+Vector3.new(0,corpsSize.Y/2,corpsSize.Z/2)
    local largeur=taille.X*cible
    -- Remplacer le volume du corps sur le clone avant la première image.
    -- Conserver les ferrures, l'étiquette et tout le couvercle d'origine.
    corps.Transparency=1
    local x0,y0,z0=corpsSize.X,corpsSize.Y,corpsSize.Z
    local ep=math.min(x0,z0)*.057
    local teinte=corps.Color
    local metal=Color3.fromRGB(180,188,198)
    local noir=Color3.fromRGB(91,49,39)
    local function panneau(n,x,y,z,dx,dy,dz,c)
        local m=copie(interieur.FridgeShelf_1,box)
        m.Name=n
        m.Size=Vector3.new(dx,dy,dz)
        m.CFrame=repos*CFrame.new(x,y,z)
        m.Color=c
        m.Material=Enum.Material.SmoothPlastic
        m.Transparency=0
        return m
    end
    panneau("Fond",0,ep*.5,0,x0,ep,z0,Color3.fromRGB(41,24,31))
    for _,s in {-1,1} do
        local x,z=s*(x0-ep)*.5,s*(z0-ep)*.5
        panneau("Joue",x,y0*.5,0,ep,y0,z0-2*ep,teinte)
        panneau("Face",0,y0*.5,z,x0,y0,ep,teinte)
        panneau("Levre",x,y0,0,ep*1.14,.043,z0,metal)
        panneau("Levre",0,y0,z,x0-ep,.043,ep*1.14,metal)
        panneau("Interieur",s*(x0*.5-ep-.012),y0*.47,0,.022,y0*.88,z0-2*ep,noir)
        panneau("Interieur",0,y0*.47,s*(z0*.5-ep-.012),x0-2*ep,y0*.88,.022,noir)
    end
    -- Plaque en deux pièces solidaires de la caisse et du capot, sans source lumineuse factice.
    local serrure=panneau("Verrou",0,y0-.09,-z0*.5-.035,.27,.25,.055,metal)
    panneau("EntreeCle",0,y0-.09,-z0*.5-.071,.068,.12,.02,noir)
    local languette=panneau("Patte",0,y0+.065,-z0*.5-.04,.32,.073,.064,metal)
    languette.Parent=box.Lid
    local morceaux={}
    for _,x in box:GetDescendants() do
        if x:IsA("BasePart") then
            table.insert(morceaux,{x=x,cf=repos:ToObjectSpace(x.CFrame),size=x.Size,
                lid=x:IsDescendantOf(box.Lid),c=x.Color,alpha=x.Transparency})
        end
    end
    local fente=nouveau("Beam","Fil de lumiere",fx)
    fente.Attachment0=point("JointG",0,0,0)
    fente.Attachment1=point("JointD",0,0,0)
    fente.FaceCamera=true
    fente.LightEmission=1
    fente.Enabled=false
    local function decroit(debut,pic)
        return NumberSequence.new({NumberSequenceKeypoint.new(0,debut),
            NumberSequenceKeypoint.new(.24,pic,pic*.32),NumberSequenceKeypoint.new(1,0)})
    end
    for i,g in gerbes do

        g.fumee.Texture="rbxasset://textures/particles/smoke_main.dds"
        g.fumee.Size=decroit(largeur*.09,largeur*.21)
        g.fumee.Speed=NumberRange.new(largeur*.4,largeur*1.15)
        g.fumee.SpreadAngle=Vector2.new(75,75)
        g.fumee.Lifetime=NumberRange.new(.17,N.React.Time)
        g.fumee.Transparency=NumberSequence.new(.49,1)
        g.fumee.LightEmission=.10
        g.fumee.LightInfluence=.24
        g.fumee.Acceleration=Vector3.new(0,largeur*1.4,0)
    end
    -- Le corps se fragmente une fois le couvercle relevé, avant le premier profil.
    -- Aucun morceau ne part du capot. Trajectoires reproductibles en Edit.
    local debris=nouveau("Folder","Fragments",banc)
    local blocs={}
    local hasard=Random.new(1103)
    local function alea(a,b) return hasard:NextNumber(a,b) end
    for j=1,10 do
        local m=copie(interieur.FridgeShelf_1,debris)
        local coteBloc=largeur*alea(.034,.060)
        m.Name="Morceau"
        m.Size=Vector3.new(coteBloc*alea(1.1,2.4),coteBloc,coteBloc*alea(.35,.8))
        m.Material=corps.Material
        m.Transparency=1
        m.Color=if j%10==0 then Color3.fromHex("FFECC7") elseif j%4==0 then Color3.fromHex("F8A934") else corps.Color
        local x=(j%2==0 and 1 or -1)*alea(.11,.42)
        table.insert(blocs,{m=m,p=Vector3.new(x,alea(.08,.38),alea(-.31,.27)),
            v=Vector3.new(math.sign(x)*alea(.14,.66),alea(.12,.66),alea(-.46,.35)),
            spin=Vector3.new(alea(-7,7),alea(-6,6),alea(-8,8)),retard=alea(0,.14)})
    end
    local ombres={}
    local function prepare(id,noir)
        local m=copie(modele(id),objets)
        local d=m:GetExtentsSize()
        -- Les doublures noires partagent le gabarit natif du gain.
        -- Le gain et son dernier profil gardent leur échelle d’auteur.
        local liste={}
        for _,x in m:GetDescendants() do
            if noir and x:IsA("SpecialMesh") then x.TextureId=""
            elseif noir and (x:IsA("SurfaceAppearance") or x:IsA("Decal") or x:IsA("Texture")) then x:Destroy()
            elseif x:IsA("BasePart") then
                if noir then
                    if x:IsA("MeshPart") then x.TextureID="" end
                    if x:IsA("UnionOperation") then x.UsePartColor=true end
                    x.Reflectance=0
                    x.CastShadow=false
                    x.Material=Enum.Material.SmoothPlastic
                    x.Color=Color3.fromRGB(15,9,24)
                end
                liste[x]=x.Transparency
                x.Transparency=1
            end
        end
        m:PivotTo(base)
        local pivot=m:GetPivot()
        local cf,size=m:GetBoundingBox()
        return {m=m,l=liste,k=m:GetScale(),h=size.Y,w=math.max(size.X,size.Z),profil=if size.Z>math.max(size.X,size.Y)*1.12 then math.rad(65) else 0,centre=pivot:PointToObjectSpace(cf.Position)}
    end

    -- Préparer tous les candidats avant la chute, sans connaître le gagnant.
    for _,v in pool do
        v.ombre=prepare(v.id,true)
        v.ombre.m.Name="Silhouette_"..v.id
        v.gain=prepare(v.id,false)
    end
    box:PivotTo(base)
    for _,o in banc:GetDescendants() do
        assert(not o:IsA("LuaSourceContainer") and not o:IsA("Highlight"),"Clone à nettoyer "..o.Name)
    end
    assert(racine:FindFirstChild("V15")==ancien,"Plateau changé pendant la préparation")
    if ancien then ancien:Destroy() end
    banc.Parent=racine
    seance.banc=banc
    -- En Edit, une texture secondaire en attente ne doit jamais bloquer le pilote.
    local cp=game:GetService("ContentProvider")
    local essentiels={}
    for _,p in lecteurs do table.insert(essentiels,p) end
    for _,o in objets:GetChildren() do table.insert(essentiels,o) end
    -- Le trèfle unique se charge séparément. Ne jamais bloquer les sons sur son réseau.
    task.spawn(function()
        local ok=pcall(function() cp:PreloadAsync({unique,premierPlan}) end)
        if banc.Parent then banc:SetAttribute("PrechargeIcone",ok and premierPlan.IsLoaded) end
    end)
    local pret=false
    task.spawn(function()
        cp:PreloadAsync(essentiels)
        pret=true
        cp:PreloadAsync(pre)
    end)
    local attente=os.clock()
    while not pret and os.clock()-attente<6 do task.wait() end
    assert(banc.Parent==racine,"Lecture remplacée")

    for nom,p in lecteurs do
        local debut=os.clock()
        while not p.IsReady and os.clock()-debut<2 do task.wait() end
        assert(p.IsReady and p.TimeLength>0,nom.." non chargé")
    end
    -- Un extrait se cale sur le même geste pour les trois candidats, contexte inclus.
    local debutExtrait,finExtrait=0,fin
    local maxVoix,fondus,retards=0,0,0
    local function demi(n) return 2^(n/12) end
    local TweenService=game:GetService("TweenService")
    local repere={}
    local suivant,picSon,lances,ticksCompteur=1,0,0,0

    local trace={temps={},sons={},taps={},croissance={},silences={},cadres={},fx={},repere=options.forme or "A",oracles=verdicts}
    local rep={}
    for k,f in q do if type(f)=="number" then rep[k]=f end end
    for i,f in q.forts do rep["approche"..i]=f-QTE.preavis rep["fort"..i]=f rep["ouverture"..i]=f-6 rep["fermeture"..i]=f+6 end
    
    for i,v in q.paliers do rep["palier"..i]=v end
    local chance=baseChance
    local hausse=-100
    local function monter(f,g)
        chance=math.round((chance+g*baseChance)*100)/100
        hausse=f
    end
    local origine=q.second or q.sol
    local function resultat()
        fiche,q.poids,q.effet=tirer(chance)
        classe=ItemWeight.SizeMutationFor(q.poids)
        mutation=mutations.Sanitize({Size=classe,Effect=q.effet})
-- ADAPT L-912 (3) : « 1 IN » final = la cote du plan du serveur, montrée à l'échelle de la zone
--|         coteJeu=assert(odds.OneIn(fiche.Id,mutation))
        coteJeu=if options.reference then assert(odds.OneIn(fiche.Id,mutation)) else options.vue1in(options.cote or assert(odds.OneIn(fiche.Id,mutation)))
-- FIN ADAPT
        trace.tirage={chance=chance,id=fiche.Id,kg=q.poids,effet=q.effet,classe=classe,cote=coteJeu}
        -- Index strict. Aucune entrée après le gain, même pour le dernier appât.
        local rang={}
        for i,k in {"Common","Uncommon","Rare","Epic","Legendary","Mythic","Secret","Divine"} do rang[k]=i end
        trace.index={}
        for _,v in pool do
            if rang[v.rare]<=rang[fiche.Rarity] and (#serie==0 or rang[v.rare]>=rang[serie[#serie].rare]) then
                table.insert(serie,v)
                if v.id==fiche.Id then break end
            end
        end
        assert(serie[#serie].id==fiche.Id)
        local duree=q.ombre-q.eclat
        for i,v in serie do
            local u=(i-1)/math.max(1,#serie-1)
            local at=math.round(duree*(.39*u+.61*u^2.5))
            v.f=q.eclat+at
            ombres[i]=v.ombre
            rep["ombre"..i]=v.f
            table.insert(trace.index,{v.id,v.cote,v.f})
        end
        gain=serie[#serie].gain
    for x in gain.l do
        couleurs[x]=x.Color
        local a=x:FindFirstChildOfClass("SurfaceAppearance")
        if a then couleurs[a]=a.Color end
    end

        local poids={}
        for _,tier in W.Tiers do if tier.Min>W.Min and tier.Min<q.poids then table.insert(poids,tier.Min) end end
        table.insert(poids,q.poids)
        local dates=if grand then {6,16,27,38,49,65,116,125,140,151,159} elseif orFin then {5,11,17,23,29} else {3,9}
        for i,kg in poids do
            local f=q.pesee+dates[i]
            local sz=ItemWeight.SizeMutationFor(kg)
            local cote=odds.OneIn(fiche.Id,mutations.Sanitize({Size=sz}))
-- ADAPT L-912 (3) : « 1 IN » de chaque palier de poids montré à l'échelle de la zone
--|             table.insert(marches,{kg=kg,f=f,g=display.GrowthFor(fiche.Rarity,kg),mot=sz,cote=cote})
            table.insert(marches,{kg=kg,f=f,g=display.GrowthFor(fiche.Rarity,kg),mot=sz,cote=if options.reference then cote else options.vue1in(cote)})
-- FIN ADAPT
            rep["kg"..i]=f
        end
    end
    do
        local function cue(t,cle,o)
            o.at,o.cle=t,cle
            o.s=o.s or 1
            o.off=o.off or 0
            o.fi=o.fi or 0
            o.fo=o.fo or .03
            if o.vc then o.v=courbe(o.vc,t) end
            if o.sc then o.s=courbe(o.sc,t) end
            o.v=o.v or .3
            table.insert(repere,o)
        end
        -- Les temps relatifs en images sont communs au visuel et au mix.
        local function note(f,k,v,s,d,fo)
            cue(f/30,k,{v=v,s=s,d=d,fo=fo or math.min(.035,d*.44),fi=if d>=.12 then .007 else 0})
            return repere[#repere]
        end
        local function rampe(f,g,k,s)
            local a,b=f/30,g/30
            local sc={}
            for i=0,12 do table.insert(sc,{a+(b-a)*i/12,s*1.8^(i/12)}) end
            cue(a,k,{d=b-a,fi=.03,fo=.022,sc=sc,vc={{a,.095},{b,.31}}})
        end
        note(1,"Mutation",.24,.83,.40,.08)
        note(q.pose,"RevGrave",.76,.84,.205,.095)
        for i,f in q.forts do note(f,"Impact",.35,1,.16,.052).luck=true end
        if grand then
            note(q.evenement,"Mutation",.5,.9,.42)
            note(q.second,"RevGrave",.76,.8,.29)
        end
        for i,p in q.bois do
            local a,b=origine+p[1],origine+p[2]
            rep["bois"..i]=a rep["claque"..i]=b
            note(a,"Impact",.44,1,.053,.019).luck=true
            note(b,if i==#q.bois then "Compteur" else "Tick",.39,1,if i==#q.bois then math.clamp((q.eclat-b)/30-.15,.036,.070) else .055).luck=true
        end
        if q.annonce then note(q.annonce,"Mutation",.32,1.08,.24) end
        note(q.eclat,"RevGrave",.76,.77,.32,.115)
        note(q.eclat+7.5,"Mutation",.72,1.28,.19,.075)

        rampe(q.eclat+14,q.couleur-1,"Nappe",.85)
        rampe(q.eclat+14,q.couleur-1,"Harmonie",1.24)
        note(q.couleur+3,"Poids",.32,1.3,.092)
        note(q.nom,"RevGrave",.65,.91,.27,.11)
        note(q.nom+4,"RevMatiere",.38,1.04,.18)
        if grand then note(q.gel+6,"Grondement",.55,.8,.68,.085) end
-- ADAPT L-912 (3) : son de la mutation seulement si le serveur a tiré une mutation d'effet (Clément 16/12, L-922 réponse 3)
--|         if q.mutation then
--|             note(q.mutation,"Mutation",.61,1.14,.36)
        if q.mutation then
            if options.reference or not options.adapte or options.effet then note(q.mutation,"Mutation",.61,1.14,.36) end
-- FIN ADAPT
            if grand then note(q.taille,"RevMatiere",.44,1.22,.25) end
        end
        note(q.hud-7.5,"Tick",.23,.97,.070,.032)
        note(q.hud,"Poids",.32,1.05,.1)
    end
    table.sort(repere,function(a,b)
        if a.at==b.at then return a.cle<b.cle end
        return a.at<b.at
    end)
    -- Les sons longs sont pris dans un seul souffle. On place leur sommet à la fin
    -- de la montée en intégrant la vitesse, sans boucle susceptible de cliquer.
    local function regler(c)
        local priseSon=SONS_CHOISIS[c.cle]
        c.off=priseSon and priseSon.depart or c.off or 0
        if c.cle=="Mutation" then c.off=.065 end
        if c.cle=="Poids" then c.off=.013 end
        if c.cle=="Coeur" then c.off=.355 end
        if c.cle=="Tick" or c.cle=="Compteur" then c.off=0 end
        if c.cle=="RevGrave" and priseSon.id==1837830360 then c.off=.12 end
        local lecteur=lecteurs[c.cle]
        if c.sc then
            local longueur=0
            for i=2,#c.sc do
                local a,b=c.sc[i-1],c.sc[i]
                longueur+=(b[1]-a[1])*(a[2]+b[2])*.5
            end
            local sommet=({[9040554805]=8.47,[1846131529]=6.60,[9043335213]=5.90})[priseSon.id]
            c.off=math.clamp(sommet-longueur,0,math.max(0,lecteur.TimeLength-longueur-.14))
        elseif not c.sc then
            c.d=math.min(c.d,(lecteur.TimeLength-c.off-.024)/c.s)
        end
        local cible={Harmonie=.69,Nappe=.86,Grondement=.68,Coeur=.68,Tick=.34,Compteur=.34,
            RevMatiere=.52,RevGrave=.90,PoidsFort=.90,Poids=.39,Mutation=.53,Impact=.66}
        c.gain=priseSon and math.clamp(cible[c.cle]/priseSon.pic,.48,2.4) or 1
        assert(c.d>.02,"Extrait vide "..c.cle)
        c.fo=math.min(c.fo,c.d*.77)
        c.fin=c.at+c.d
    end
    for i,c in repere do
        c.cible=c.at
        c.at-=.014
        regler(c)
        sons:SetAttribute(string.format("Geste%02d",i),string.format("%.4f %s %.3f s vol %.3f x%.3f fi %.3f fo %.3f départ %.3f",
            c.at,c.cle,c.d,c.v*c.gain,c.s,c.fi,c.fo,c.off))
    end
    local function libere(v)
        -- Stop n'est appelé qu'après avoir atteint zéro sur le fader.
        if voix[v.c.cle]~=v or v.f.Volume>0 then return end
        v.p:Stop()
        voix[v.c.cle]=nil
        fondus+=1
    end
    local function lancer(c,t)
        if c.at>=finExtrait or seance.annule then return end
        local duree=math.min(c.fin,finExtrait)-t
        if duree<.008 then retards+=1 sons:SetAttribute("Manque",c.cle.." trop tard "..t) return end
        local p,f=lecteurs[c.cle],portes[c.cle]
        local nbActives=0
        for _,v in voix do
            if v.f.Volume<=0 then libere(v)
            else
                if c.cle==v.c.cle then
                    retards+=1 sons:SetAttribute("Manque",c.cle.." occupé "..t) return
                end
                nbActives+=1
            end
        end
        assert(nbActives<3,"Quatrième voix")
        maxVoix=math.max(maxVoix,nbActives+1)
        if c.luck then c.s,c.v=chanceSon(chance) end
        local rec={k=c.cle,at=c.cible or c.at,t=t,s=c.s,v=c.v,fin=c.fin}
        table.insert(trace.sons,rec)
        p.Looping=false
        p.PlaybackSpeed=c.s
        p.TimePosition=c.off
        p.Volume=if c.fi>0 then 0 else c.v*c.gain
        f.Volume=1
        local v={p=p,c=c,f=f,rec=rec}
        voix[c.cle]=v
        -- Enveloppe indépendante de la mise à jour des images. Le délai et la durée
        -- sont armés ensemble, y compris pour un tic plus court que deux images.
        local fo=math.min(c.fo,duree*.85)
        local tw=TweenService:Create(f,TweenInfo.new(fo,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,
            0,false,math.max(0,duree-fo)),{Volume=0})
        tw.Completed:Once(function() libere(v) end)
        p:Play()
        tw:Play()
        lances+=1
        if c.cle=="TickFinal" or (c.cle=="Tick" and c.at>=H) then ticksCompteur+=1 end
    end

    local function direct(k,t,v,s,d,cible)
        local c={at=t,cle=k,v=v,s=s,d=d,fo=.022,fi=0,cible=cible}
        regler(c)
        lancer(c,t)
    end
    local function mixer(t)
        if t<debutExtrait then return end
        picSon=math.max(picSon,analyseur.RmsLevel)
        for _,v in voix do
            local c=v.c
            if not v.rec.att and analyse[c.cle].RmsLevel>.001 then v.rec.att=t end
            if c.sc then v.p.PlaybackSpeed=courbe(c.sc,t) end
            local entree=if c.fi>0 then doux((t-c.at)/c.fi) else 1
            v.p.Volume=c.gain*(if c.vc then courbe(c.vc,t) else c.v)*entree
        end
        for i=suivant,#repere do
            if t<repere[i].at then break end
            lancer(repere[i],t)
            suivant=i+1
        end

    end
    task.wait()
    local v14=racine:FindFirstChild("V14")
    if v14 and v14:GetAttribute("VFX011")=="Astra14" then
        for _,p in v14:GetDescendants() do
            if (p:IsA("BasePart") or p:IsA("Decal")) and p.Transparency<1 then
                masque[p]=p.LocalTransparencyModifier
                p.LocalTransparencyModifier=1
            end
        end
    end
    actif=true
    local support=copie(ancre,fx)
    support:ClearAllChildren()
    support.Name="Cadre"
    ecran=nouveau("BillboardGui",UI,support)
    ecran.Adornee=support
    ecran.AlwaysOnTop=true
    ecran.LightInfluence=0
    ecran.Size=UDim2.fromOffset(vue.X,vue.Y)
    local blanc=Color3.new(1,1,1)
    local hex=Color3.fromHex
    ecran.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    local FONT=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Italic)
    local TextService=game:GetService("TextService")
    local function frame(parent,nom,z,props)
        local f=nouveau("Frame",nom,parent)
        f.ZIndex=z
        f.BackgroundTransparency=1
        for k,v in props do f[k]=v end
        return f
    end
    local function seqC(a,b,c)
        return ColorSequence.new({ColorSequenceKeypoint.new(0,a),ColorSequenceKeypoint.new(.5,b),ColorSequenceKeypoint.new(1,c)})
    end
    local function ligne(parent, nom, taille, contourCouleur, decalageOmbre, z)
        local holder = frame(parent, nom, z, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(1400, taille * 1.4) })
        local echelle = Instance.new("UIScale")
        echelle.Parent = holder
        local function label(n, zz)
            local t = Instance.new("TextLabel")
            t.Name = n
            t.BackgroundTransparency = 1
            t.AnchorPoint = Vector2.new(0.5, 0.5)
            t.Size = UDim2.fromScale(1, 1)
            t.Position = UDim2.fromScale(0.5, 0.5)
            t.FontFace = FONT
            t.TextSize = taille
            t.TextColor3 = Color3.new(1, 1, 1)
            t.ZIndex = zz
            t.Text = ""
            local s = Instance.new("UIStroke")
            s.Color = contourCouleur
            s.Thickness = math.max(2, taille * 0.12)
            s.LineJoinMode = Enum.LineJoinMode.Round
            s.Parent = t
            t.Parent = holder
            return t, s
        end
        local ombre, sOmbre = label("Ombre", 1)
        ombre.TextColor3 = contourCouleur
        ombre.Position = UDim2.new(0.5, 0, 0.5, taille * 0.7 * decalageOmbre)
        local texte, sTexte = label("Texte", 2)
        local grad = Instance.new("UIGradient")
        grad.Rotation = 90
        grad.Parent = texte
        local L = { holder = holder, echelle = echelle, ombre = ombre, texte = texte, grad = grad, strokes = { sOmbre, sTexte }, taille = taille }
        function L.ecrire(s)
            texte.Text = s
            ombre.Text = s
        end
        function L.couleurs(c1, c2, c3)
            grad.Color = seqC(c1, c2, c3)
        end
        function L.alpha(a)
            texte.TextTransparency = a
            ombre.TextTransparency = a
            for _, s in L.strokes do
                s.Transparency = a
            end
        end
        return L
    end

    local cf=base*CFrame.lookAt(Vector3.new(-1.75,4.2,-9.6),Vector3.new(0,1.8,0))
    local span=2*math.tan(math.rad(24))*(base:PointToWorldSpace(Vector3.new(0,1,0))-cf.Position):Dot(cf.LookVector)
    local param=RaycastParams.new()
    param.FilterType=Enum.RaycastFilterType.Include
    param.FilterDescendantsInstances={workspace.Map}
-- ADAPT L-912 (2) : scène dans le magasin du joueur : les meubles qui coupent la vue sont cachés en local (options.degager, Reveal/HideShelves : sol et murs gardés ; Clément 16/12, L-922 réponse 6) au lieu d'arrêter le film
--|     for _,v in {Vector3.new(),Vector3.new(0,haut,0),Vector3.new(-1,.7,0),Vector3.new(1,.7,0)} do
--|         local hit=workspace:Raycast(cf.Position,base:PointToWorldSpace(v+Vector3.yAxis*.08)-cf.Position,param)
--|         assert(not hit or hit.Instance.Transparency>.94,"Obstacle dans l'allée")
--|     end
    local vises={}
    for _,v in {Vector3.new(),Vector3.new(0,haut,0),Vector3.new(-1,.7,0),Vector3.new(1,.7,0)} do
        table.insert(vises,base:PointToWorldSpace(v+Vector3.yAxis*.08))
    end
    if options.degager then
        options.degager(cf.Position,vises)
    else
        for _,p in vises do
            local hit=workspace:Raycast(cf.Position,p-cf.Position,param)
            assert(not hit or hit.Instance.Transparency>.94,"Obstacle dans l'allée")
        end
    end
-- FIN ADAPT
    local barres,bords={},{}
    for i=1,2 do
        barres[i]=frame(ecran,"Bande"..i,35,{AnchorPoint=Vector2.new(0,i-1),Position=UDim2.fromScale(0,i-1),
            BorderSizePixel=0,BackgroundColor3=Color3.new(),BackgroundTransparency=0})
    end
    for i=1,4 do
        local b=frame(ecran,"Vignette"..i,4,{Size=UDim2.fromScale(1,1),BorderSizePixel=0,BackgroundColor3=hex("060512")})
        local grad=nouveau("UIGradient","Bords",b)
        grad.Rotation=(i-1)*90
        grad.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.26,.86),
            NumberSequenceKeypoint.new(.45,1),NumberSequenceKeypoint.new(1,1)})
        bords[i]=b
    end
    local nuit=frame(ecran,"Retenue",5,{Size=UDim2.fromScale(1,1),BorderSizePixel=0,BackgroundColor3=Color3.new()})
    local blancFx=frame(ecran,"Voile",34,{Size=UDim2.fromScale(1,1),BorderSizePixel=0}) -- 15/12 : sous les bandes noires (35), le flash ne déborde plus dessus
    local titre=ligne(ecran,"Annonce",64,hex("120B1B"),.125,45)
    -- Branchement du badge de la v14 sur les paliers créés par Clément.
-- ADAPT L-912 (6) : require par le chemin du client (module voisin)
--|     local Style=require(game.StarterPlayer.StarterPlayerScripts.Client.Controllers.ShelfOpen.LuckTierStyle)
    local Style=require(script.Parent.LuckTierStyle)
-- FIN ADAPT
    local luck=ligne(ecran,"Luck",64,hex("120B1B"),.125,45)
    luck.strokes[2].StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize
    luck.strokes[2].Thickness=.10
    local style=Style.new(luck.texte,trefle,nil,fx)
    local courant=""
    local limites={}
    local function mot(txt,y,k,c,c2,bump)
        titre.holder.Visible=txt~=""
        if txt=="" then return end
        if courant~=txt then
            titre.ecrire(txt)
            courant=txt
        end
        titre.couleurs(c,c:Lerp(c2,.5),c2)
        titre.holder.Position=UDim2.fromScale(trefle.Visible and .526 or .5,y)
        local taille=k*vue.Y*(bump or 1)
        titre.echelle.Scale=math.min(taille/64,vue.X*.87/(64*(utf8.len(txt)*.85+.45)))
    end
    trefle.Parent=ecran
    trefle.ZIndex=46
    trefle.Position=UDim2.fromScale(.36,.185)
    trefle.Size=UDim2.fromOffset(vue.Y*.068,vue.Y*.068)
    local function nombre(n)
        local s=string.format("%.0f",n):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
        return "1 IN "..s
    end
    local orClair=hex("FFE054")
    local palette={hex("7DFF87"),hex("FF75CE"),hex("BE74FF"),orClair}
    local function impulsion(age,d)
        if age<0 or age>d then return 0 end
        return math.sin(math.pi*age/d)
    end
    local precedent=-1
    local indexActif=0
    local function franchit(f,debut) return precedent<debut and f>=debut end
    local horloge,departFilm,images=0,0,0
    local dernier,auto,pris=-100,{},{}
    local message=""
    local function rendreTap(t)
        local f=t*30
        for i,fort in q.forts do
            local etat=juger(math.round((t-fort/30)*1000000)/1000)
            if etat and not pris[i] then
                pris[i]=true
-- ADAPT L-912 (4) : chaque réussite du crochetage monte la LUCK à la vraie luck qu'elle a donnée (serveur), au lieu du bonus de la démo
--|                 monter(f,BONUS[etat]*hit.Step)
                monter(f,if options.reference then BONUS[etat]*hit.Step else (options.apresTap[i]-chance)/baseChance)
-- FIN ADAPT
                dernier,message=f,etat
                local s,v=chanceSon(chance)
                direct(if etat=="PERFECT" then "RevMatiere" else "Poids",t,v+.13,s,.14)
                table.insert(trace.taps,{i=i,classe=etat,t=t,chance=chance,frame=images})
                return etat
            end
        end
        return nil
    end
    local function securite()
        local ok,r=pcall(function() return game.GuiService:GetInsetArea(Enum.ScreenInsets.CoreUISafeInsets) end)
        local top=math.max(vue.Y*.107,game.GuiService.TopbarInset.Max.Y-decalage.Y)
        local left,right,bottom=0,vue.X,vue.Y*.893
        if ok then
            top=math.max(top,r.Min.Y-decalage.Y)
            left=math.max(0,r.Min.X-decalage.X)
            right=math.min(right,r.Max.X-decalage.X)
            bottom=math.min(bottom,r.Max.Y-decalage.Y)
        end
        return {haut=top,bas=bottom,g=left,d=right,y=top/vue.Y+.077}
    end
    local zone=securite()
    trace.zone=zone
    local function indicateur()
        local forme=trace.repere
        local w,h=vue.X,vue.Y
        local cx,cy=w*.5,h*.595
        local couleur=hex("89FF81")
        local fond=hex("160F27")
        local function rect(n,p,x,y,dx,dy,col)
            return frame(p,n,29,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(x,y),
                Size=UDim2.fromOffset(dx,dy),BackgroundTransparency=0,BorderSizePixel=0,BackgroundColor3=col})
        end
        local function arrondi(p,r)
            nouveau("UICorner","Coins",p).CornerRadius=UDim.new(r,0)
        end
        local function contour(p,col,t)
            local s=nouveau("UIStroke","Contour",p)
            s.Color=col s.Thickness=t return s
        end
        local parent=frame(ecran,"Approche"..forme,31,{Size=UDim2.fromScale(1,1)})
        local function placer(x,y,dx,dy)
            x=math.clamp(x,zone.g+dx/2+5,zone.d-dx/2-5)
            y=math.clamp(y,zone.haut+dy/2+5,zone.bas-dy/2-5)
            trace.cible={x=x,y=y,w=dx,h=dy}
            return x,y
        end
        local tailleUI=math.max(46,h*.095)
        if forme=="A" then
            local ht=h*.389
            local x,y=placer(cx+h*.38,cy-.025*h,tailleUI,ht)
            local rail=rect("Jauge",parent,x,y,tailleUI,ht,fond)
            arrondi(rail,.23) contour(rail,blanc,2)
            local bande=rect("Course",rail,tailleUI*.5,ht*.5,tailleUI-10,ht-10,blanc)
            arrondi(bande,.18)
            local g=nouveau("UIGradient","Tension",bande)
            g.Rotation=90 g.Color=seqC(couleur,hex("FFDA46"),hex("F5495F"))
            local cible=rect("Cible",rail,tailleUI/2,ht*.16,tailleUI+6,ht*.16,couleur)
            arrondi(cible,.25) contour(cible,fond,3)
            local curseur=rect("Curseur",rail,tailleUI*.5,ht*.94,tailleUI+12,9,blanc)
            curseur.ZIndex=33 arrondi(curseur,.5) contour(curseur,fond,3)
            return parent,function(u)
                curseur.Position=UDim2.fromScale(.5,.94-.78*u)
                cible.BackgroundColor3=if u>.91 then blanc else couleur
            end
        elseif forme=="B" then
            local d=h*.42
            local x,y=placer(cx,cy,h*.55,h*.55)
            local cible=rect("Cible",parent,x,y,d,d,fond)
            cible.BackgroundTransparency=1 arrondi(cible,.5) contour(cible,fond,8)
            local mobile=rect("Compte",parent,x,y,d,d,fond)
            mobile.BackgroundTransparency=1 arrondi(mobile,.5)
            local trait=contour(mobile,blanc,4)
            return parent,function(u)
                local a=d+h*.13*(1-u)
                mobile.Size=UDim2.fromOffset(a,a)
                trait.Color=if u>.91 then couleur else blanc
            end
        else
            local x,y=placer(cx,h*.833,116,46)
            local tap=ligne(parent,"Tap",52,fond,.11,32)
            tap.ecrire("TAP!")
            tap.holder.Position=UDim2.fromOffset(x,y)
            return parent,function(u)
                tap.echelle.Scale=.56+.25*u+.07*math.sin(4*math.pi*u)
                tap.couleurs(blanc,blanc,couleur)
            end
        end
    end
    local signal,actualiser=indicateur()
    local function approche(f)
        signal.Visible=false
-- ADAPT L-912 (4) : jauge verticale de la démo jamais montrée (Clément, 15/12 : les taps sont le crochetage)
--|         for i,fort in q.forts do
--|             if f>=fort-QTE.preavis and f<=fort+6 and not pris[i] then
--|                 signal.Visible=true actualiser((f-fort+QTE.preavis)/QTE.preavis)
--|             end
--|         end
-- FIN ADAPT
    end
    local function flash(f)
        local a=math.max(0,.68*(1-(f-q.eclat)/11))
        if f<q.eclat then a=0 end
-- ADAPT L-912 (3) : flash blanc de la mutation seulement si le serveur a tiré une mutation d'effet (Clément 16/12, L-922 réponse 3)
--|         if q.blanc and f>=q.blanc then
        if q.blanc and f>=q.blanc and (options.reference or not options.adapte or options.effet) then
-- FIN ADAPT
            a=if f<q.mutation then sat((f-q.blanc)/(q.mutation-q.blanc)) else 1-sat((f-q.mutation)/14)
        end
        return a
    end
    -- Pile LAB v4, palette et ressort de l'essai 4 du 10/12. Seuls les kg rebondissent.
    local function pileLab()
        local nom=ligne(ecran,"ItemName",40,hex("160F14"),.12,45)
        local rare=ligne(ecran,"Rarity",68,hex("482500"),.21,45)
        local tailleTexte=ligne(ecran,"SizeClass",69,hex("16071B"),.19,45)
        local poids=ligne(ecran,"Weight",45,hex("140617"),.16,45)
        local bas=ligne(ecran,"OneIn",58,hex("0F0A1E"),0,45)
        local lignes={nom,rare,tailleTexte,poids,bas}
        for _,l in lignes do l.holder.Visible=false end
        rare.ombre.TextColor3=hex("351900")
        rare.strokes[1].Color=hex("351900")
        nom.couleurs(blanc,hex("FFF9EA"),hex("FFF3D6"))
        rare.couleurs(hex("FFF9CF"),hex("FADF9F"),hex("F4C579"))
        tailleTexte.couleurs(hex("F7ABE3"),hex("EE8BCF"),hex("E66ABB"))
        local function ressortKg(u)
            for i=2,#V.WeightSpring do
                local a,b=V.WeightSpring[i-1],V.WeightSpring[i]
                if u<=b[1] then
                    local x=sat((u-a[1])/(b[1]-a[1]))
                    if i>2 then x=(1-math.cos(x*math.pi))*.5 end
                    local de=if i==3 then 1.13 else a[2]
                    local vers=if i==2 then 1.13 else b[2]
                    return de+(vers-de)*x
                end
            end
            return 1
        end
        local function placer(l,texte,y,k)
            if l.texte.Text~=texte then l.ecrire(texte) end
            l.holder.Visible=texte~=""
            local z=math.min(k*vue.Y/l.taille,.88*vue.X/(l.taille*(.85*utf8.len(texte)+.5)))
            l.echelle.Scale=z
            l.holder.Position=UDim2.fromScale(.5,y)
        end
        local dernierTitre,depuis="",-100
        local affiche,yBas,fBas=nil,nil,nil -- 1 IN qui roule (Clément 15/12)
        return function(f,j,kg,cote)
            if f<q.eclat then return end
            if f>=q.hud then
                for _,l in lignes do l.holder.Visible=false end
                return
            end
            local v=serie[j]
            local titreRare=raretes.ById[v.rare].DisplayNameUpper.."!"
            local haut=zone.haut/vue.Y
            local y=haut+.034
            local choc=f-v.f
            if f>=q.couleur then
                local n=utf8.len(fiche.DisplayName)
                local m=math.clamp(math.floor((f-q.couleur)*n/11),0,n)
                local part=if m==n then fiche.DisplayName else string.sub(fiche.DisplayName,1,utf8.offset(fiche.DisplayName,m+1)-1)..string.rep("_",n-m)
                placer(nom,part,y,.046)
                if q.mutation and f>=q.mutation and q.effet then titreRare..="  ·  "..string.upper(q.effet).."!" end
                local age=1
                for _,p in marches do if f>=p.f then age=(f-p.f)/30 choc=f-p.f end end
                -- BIG est le repère historique de présentation, jamais une mutation injectée au tirage.
                local classeKg=ItemWeight.SizeMutationFor(kg)
                if not classeKg and kg>=W.Legacy.Big then classeKg="Big" end
                local texte=classeKg and mutations.SizeById[classeKg].DisplayNameUpper.."!" or ""
                if texte~=dernierTitre then dernierTitre,depuis=texte,f end
                placer(tailleTexte,texte,y+.116,.059*(1+.11*impulsion(f-depuis,5)))
                local p=V.WeightColors[1]
                for _,couleur in V.WeightColors do if kg>=couleur.From then p=couleur end end
                poids.couleurs(hex(p.Top),hex(p.Mid),hex(p.Bottom))
                placer(poids,ItemWeight.Format(kg),y+(classeKg and .176 or .119),.046*ressortKg(age))
            end
            placer(rare,titreRare,y+(f>=q.couleur and .055 or .02),.055)
            -- Clément 15/12 : le 1 IN monte en roulant comme le poids (plus de sauts d'une valeur fixe à l'autre),
            -- et il est rapproché de l'objet : juste sous lui, jamais plus bas que l'ancienne place.
            local cible=cote or v.cote
            local dt=if fBas then math.max(0,f-fBas) else 0
            fBas=f
            if affiche==nil or cible<affiche then affiche=cible
            else
                affiche=affiche*(cible/affiche)^(1-.84^dt)
                if cible-affiche<.5 then affiche=cible end
            end
            local n=math.floor(affiche+.5)
            if n>=1000 then bas.couleurs(hex("FFE0AA"),hex("F6D097"),hex("EFC185"))
            elseif n>=100 then bas.couleurs(hex("F6EBFF"),hex("EAE0FA"),hex("DDD5F6"))
            else bas.couleurs(blanc,blanc,blanc) end
            local yCible=zone.bas/vue.Y-.052
            local modele=if f>=q.couleur then (gain and gain.m) else (ombres[j] and ombres[j].m)
            if modele then
                local cfb,sz=modele:GetBoundingBox()
                local p=cam:WorldToViewportPoint(cfb.Position-Vector3.new(0,sz.Y*.5,0))
                yCible=math.min(yCible,(p.Y-(cam.ViewportSize.Y-vue.Y)*.5)/vue.Y+.05)
            end
            yBas=if yBas then yBas+(yCible-yBas)*(1-.75^dt) else yCible
            placer(bas,nombre(n),yBas,.061*(1+.07*impulsion(choc,4)))
        end
    end
    local pile=pileLab()
    local function image(f,j,kg,cote)
        local retour=sat((f-q.hud)/10)
        for _,b in barres do b.Size=UDim2.fromScale(1,.107*(1-retour^2)) end
        for _,b in bords do b.BackgroundTransparency=.45+.55*retour end
        local noir=q.mutation and .38*doux((f-q.pesee)/8)*(1-doux((f-q.mutation)/8)) or 0
        if grand then noir+=.34*doux((f-q.gel)/5)*(1-doux((f-q.gel-17)/8)) end
        nuit.BackgroundTransparency=1-noir
        blancFx.BackgroundColor3=blanc
        blancFx.BackgroundTransparency=1-flash(f)
        approche(f)
        local y=zone.y
        -- Clément 15/12 : le PERFECT / GOOD d'un tap réussi ne remplace plus la LUCK, il s'écrit dessous.
        trefle.Visible=f>=q.pose and f<q.eclat
        luck.holder.Visible=trefle.Visible
        if style and f<q.eclat then
            Style.Step(style,math.max(0,(f-precedent)/30))
            Style.Set(style,chance)
            trace.tier=style.index
        end
        local function motTap(yy,kk)
            mot(message.."!",yy,kk,blanc,message=="PERFECT" and hex("FF6DE4") or orClair,1+.16*impulsion(f-dernier,6))
            titre.holder.Position=UDim2.fromScale(.5,yy)
            local r=trace.taps[#trace.taps]
            if not r.visible then r.visible=images r.delai=f/30-r.t end
        end
        if f<q.pose then mot("")
        elseif f<q.eclat then
            local k=1+.13*impulsion(f-hausse,8)
            if f<dernier+9 then motTap(y+.075,.05) else mot("") end
            luck.ecrire(tiers.text(chance))
            k*=style and Style.Scale(style) or 1
            luck.echelle.Scale=vue.Y*.065*k/64
            -- TextBounds est déjà en pixels du rendu dans le BillboardGui.
            local largeur=luck.texte.TextBounds.X
            local icone=vue.Y*.065*k
            trefle.Size=UDim2.fromOffset(icone,icone)
            local bord=vue.X*.5+(icone+4)*.5
            luck.holder.Position=UDim2.fromOffset(bord,vue.Y*y)
            trefle.Position=UDim2.fromOffset(bord-largeur*.5-icone*.5-2,vue.Y*y)
        elseif f<dernier+9 then
            motTap(y,.077) -- tap juste avant l'éclat : comme avant, la LUCK est déjà partie
        else
            mot("")
            pile(f,j,kg,cote)
        end
    end
    trace.emissions={}
    local function emettre(e,n)
        trace.emissions[e]=trace.emissions[e] or {}
        table.insert(trace.emissions[e],{horloge*30,n})
        e:Emit(n)
    end
    local couches={}
    local function eclat(n,c,h)
        coeur.Parent.Position=Vector3.new(0,h,0)
        emettre(coeur,1)
        table.insert(couches,{f=horloge*30,n=n,c=c,h=h})
    end
    local function suspension(f)
        for i=#couches,1,-1 do
            local a=couches[i]
            if not a.jet and f-a.f>=1.05 then
                etoiles.Parent.Position=Vector3.new(0,a.h,0)
                etoiles.Color=ColorSequence.new(blanc,a.c)
                emettre(etoiles,a.n)
                a.jet=true
            end
            if f-a.f>=2.1 then
                double.Parent.Position=Vector3.new(0,a.h,0)
                double.Color=ColorSequence.new(a.c:Lerp(Color3.fromRGB(28,20,45),.65))
                emettre(double,math.ceil(a.n*.55))
                table.remove(couches,i)
            end
        end
    end
    local function placement(o,k,y,a)
        o.m:ScaleTo(o.k*k)
        o.m:PivotTo(base*CFrame.new(0,y,0)*CFrame.Angles(0,a,0)*CFrame.new(-o.centre*k))
    end

    local function peindre(f)
        if not q.effet or not q.mutation or f<q.mutation then return end
        local teinte=if q.effet=="Gold" then orClair elseif q.effet=="Diamond" then hex("72FAFF")
            else Color3.fromHSV((.045+(f-q.mutation)/62)%1,.74,1)
        for x in couleurs do
            if franchit(f,q.mutation) then
                if x:IsA("SurfaceAppearance") then x.ColorMap=""
                elseif x:IsA("MeshPart") then x.TextureID="" end
            end
            x.Color=teinte
        end
    end
    local function coffre(f)
        local a=f-q.pose
        local t=f-origine
        local pre=0
        local approcheC=0
        for _,fort in q.forts do
            pre+=math.exp(-((f-fort)^2)/13)
            if trace.repere=="C" and f<fort then approcheC+=.065*doux((f-fort+36)/36) end
        end
        local angle=pre*9
        local part=0
        for j,c in q.bois do
            local push=impulsion(t-c[1],c[2]-c[1]+1)
            part=math.max(part,push)
            angle+=push*(4+2.55*j)
        end
        -- v7, détente de la charnière et très court retour en butée.
        local ouverture=sat((f-q.eclat+7)/7)
        if ouverture>0 then
            if ouverture<.72 then angle=108*doux(ouverture/.72)
            elseif ouverture<.88 then angle=108-7*doux((ouverture-.72)/.16)
            else angle=101+3*doux((ouverture-.88)/.12) end
        end

        local k=1+.08*doux((f-q.pose)/(q.sol-q.pose))+.053*pre+.014*part+approcheC
        local roulis=math.rad(5.3*(impulsion(t-28,8)-impulsion(t-37,8))+part*2.7*math.sin(t*1.32)+pre*5*math.sin(f))
        local saut=if a<0 then 7.5*(1-(f/q.pose)^2) else .16*impulsion(a,6)+.107*pre+.08*impulsion(f-q.sol,6)
        if grand then saut+=.18*impulsion(f-q.evenement,42)+.09*impulsion(f-q.second,7) end
        local bas=base*CFrame.new(0,saut+math.abs(math.sin(roulis))*taille.X*k*.5,0)*CFrame.Angles(0,0,roulis)
        local axe=bord*k
        local capot=bas*CFrame.new(axe)*CFrame.Angles(math.rad(angle),0,0)*CFrame.new(-axe)
        local col=blanc
        local blanchir=doux((f-q.eclat+27)/23)
        for _,e in morceaux do
            local x=e.x
            x.Size=e.size*k
            x.CFrame=(e.lid and capot or bas)*CFrame.new(e.cf.Position*k)*e.cf.Rotation
            x.Transparency=e.alpha
            x.Color=e.c:Lerp(blanc,blanchir)
        end
        local force=math.max(blanchir,sat(angle/13))
        fente.Enabled=force>.015
        fente.Color=ColorSequence.new(col)
        fente.LightEmission=1
        fente.Width0=.118*force
        fente.Width1=fente.Width0
        for j,o in {fente.Attachment0,fente.Attachment1} do
            o.Position=base:PointToObjectSpace(bas:PointToWorldSpace(Vector3.new((j-1.5)*x0*k*.99,axe.Y+.05*force,-z0*k*.52)))
        end

        return bas,k,capot
    end
    local function planches(f)
        local t=(f-q.eclat)/30
        for _,b in blocs do
            local u=sat(t/.46-b.retard)
            local p=b.p+b.v*u-Vector3.yAxis*(u*u*.86)
            local a=b.spin*u
            b.m.CFrame=base*CFrame.new(largeur*Vector3.new(p.X+math.sign(p.X)*.50*out(u/.52),math.max(.04,p.Y),p.Z))
                *CFrame.Angles(a.X,a.Y,a.Z)
            b.m.Transparency=1-doux(u/.12)*(1-doux((u-.48)/.52))
        end
    end

    local function gabarit(o)
        -- Réserver l'enveloppe de croissance dès la silhouette. Aucun écrêtage de GrowthFor.
        local hauteur=if grand then .217 elseif orFin then .254 else .278
        return math.min(hauteur*span/o.h,.29*span/o.w)
    end
    -- Essai 4, ouverture_v5_ressort. Les arrêts sont réservés aux seuils réellement franchis.
    local verrous={
        [100]={avant=99,bloc=.25,freq=9,amp=.022,ecY=.05},
        [1000]={avant=999,bloc=.375,freq=7,amp=.028,ecY=.09},
    }
    local vibration=0
    local function balance(f)
        local kg,g,cote=W.Min,1,serie[#serie].cote
        vibration=0
        for i,v in marches do
            local verrou=verrous[v.kg]
            local age=f-v.f
            local d=verrou and verrou.bloc*30 or 0
            if age< -3-d then break end
            if age<0 then
                kg=kg+((verrou and verrou.avant or v.kg)-kg)*doux((age+3+d)/3)
                if verrou and age>=-d then
                    local u=1+age/d
                    vibration=verrou.amp*(.5+.5*u*u)*math.sin(age/30*2*math.pi*verrou.freq)
                end
                g=display.GrowthFor(fiche.Rarity,kg)
                break
            end
            kg,cote=v.kg,v.cote
            g=v.g*(1+.064*impulsion(age-.65,4))
        end
        if q.fixe and f>=q.fixe then cote=coteJeu end
        return kg,g,cote
    end
    local function afficher(f)
        if f<q.eclat then return 0 end
        local j=1
        for i,v in serie do if f>=v.f then j=i end end
        local o=ombres[j]
        if f>=q.eclat and f<q.couleur then
            if indexActif~=j then
                if indexActif>0 then for x in ombres[indexActif].l do x.Transparency=1 end end
                for x,a in o.l do x.Transparency=a end
                indexActif=j
            end
            local age=f-serie[j].f
            local bump=.067*impulsion(age,4)
            local vol=sat((f-q.eclat)/14)
            local k=gabarit(o)*(1+bump)*(.55+.45*out(vol))
            local y=1.4+1.07*math.sin(math.pi*vol)-.4*(1-out(vol))
            placement(o,k,y,o.profil+math.rad(-32*(1-out(vol))))
        elseif f>=q.couleur then
            if indexActif>0 then
                for x in ombres[indexActif].l do x.Transparency=1 end
                indexActif=0
            end
            for x,a in gain.l do x.Transparency=a end

            local kg,g,cote=balance(f)
            local k=gabarit(gain)*g
            local y=gain.h*k*.5+.012+.29*(1-doux((f-q.nom)/10))
            placement(gain,k,y,math.rad(-80+90*doux((f-q.couleur-3)/6)))
            if vibration~=0 then gain.m:PivotTo(gain.m:GetPivot()+cf.RightVector*(vibration*span)) end
            peindre(f)
            if f<q.couleur+4 or precedent<q.couleur+4 then
                local u=sat((f-q.couleur+1)/4)
                for x,c in couleurs do x.Color=Color3.new():Lerp(c,u) end
            end
            return j,kg,cote
        end
        return j
    end
    local lumiere=nouveau("PointLight","Reflet",point("SousCapot",0,1.3,-1))
    local function fxVisuels(f)
        local col=if f<q.couleur then blanc elseif orFin then orClair elseif grand then palette[3] else blanc
        if franchit(f,q.pose) or (q.second and franchit(f,q.second)) then
            emettre(onde,2)
            for _,g in gerbes do emettre(g.fumee,2) end
        end
        local age=f-q.pose
        if age>=3 then age=100 end
        for _,at in q.forts do
            if franchit(f,at) then eclat(5,blanc,1.85) end
            if f>=at and f<at+7 then age=(f-at)*3/7 end
        end
        for _,p in q.bois do
            local at=origine+p[1]
            if franchit(f,at) then eclat(3,col,1.52) end
            if f>=at and f<at+4 then age=(f-at)*.75 end
        end
        if f>=q.eclat-13 and f<q.eclat+4 then age=(f-q.eclat+13)*3/17 end
        lumiere.Enabled=age>=0 and age<3
        lumiere.Range=1.6+3*sat(age/3)
        lumiere.Brightness=2.7*(1-sat(age/3))^2
        lumiere.Color=col
        if grand and franchit(f,q.evenement) then eclat(8,blanc,2) end
        if franchit(f,q.eclat) then
            for _,e in morceaux do e.x.Transparency=1 end
            fente.Enabled=false
            eclat(9,col,1.18)
        end
        if franchit(f,q.couleur) or franchit(f,q.nom) then eclat(6,col,1.15) end
        for i,p in q.paliers do if franchit(f,p) then eclat(i*2,palette[i],1.27) end end
        for j,b in rayonsCoffre do
            local x=j-2
            local premier=doux((f-q.eclat+12)/10)*(1-doux((f-q.eclat)/7))
            local second=doux((f-q.couleur+3)/8)*(1-doux((f-q.nom-1)/14))
            local attente=grand and impulsion(f-q.evenement,42) or 0
            local force=math.max(premier,second,attente)
            b.Enabled=force>.01
            b.Color=ColorSequence.new(blanc,col)
            b.Attachment0.Position=Vector3.new(x*.27,.42,.76)
            b.Attachment1.Position=Vector3.new(x*1.87,2.88+attente*3,1)
            b.Width0=.11
            b.Width1=.43
            b.Transparency=NumberSequence.new(1-force*.68,1)
        end
    end

    local function cadre(f)
        local zoom=1
        if f>=q.eclat then zoom=1+.08*(1-doux((f-q.eclat)/12)) end
        if f>=q.nom then zoom=1+.08*(1-doux((f-q.nom)/9)) end
        zoom+=(if grand then .28 elseif orFin then .1 else 0)*doux((f-q.pause)/30)
        local angle=math.tan(math.rad(24))/zoom
        cam.FieldOfView=math.deg(2*math.atan(angle*cam.ViewportSize.Y/vue.Y))
        -- Cadrage au sol. Recentrage vertical sous le blanc sans déplacer le décor.
        cam.CFrame=cf
        return angle
    end
    local function projeter(f,modele,angle,cle)
        local pivot,dimensions=modele:GetBoundingBox()
        local a=trace.cadres[cle] or {1,1,0,0}
        for i=-1,1,2 do for j=-1,1,2 do for k=-1,1,2 do
            local point3=cf:PointToObjectSpace(pivot:PointToWorldSpace(dimensions*Vector3.new(i,j,k)*.5))
            local x=.5+point3.X/(-2*angle*point3.Z)*(768/1024)
            local y=.5-point3.Y/(-2*angle*point3.Z)
            a[1],a[2]=math.min(a[1],x),math.min(a[2],y)
            a[3],a[4]=math.max(a[3],x),math.max(a[4],y)
        end end end
        trace.cadres[cle]=a
        return dimensions.Y
    end
    local function timing(f,t)
        if franchit(f,q.tirage) then resultat() end
        for k,at in rep do
            if franchit(f,at) then trace.temps[k]={at/30,t} end
        end
        for i,at in q.forts do
            local ecart=({PERFECT=0,GOOD=.15})[options.taps[i]]
            if ecart and franchit(f,at+ecart*30) then
                local lecture=horloge
                horloge=at/30+ecart
-- ADAPT L-912 (4) : réussite du crochetage rejouée au coup fort (taps = options.taps, une par réussite), sans _G
--|                 _G.VFX015_TAP()
                seance.tap()
-- FIN ADAPT
                horloge=lecture
            end
            local date=auto[i] or at-22
            if f>=date-.014*30 and date<at-4 and f<at-4 then
                local s,v,intervalle=chanceSon(chance)
                direct("Tick",t,.65*v,s,.07,date/30)
                auto[i]=date+intervalle
            end
        end
        for i,p in q.bois do
            local at=origine+p[1]
            if at<q.tirage and franchit(f,at) then
                local n=0
                for _,b in q.bois do if origine+b[1]<q.tirage then n+=1 end end
-- ADAPT L-912 (4) : la caisse qui craque ne donne aucune vraie luck en jeu (seul le crochetage en donne) : même choc du compteur, valeur inchangée
--|                 monter(f,(math.round(100*i*hit.Step*#q.forts/n)-math.round(100*(i-1)*hit.Step*#q.forts/n))/100)
                monter(f,if options.reference then (math.round(100*i*hit.Step*#q.forts/n)-math.round(100*(i-1)*hit.Step*#q.forts/n))/100 else 0)
-- FIN ADAPT
            end
        end
    end
    local function rythme(f,t,kg)
        if not kg or f<q.pesee then return end
        local s,v=poidsSon(kg)
        local libre=true
        for _,p in marches do
            if f>p.f-4 and f<=p.f+2 then libre=false end
            if franchit(f,p.f-.014*30) then
                local vitesse,volume=poidsSon(p.kg)
                direct("Poids",t,volume,vitesse,.109,p.f/30)
                if table.find(q.paliers,p.f) then direct("RevGrave",t,volume*1.24,.67*vitesse,.187,p.f/30) end
            end
            if franchit(f,p.f) then
                local h=gain.m:GetExtentsSize().Y
                table.insert(trace.croissance,{p.kg,p.g,h/(gain.h*gabarit(gain)),h})
            end
        end
        if q.fixe and f<(q.gel or q.fixe) then
            local function tic(d,k)
                local i=math.floor((f-q.pesee)/d)
                if franchit(f,q.pesee+i*d) then direct(k,t,v*.68,s,k=="Coeur" and .099 or .052) end
            end
            if libre then tic(5,"Compteur") end
            tic(10.5,"Coeur")
        end
    end
    local function budget(f)
        local vivants,actifs=0,0
        for _,e in pre do
            if e:IsA("ParticleEmitter") then
                local n=0
                for _,tir in trace.emissions[e] or {} do
                    if f<tir[1]+30*e.Lifetime.Max then n+=tir[2] end
                end
                if n>0 then actifs+=1 vivants+=n end
            end
        end
        local phase=if f<q.sol then "taps" elseif f<q.eclat then "craquement" elseif f<q.couleur then "index" else "gain"
        local x=trace.fx[phase] or {0,0}
        x[1],x[2]=math.max(x[1],actifs),math.max(x[2],vivants)
        trace.fx[phase]=x
    end
    local function silence(t)
        for _,v in {{"pose",q.pose/30+.27,q.pose/30+.405},
            {"rupture",H-.087,H-.026},{"couleur",q.couleur/30+.009,q.couleur/30+.071},
            {"retour",q.hud/30-.123,q.hud/30-.029}} do
            if t>=v[2] and t<=v[3] then trace.silences[v[1]]=math.max(trace.silences[v[1]] or 0,analyseur.RmsLevel) end
        end
    end
    local function pose(t)
        local f=t*30
        timing(f,t)
        for i,v in serie do
            if franchit(f,v.f-.014*30) then direct("Tick",t,.34+.14*i/#serie,.9+.23*i/#serie,.052,v.f/30) end
        end
        local angle=cadre(f)
        if f<q.eclat then
            coffre(f)
            if f>=q.pose then projeter(f,box,angle,"caisse") end
        elseif f<q.eclat+18 or precedent<q.eclat+18 then planches(f) end
        fxVisuels(f)
        suspension(f)
        budget(f)
        local j,kg,cote=afficher(f)
        if kg then projeter(f,gain.m,angle,"gain") elseif j>0 then projeter(f,ombres[j].m,angle,"index") end
        image(f,j,kg,cote)
        rythme(f,t,kg)
        mixer(t)
        silence(t)
        if options.sonde then options.sonde(f,precedent,trace,analyseur,signal,luck,gain,box,cam,vue) end
        precedent=f
    end
    cam.CameraType=Enum.CameraType.Scriptable
    support.CFrame=cf*CFrame.new(0,0,-3)
    departFilm=os.clock()
    local interne=false
    seance.tap=function() return rendreTap(if interne then horloge else os.clock()-departFilm) end
    repeat
        horloge=os.clock()-departFilm
        interne=true
        pose(math.min(horloge,fin))
        interne=false
        images+=1
        if horloge>=fin or seance.annule then break end
        task.wait()
    until false
    if not seance.annule then
        local ecart=0
        for _,v in trace.temps do ecart=math.max(ecart,v[2]-v[1]) end
        trace.emissions=nil
        trace.fin=horloge trace.ecart=ecart trace.voix=maxVoix trace.fondus=fondus trace.manques=retards
        seance.mesures[cas]=trace
        seance.rapport=string.format("%s · %s · %s · 1 IN %d · %.4f s · %d sons / %d fondus / %d retards",cas,tiers.text(chance),fiche.Id,coteJeu,horloge,lances,fondus,retards)
        print(seance.rapport)
    end
    for _,e in pre do if e:IsA("ParticleEmitter") then e:Clear() end end
    restaurer()
    end
    local ok,err=xpcall(jouer,debug.traceback)
    if not ok then restaurer() error(err) end
end
-- ADAPT L-912 (5) : Studio seulement (séance, commandes _G, contrôle par captures, essai à blanc) ; à la place, le module du jeu
--| local function disponible()
--|     verifierDev()
--|     assert(not seance.occupe,"Écoute en cours. Attendre la fin ou demander _G.VFX015_ARRET()")
--| end
--| local function lot(liste)
--|     disponible()
--|     seance.occupe=true
--|     seance.annule=false
--|     seance.etat="Préparation"
--|     task.defer(function()
--|         local ok,err=xpcall(function()
--|             for i,opt in liste do
--|                 if seance.annule then break end
--|                 seance.etat=opt.voix and ("Voix "..opt.voix.." • "..opt.lettre) or opt.rarete
--|                 print(seance.etat)
--|                 film(opt)
--|                 if i<#liste and not seance.annule then task.wait(.55) end
--|             end
--|         end,debug.traceback)
--|         seance.occupe=false
--|         seance.etat=if not ok then tostring(err) elseif seance.annule then "Arrêt" else "Terminé"
--|         if ok then print(seance.etat) else warn(seance.etat) end
--|     end)
--|     return "Séance lancée"
--| end
--| _G.VFX015_SESSION=seance
--| function _G.VFX015_ARRET() seance.annule=true end
--| function _G.VFX015_ETAT() return seance.etat.." • "..(seance.rapport or "") end
--|
--| function _G.VFX015_TAP()
--|     if seance.tap then return seance.tap() end
--|     return nil
--| end
--| function _G.VFX015_DEMO(n,taps)
--|     assert(plans[n],"Cas inconnu")
--|     return lot({{rarete=n,taps=taps or {"PERFECT","GOOD","PERFECT"}}})
--| end
--| -- Contrôle distinct des films sonores. La capture peut bloquer le rendu quelques images.
--| -- Les images sont lues en mémoire, sans sauvegarde. Une capture blanche est rejetée.
--| function _G.VFX015_CONTROLE(n,forme)
--|     assert(plans[n],"Cas inconnu")
--|     forme=forme or "A"
--|     assert(forme=="A" or forme=="B" or forme=="C","Repère A, B ou C")
--|     local function mesurer(f,p,tr,bus,signal,titre,gain,box,cam,vue)
--|         local cle,pos
--|         if p<38 and f>=38 then
--|             local c=tr.cible
--|             pos=(cam.ViewportSize-vue)*.5+Vector2.new(c.x+(forme=="B" and vue.Y*.21 or 0),c.y)
--|             cle="fond"
--|         elseif gain and tr.temps.pause and f>=tr.temps.pause[1]*30+18 and not tr.objet then
--|             local v=cam:WorldToViewportPoint(gain.m:GetBoundingBox().Position)
--|             pos=Vector2.new(v.X,v.Y)
--|             cle="objet"
--|         else return end
--|         tr[cle]="en attente"
--|         game:GetService("CaptureService"):CaptureScreenshot(function(id)
--|             local im
--|             local ok,res=pcall(function()
--|                 verifierDev()
--|                 im=game.AssetService:CreateEditableImageAsync(Content.fromUri(id))
--|                 local d=cle=="fond" and 12 or 18
--|                 local b=im:ReadPixelsBuffer(Vector2.new(math.floor(pos.X-d/2),math.floor(pos.Y-d/2)),Vector2.new(d,d))
--|                 local function canal(i)
--|                     local x=buffer.readu8(b,i)/255
--|                     return if x<=.04045 then x/12.92 else ((x+.055)/1.055)^2.4
--|                 end
--|                 local y=0
--|                 for i=0,d*d*4-1,4 do y+=.2126*canal(i)+.7152*canal(i+1)+.0722*canal(i+2) end
--|                 y/=d*d
--|                 if y>.999 then return "capture blanche, mesure écartée" end
--|                 return string.format("Y %.4f",y)
--|             end)
--|             if im then im:Destroy() end
--|             tr[cle]=if ok then res else tostring(res)
--|             print(n,cle,tr[cle])
--|         end)
--|     end
--|     return lot({{rarete=n,taps={"PERFECT","GOOD","PERFECT"},forme=forme,muet=true,
--|         cadre=Vector2.new(844,390),sonde=mesurer}})
--| end
--| if DRY_RUN then
--|     local resultats={}
--|     for _,cas in {"Commun","Or","Grosse"} do table.insert(resultats,film({sec=true,rarete=cas})) end
--|     return table.concat(resultats,"\n")
--| end
--| return _G.VFX015_DEMO(CAS)
--|
local CinemaV22={}
-- Joue un film (options posées par ShelfOpen/CinemaV22Scene) ; rend la main quand il est fini, ou arrêté par CinemaV22.Arreter().
function CinemaV22.Jouer(options)
    seance.occupe=true
    seance.annule=false
    local ok,err=pcall(film,options)
    seance.occupe=false
    if not ok then error(err,0) end
end
function CinemaV22.Arreter() seance.annule=true end
CinemaV22.Plans=plans
CinemaV22.Largeurs=LARGEURS
CinemaV22.Seance=seance
return CinemaV22
-- FIN ADAPT
