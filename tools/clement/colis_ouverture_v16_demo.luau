-- VFX-011 · v10 · 14/12 · deux mains, trois craquements puis une seule rupture après ouverture.
-- Coller le fichier entier dans execute_luau (datamodel_type = "Edit").
-- Vérifier le retour à blanc, puis passer DRY_RUN à false et choisir RARETE.
-- Recrée uniquement notre dossier Workspace/_PROTO_VFX011_ASTRA (signature vérifiée).
-- Lecture complète avec le son du DEV. Pendant le compteur seul, deux voix sur le même bus.
-- Pas de musique sur le banc. En jeu, suspendre uniquement la musique locale au début du compteur.
-- ARRET = nil pour jouer, ou "prise", "resistance", "luck2", "verrou", "tremble", "charge",
-- "ouverture", "creux", "fragments", "noir1", "arret1", "kg10" selon le poids, "gagnant",
-- "reveal", "rotation", "prix". Dès Legendary aussi "compteur", "faux1", "reprise", "blanc".
-- Les arrêts libèrent la caméra et le texte au bout de 25 secondes.
-- Lecture entière avec le son du DEV via AudioPlayer. ARRET et BALAYAGE sont silencieux.
local DRY_RUN = true
local RARETE = "Mythic" -- Common, Uncommon, Rare, Epic, Legendary, Mythic, Secret
local ARRET = nil
local TEINTE = true -- false pour la comparaison à cadrage identique
local OBJET_TEST = nil -- "Z5_TrouNoir" ou "Z6_Cerbere" avec RARETE = "Legendary"
-- Pour contrôler le cadrage d’une prise, choisir Vector2.new(844,390)
-- ou Vector2.new(667,317). La démo utilise alors cette zone au centre de la vue.
local CADRE = nil
-- BALAYAGE contrôle la géométrie à 60 images/s sans attendre le temps réel.
local BALAYAGE = false
local NOM = "_PROTO_VFX011_ASTRA"
local UI = NOM .. "_UI"
if game.PlaceId ~= 131580149465482 and game.GameId ~= 10779757060 then error("DEV ou LAB uniquement") end
assert(game:GetService("RunService"):IsEdit(), "Edit uniquement")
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
-- Cas témoins (identifiant, indice Weight.Tiers et leurres de réalisation).
local essais = {
    Common={"Z1_Canette67",1}, Uncommon={"Z2_PerroquetPirate",3},
    Rare={"Z2_Kraken",5}, Epic={"Z6_Meduse",7}, Legendary={"Z6_Pegase",9},
    Mythic={"Z6_FoudreDeZeus",10}, Secret={"Secret_ToilettesEnOr",11},
}
local ex=assert(essais[RARETE],"Rareté sans essai")
if OBJET_TEST then
    assert(RARETE=="Legendary" and (OBJET_TEST=="Z5_TrouNoir" or OBJET_TEST=="Z6_Cerbere"))
    ex={OBJET_TEST,ex[2]}
end
local info=raretes.ById[RARETE]
local rang=info.Order
local POIDS_TEST = nil -- facultatif, par exemple W.Tiers[#W.Tiers].Min
local kg = POIDS_TEST or W.Tiers[ex[2]].Min
assert(kg>=W.Min and (kg<=W.Max or W.Tail) and kg<math.huge)
local ItemWeight=require(S.ItemWeight)
local function ratio(k) return ItemWeight.ScaleFor(k) end
local function modele(id)
    local f=assert(items.ById[id],id)
    assert(not f.OutOfDraw and not f.Exclusive and not f.TutorialOnly,id)
    return assert(A.Items:FindFirstChild(f.Asset,true),f.Asset)
end
local formules=require(C.Formulas)
local revenu=require(S.Format).income(formules.RoundIncome(formules.ItemIncome(ex[1])*require(C.Mutations).IncomeMultiplier(nil,kg)))
local fiche=items.ById[ex[1]]
assert(fiche and fiche.Rarity==RARETE,"Vérifier le catalogue de cette place")
local source=modele(ex[1])
local dim=source:GetExtentsSize()
-- La hauteur de prise est commune aux sept clones. Les mains sont à 1,22 stud.
local haut=1.41
local cote=math.max(dim.X,dim.Y,dim.Z)*ratio(kg)
local intensite=sat(math.log(math.max(1,cote/haut))/math.log(ratio(W.Max)/ratio(W.Min)))
local cible=1+.25*intensite
local function centieme(x) return math.round(x*100)/100 end
local intro=.38
local grand=rang>=raretes.ById.Legendary.Order
local LuckTiers=require(S.LuckTiers)
local safe=require(C.UiMotion).SafeFlash
-- Même tirage témoin pour toutes les zones. En jeu utiliser la base du plan serveur.
local baseLuck=rayon.LuckTable[1].Luck
local hits=plan.hitsDraw(function() return 1 end)
local seuils={}
for j=1,N.CounterSteps.Min-1 do
    seuils[j]=plan.hitsFinal(baseLuck,hits,plan.hitsUpTo(#hits,j,N.CounterSteps.Min))
end
local paliers=plan.counterStops(baseLuck,plan.hitsFinal(baseLuck,hits),seuils)
-- Animation publiée 77342955189651. En Edit, StepAnimations ne livre pas Impact.
-- Le joueur ne recommence jamais son geste. Étendre uniquement la traction.
local marqueur=20/30
local prise=intro+.30
local debutChance=prise
-- On montre la chance du geste, sans facteur de zone. Le dernier cran libère la serrure.
local nbLuck=#paliers
local PUSH=.145
local arrivees={}
for j=1,nbLuck do
    local x=if nbLuck==1 then 1 else (j-1)/(nbLuck-1)
    arrivees[j]=prise+.36+.84*(x+.18*x*(1-x))
end
local I=arrivees[nbLuck]
local F=I+.32
local agitation=({1.50,1.56,1.62,1.68,1.76,1.84,1.92})[rang]
local B=F+agitation
local craquements={F+.07,F+.07+.37*agitation,F+.07+.64*agitation}
local function pousse(x)
    return .23*doux(x/.32)+.77*doux((x-.45)/.55)
end
local levee=B
local course=K.ItemGrow
local P=levee+course
local H=P+N.React.Time
-- Le Secret n'a pas de zone propre. Même choix de zone que Shared.ItemOdds.
local zones=require(C.ShelfBoxes).ZoneOdds
local zone=fiche.Zone
if not zone then
    for z,tab in zones do
        if (tab[RARETE] or 0)>0 and (not zone or z<zone) then zone=z end
    end
end
assert(zone,"Zone de tirage absente")
local luckDepart=baseLuck
local luckFinal=paliers[nbLuck]
local luckValeurs=paliers
-- Valeur affichée à l'instant t, palier atteint et temps écoulé depuis sa poussée.
local function luckA(t)
    local palier,valeur=0,luckDepart
    for j=1,nbLuck do
        local avant=luckValeurs[j-1] or luckDepart
        local debut=arrivees[j]-PUSH
        if t>=arrivees[j] then palier,valeur=j,luckValeurs[j]
        elseif t>=debut then
            valeur=avant*(luckValeurs[j]/avant)^out((t-debut)/PUSH)
            palier=j-1
            break
        else break end
    end
    return valeur,palier
end
-- Les kg changent pendant les silhouettes. Le compteur a sa propre scène ensuite.
local cibleCote=assert(odds.OneIn(ex[1],nil))
local serie={}
local nb=({4,5,6,7,8,9,10})[rang]
do
    -- Réserve : objets du tirage de la zone et des zones d'avant, de rareté ≤ au gagnant, avec modèle.
    local pool={}
    for _,f in items.List do
        if f.Id~=ex[1] and f.Zone and f.Zone<=zone and not f.Exclusive and not f.TutorialOnly
            and not f.OutOfDraw and zones[f.Zone] and (zones[f.Zone][f.Rarity] or 0)>0
            and raretes.ById[f.Rarity].Order<=rang and A.Items:FindFirstChild(f.Asset,true) then
            table.insert(pool,f)
        end
    end
    table.sort(pool,function(a,b)
        local oa,ob=raretes.ById[a.Rarity].Order,raretes.ById[b.Rarity].Order
        if oa~=ob then return oa<ob end
        if a.Zone~=b.Zone then return a.Zone<b.Zone end
        return a.Rank<b.Rank
    end)
    assert(#pool>=nb-1,"Réserve de silhouettes trop courte")
    -- Un témoin de chaque rareté disponible avant le gain. Compléter sans doublon.
    local retenus={}
    local reste=nb-1
    for i,f in pool do
        if raretes.ById[f.Rarity].Order<rang and (i==1 or pool[i-1].Rarity~=f.Rarity) then
            retenus[i]=true
            reste-=1
        end
    end
    for k=1,reste do
        local ix=1+math.floor(k*#pool/(reste+1))
        for _=1,#pool do
            if not retenus[ix] then break end
            ix=ix%#pool+1
        end
        retenus[ix]=true
    end
    for i,f in pool do
        if retenus[i] then table.insert(serie,{id=f.Id,rare=f.Rarity,zone=f.Zone}) end
    end
    table.insert(serie,{id=ex[1],rare=RARETE,zone=zone})
end
-- Durées en secondes. Les respirations sont comprises dans ces valeurs.
local poses={
    {.41,.50,.61,.84},
    {.32,.24,.53,.62,.85},
    {.32,.19,.22,.52,.62,.89},
    {.32,.18,.18,.48,.28,.59,.93},
    {.31,.16,.17,.43,.21,.27,.54,.99},
    {.31,.16,.16,.18,.43,.22,.28,.56,1.02},
    {.31,.16,.16,.17,.18,.42,.24,.31,.59,1.06},
}
local journal={}
local instant=H
local appat,ecartCote=nil,math.huge
for k,v in serie do
    v.base=poses[rang][k]
    v.debut=instant
    v.fin=instant+v.base
    v.arret=v.base>=.4
    v.genre=if k==nb then "F" else "n"
    v.elan=v.debut+.015
    v.tenue=v.debut+math.min(.30,v.base*.60,v.base-.087)
    v.blocage=v.fin-v.tenue
    instant=v.fin
    journal[k]=string.format("%.3f %s [%s] %.3f",v.debut,v.id,v.rare,v.base)
    -- Cote d’un objet existant, proche de la moyenne géométrique de 1 et de la cible.
    if grand and k<nb then
        local n=odds.OneIn(v.id,nil)
        if n and n>1 and n<cibleCote then
            local ecart=math.abs(math.log(n)-.5*math.log(cibleCote))
            if ecart<ecartCote then ecartCote,appat=ecart,n end
        end
    end
end
local nbAppats=grand and 1 or 0
local compteur=instant
local gel=compteur+({0,0,0,0,1.20,1.58,2.06})[rang]
local reprise=gel+(grand and 1.03 or 0)
local atteint=reprise+({0,0,0,0,.92,1.22,1.64})[rang]
local blancA=atteint+(grand and .50 or 0)
local T=blancA+(grand and N.Overexpose or 0)
local D=T+.32
local tour=.84+.02*(rang-1)
local L=D+tour
local classe=ItemWeight.SizeMutationFor(kg)
local avecClasse=classe~=nil
local debutPile=H
local fin=L+.94+.025*(rang-1)
if grand then
    -- Si la sélection ne contient pas de cote intermédiaire, chercher dans la zone.
    if not appat then
        for _,f in items.List do
            if f.Zone==zone and not f.OutOfDraw and not f.TutorialOnly and not f.Exclusive then
                local n=odds.OneIn(f.Id,nil)
                if n and n>1 and n<cibleCote and (not appat or n>appat) then appat=n end
            end
        end
    end
    assert(appat,"Aucune cote intermédiaire du catalogue")
end
local function compteurCote(t)
    local j=1
    for k,v in serie do if t>=v.debut then j=k end end
    if not grand or t<compteur then return j,if t>=T then cibleCote else 1 end
    if t<gel then
        local x=sat((t-compteur)/(gel-compteur))
        return j,math.max(1,math.min(appat-1,math.floor(appat^(1-(1-x)^2))))
    end
    if t<reprise then return j,appat end
    if t>=atteint then return j,cibleCote end
    local x=sat((t-reprise)/(atteint-reprise))
    -- Ralentissement local continu sous 100 et 1 000, sans verrou supplémentaire.
    local u=x*(1.12-.12*x)
    local y=u
    for _,seuil in {99,999} do
        if appat<seuil and seuil<cibleCote then
            local m=math.log(seuil/appat)/math.log(cibleCote/appat)
            local largeur=math.min(.085,m*.95,(1-m)*.95)
            local z=(u-m)/largeur
            if math.abs(z)<1 then y-=.74*(u-m)*(1-z*z)^2 end
        end
    end
    return j,math.clamp(math.floor(appat*(cibleCote/appat)^y),appat,cibleCote-1)
end
-- Une marche au plus par profil. Par priorité conserver les seuils
-- de mutation et le dernier kg réellement gagné.
local bornes={}
for i,v in W.Tiers do if i>=4 and v.Min<kg then table.insert(bornes,v.Min) end end
for _,w in {W.TitanFrom,W.CosmicFrom} do if w<kg then table.insert(bornes,w) end end
table.insert(bornes,kg)
-- Aucun ressort au milieu des changements rapides. Départs espacés d'au moins 0,38 s.
local places={nb}
for k=nb-1,1,-1 do
    local v=serie[k]
    local suivant=serie[places[1]]
    if v.base>=.23 and suivant.debut-v.debut>=.38 and suivant.tenue-v.tenue>=.38 then
        table.insert(places,1,k)
    end
end
-- Conserver les changements de classe et le vrai résultat. Écarter d'abord
-- les bornes les plus proches en proportion, indépendamment de la rareté.
for _=1,#bornes do
    if #bornes<=#places then break end
    local enlever,cout=1,math.huge
    for i,w in bornes do
        if i<#bornes and ItemWeight.SizeMutationFor(w)==ItemWeight.SizeMutationFor(w-1) then
            local intervalle=bornes[i+1]/(bornes[i-1] or W.Min)
            if intervalle<cout then cout,enlever=intervalle,i end
        end
    end
    table.remove(bornes,enlever)
end
local phasesKg={}
local depuis=W.Min
for i,val in bornes do
    local ix=places[math.ceil(i*#places/#bornes)]
    local v=serie[ix]
    v.poids=val
    v.classe=ItemWeight.SizeMutationFor(val)~=ItemWeight.SizeMutationFor(depuis)
    table.insert(phasesKg,{debut=v.elan,avant=depuis,cible=val,but=v.tenue,reprise=v.fin,fort=v.classe})
    depuis=val
end
local function poidsA(t)
    local age=math.huge
    for _,v in phasesKg do
        if t<v.but then
            local q=pousse(sat((t-v.debut)/(v.but-v.debut)))
            local k=math.min(kg,v.avant*(v.cible/v.avant)^q)
            return math.max(v.avant,math.min(v.cible-1,math.floor(k))),k,age
        end
        age=t-v.but
        if t<v.reprise then return v.cible,v.cible,age end
    end
    return kg,kg,age
end
local arrets={prise=prise,resistance=I-.05,verrou=I+.075,
    tremble=craquements[2]+.065,charge=craquements[3]+.064,ouverture=levee+course*.41,
    rebond=levee+course*.72,ouvert=P,
    reveal=T+.17,fragments=P+N.React.Time*.36,
    rotation=D+tour*.49,prix=fin-.48}
for _,v in phasesKg do arrets["kg"..v.cible]=v.but+1/24 end
arrets.creux=P-.022
for i,t in arrivees do arrets["luck"..i]=t+.05 end
if avecClasse then arrets.classe=T+.22 end
for j,v in serie do
    arrets["noir"..j]=v.debut+(v.fin-v.debut)*.60
end
arrets.gagnant=compteur-.23
if grand then
    arrets.compteur=gel-.36
    arrets.faux1=gel+.78
    arrets.reprise=reprise+.26
    arrets.blanc=blancA+N.Overexpose*.82
end
do
    local n=0
    for _,v in serie do
        if v.arret then n+=1 arrets["arret"..n]=v.tenue+v.blocage*.50 end
    end
end
assert(not ARRET or arrets[ARRET],"Arrêt indisponible")
local statut=string.format("v10 %s · %s · %g kg · %s · verrou %.3f · tremble %.3f · ouverture %.3f · index %.3f · couleur %.3f · tour %.3f · pose %.3f · fin %.3f s",
    RARETE,fiche.DisplayName,kg,revenu,I,F,B,H,T,D,L,fin)..string.format(" · Z%d · %d silhouettes · %d faux arrêts · %d paliers de chance",zone,nb,nbAppats,nbLuck)
local ancien=workspace:FindFirstChild(NOM)
assert(not ancien or (ancien:IsA("Folder") and ancien:GetAttribute("VFX011")=="Astra"),"Dossier non reconnu, conservé")
if DRY_RUN then return "Simulation sans écriture • recréer Workspace/"..NOM.." et jouer avec son • "..statut end

local starter,core=game:GetService("StarterGui"),game:GetService("CoreGui")
local cam=workspace.CurrentCamera
local vue=CADRE or cam.ViewportSize
local decalage=(cam.ViewportSize-vue)*.5
assert(decalage.X>=0 and decalage.Y>=0,"Cadre plus grand que la vue de Studio")
local avant,fov,mode,affichage=cam.CFrame,cam.FieldOfView,cam.CameraType,starter.ShowDevelopmentGui
assert(not core:FindFirstChild(UI),"Cadrage déjà en cours")
assert(not ancien or not ancien:FindFirstChild(UI,true),"Attendre la libération de la photo")
local base=CFrame.new(3200,80,3300)
local function nouveau(cl,nom,parent)
    local o=Instance.new(cl)
    o.Name=nom
    o.Parent=parent
    return o
end
local banc=nouveau("Folder",NOM,nil)
banc:SetAttribute("VFX011","Astra")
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
local ecran,actif
local voix={}
local function restaurer()
    for _,v in voix do if v.p then v.p:Stop() v.p=nil end end
    if ecran then ecran:Destroy() ecran=nil end
    if not actif then return end
    actif=false
    starter.ShowDevelopmentGui=true
    cam.CFrame,cam.FieldOfView,cam.CameraType=avant,fov,mode
    task.delay(1,function()
        if workspace.CurrentCamera==cam and not core:FindFirstChild(UI) then
            cam.CameraType=Enum.CameraType.Fixed
        end
    end)
end
-- Mesure en lecture seule de l'icône du jeu. Rappel des mesures du 14/12
-- si Studio ne donne pas accès aux pixels. Ne jamais bloquer la scène sur cette lecture.
local mesures={Z1_Canette67=.405,Z2_PerroquetPirate=.347,Z2_Kraken=.380,Z6_Meduse=.479,
    Z6_Pegase=.423,Z6_FoudreDeZeus=.354,Secret_ToilettesEnOr=.511,Z5_TrouNoir=.269,Z6_Cerbere=.263}
-- Retourne la luminance moyenne et la couleur moyenne (pondérées par l'alpha) de l'icône.
local function mesurer(id)
    local icone=A.Icons:FindFirstChild("ICON_"..id,true)
    if not icone then return nil end
    local ok,val,couleur=pcall(function()
        local img=game:GetService("AssetService"):CreateEditableImageAsync(Content.fromUri(icone.Texture))
        local taille=img.Size
        local pixels=img:ReadPixelsBuffer(Vector2.zero,taille)
        img:Destroy()
        local somme,poids,sr,sg,sb=0,0,0,0,0
        for y=0,taille.Y-1,4 do
            for x=0,taille.X-1,4 do
                local o=4*(y*taille.X+x)
                local a=buffer.readu8(pixels,o+3)
                local r,g,b=buffer.readu8(pixels,o),buffer.readu8(pixels,o+1),buffer.readu8(pixels,o+2)
                somme+=a*(.2126*r+.7152*g+.0722*b)
                sr+=a*r sg+=a*g sb+=a*b
                poids+=a
            end
        end
        return somme/(255*poids),Color3.fromRGB(sr/poids,sg/poids,sb/poids)
    end)
    if ok and val==val then return val,couleur end
    return nil
end
local function jouer()
    -- v10 · 5. Teinte par objet, légère : couleur de rareté mêlée à la couleur moyenne de l'icône
    -- quand Studio la lit, plus sombre (vers l'indigo) quand l'objet est sombre, de façon continue.
    local lu,moyenne=mesurer(ex[1])
    local luma=lu or mesures[ex[1]] or .5
    local sombre=luma<.30
    local noirceur=sat((.5-luma)/.3)
    local palette={Common="FFE3AB",Uncommon="7BF0B6",Rare="6DB7FF",Epic="B184FD",
        Legendary="FFB944",Mythic="FC6786",Secret="906AFF"}
    local nuance=Color3.fromHex(palette[RARETE])
    if moyenne then
        local h,s,_=moyenne:ToHSV()
        if s>.15 then nuance=nuance:Lerp(Color3.fromHSV(h,math.max(s,.5),.95),.5) end
    end
    nuance=nuance:Lerp(Color3.fromHex("130F38"),.88*sat(noirceur*1.6))
    local forceTeinte=({.16,.18,.20,.22,.24,.26,.28})[rang]*(1+.45*noirceur)
    banc:SetAttribute("CouleurIcone",if moyenne then moyenne:ToHex() else "illisible")
    banc:SetAttribute("LumaIcone",luma)
    banc:SetAttribute("Teinte",if TEINTE then nuance:ToHex() else "sans")
    local decor=nouveau("Model","Decor",banc)
    decor.WorldPivot=base
    local interieur=workspace.Map.Zone_1.STORE_Z1_Superette.Interior
    local function fond(obj,taille,pos,teinte)
        local m=copie(obj,decor)
        m.Size,m.CFrame,m.Color=taille,base*pos,Color3.fromHex(teinte)
        return m
    end
    local sol=fond(interieur.FloorShop,Vector3.new(46,.2,44),CFrame.new(0,-.1,-3),"A56D53")
    sol.Material=Enum.Material.WoodPlanks
    local murFond=fond(interieur.InnerWall_B,Vector3.new(56,24,.2),CFrame.new(0,12,9),"496380")
    fond(interieur.InnerWall_B,Vector3.new(37,23,.4),CFrame.new(0,11,-18),"517399")
    for j=-3,3 do
        fond(interieur.InnerWall_B,Vector3.new(4.68,6.35,.24),CFrame.new(j*5,4.6,-17.5),j%2==0 and "69B5CF" or "689CC9")
        fond(interieur.FridgeShelf_1,Vector3.new(4.65,.17,.3),CFrame.new(j*5,7.99,-17.5),"F4CA89")
    end
    for _,j in {-1,1} do
        fond(interieur.InnerWall_B,Vector3.new(.2,22,43),CFrame.new(j*16,11,-5),"444961")
        local lateral=copie(interieur.RayonsMuraux.RayonMural_1,decor)
        lateral:ScaleTo(lateral:GetScale()*6/lateral:GetExtentsSize().Y)
        local cf,d=lateral:GetBoundingBox()
        lateral:PivotTo(base*CFrame.new(j*14,d.Y/2,-6.8)*CFrame.Angles(0,j<0 and 0 or math.pi,0)*cf:ToObjectSpace(lateral:GetPivot()))
        for i=0,3 do
            local x=j*(3+i*3.4)
            fond(interieur.FridgeShelf_1,Vector3.new(.1,15,.2),CFrame.new(x,7.5,8.74),"92B4BF")
            fond(interieur.FridgeShelf_1,Vector3.new(3.12,.22,.21),CFrame.new(x,7.6,8.7),"FFE3B9")
            fond(interieur.InnerWall_B,Vector3.new(3.1,4.7,.21),CFrame.new(x,4.9,8.82),i%2==0 and "60AFBF" or "7292AC")
        end
        local mur=copie(interieur.RayonsMuraux.RayonMural_1,decor)
        local _,sz=mur:GetBoundingBox()
        mur:ScaleTo(mur:GetScale()*5/sz.Y)
        local cf,d=mur:GetBoundingBox()
        mur:PivotTo(base*CFrame.new(j*(4+math.max(d.X,d.Z)*.5),d.Y/2,6.6)
            *CFrame.Angles(0,math.pi/2-j*.19,0)*cf:ToObjectSpace(mur:GetPivot()))

    end
    local boites=nouveau("Folder","Colis",banc)
    local objets=nouveau("Folder","Objets",banc)
    local fx=nouveau("Folder","Effets",banc)
    local sons=nouveau("Folder","Son",banc)
    local box
    for _,r in raretes.List do
        if essais[r.Id] then
            local b=copie(A.Boxes["BOX_"..r.Id],boites)
            b:PivotTo(base*CFrame.new((r.Order-4)*6,0,-48))
            if r.Id==RARETE then box=b else
                for _,p in b:GetDescendants() do if p:IsA("BasePart") then p.Transparency=1 end end
            end
        end
    end
    local rig=copie(game.ServerStorage.AnimRigs.Rig_Player,banc,true)
    local tons=rig:FindFirstChildOfClass("BodyColors")
    if tons then
        local peau=Color3.fromRGB(246,195,135)
        tons.HeadColor3=peau
        tons.LeftArmColor3=peau
        tons.RightArmColor3=peau
        tons.TorsoColor3=Color3.fromRGB(43,118,184)
        tons.LeftLegColor3=Color3.fromRGB(33,43,78)
        tons.RightLegColor3=tons.LeftLegColor3
    end
    local alphasRig={}
    for _,x in rig:GetDescendants() do
        if x:IsA("BasePart") or x:IsA("Decal") then alphasRig[x]=x.Transparency end
    end
    local hum=rig:FindFirstChildOfClass("Humanoid")
    hum.EvaluateStateMachine=false
    local renvoi=rig:FindFirstChild("AnimSaves")
    if renvoi and renvoi:IsA("ObjectValue") then renvoi:Destroy() end
    hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
    local animateur=hum:FindFirstChildOfClass("Animator")
    local anim=copie(A.Animations.Player.Unbox_Open,rig)
    assert(anim.AnimationId:find("77342955189651"),"Revérifier Impact sur la nouvelle animation")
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
    local pre={anim,trefle,premierPlan}
    local sortieAudio=nouveau("AudioDeviceOutput","Sortie",sons)
    local analyseur=nouveau("AudioAnalyzer","Mesure",sons)
    local bus=nouveau("AudioFader","MixOuverture",sons)
    local function relier(a,b)
        local fil=nouveau("Wire","Liaison",sons)
        fil.SourceInstance=a
        fil.TargetInstance=b
    end
    relier(bus,sortieAudio)
    relier(bus,analyseur)
    local lecteurs={}
    for _,nom in {"Unbox_BoxSlide","Unbox_Rattle","Unbox_Open","Unbox_UpgradePop","Unbox_Smoke",
        "Unbox_OddsTick","Reveal_LandColossal","Cash_Collect"} do
        local sourceSon=assert(A.Sounds:FindFirstChild(nom,true))
        local p=nouveau("AudioPlayer",nom,sons)
        p.Asset=sourceSon.SoundId
        p.Volume=sourceSon.Volume
        p.PlaybackSpeed=sourceSon.PlaybackSpeed
        if nom=="Reveal_LandColossal" and grand then
            -- Le même lecteur sert ensuite à la couleur. La dernière pulsation finit avant le blanc.
            local filtre=nouveau("AudioEqualizer","Grave",sons)
            filtre.LowGain=0
            filtre.MidGain=-16
            filtre.HighGain=-28
            relier(p,filtre)
            relier(filtre,bus)
        else relier(p,bus) end
        lecteurs[nom]=p
        table.insert(pre,p)
    end
    local function point(n,x,y,z)
        local at=nouveau("Attachment",n,ancre)
        at.Position=Vector3.new(x,y,z)
        return at
    end
    local centre=point("Coeur",0,1,0)
    local lumiere=nouveau("PointLight","Reflet",centre)
    lumiere.Brightness=0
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
        e.Rate=0
        e.Parent=at
        table.insert(pre,e)
        return e
    end
    for _,i in {-1,1} do
        local fumee=sourceFx(A.FX.FX_Unbox_Chips:FindFirstChild("ChipDust",true),point("Poussiere",i,1,0))
        gerbes[i]={fumee=fumee}
    end
    -- Axe X commun sur l'arête arrière haute du corps. Le plan de collage
    -- des deux maillages ne sert jamais de charnière.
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
    local cuivre=teinte:Lerp(Color3.fromRGB(255,215,145),.48)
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
        panneau("Levre",x,y0,0,ep*1.14,.043,z0,cuivre)
        panneau("Levre",0,y0,z,x0-ep,.043,ep*1.14,cuivre)
        panneau("Interieur",s*(x0*.5-ep-.012),y0*.47,0,.022,y0*.88,z0-2*ep,noir)
        panneau("Interieur",0,y0*.47,s*(z0*.5-ep-.012),x0-2*ep,y0*.88,.022,noir)
    end
    local foyer=point("Sous le rebord",0,y0*.48,0)
    local reflet=nouveau("PointLight","Interieur chaud",foyer)
    reflet.Color=Color3.fromRGB(255,184,85)
    reflet.Range=y0*1.35
    reflet.Brightness=0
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
    for j=1,({4,4,5,5,6,6,7})[rang] do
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
    local longueur=math.max(dim.X,dim.Y,dim.Z)
    local presentation=cote

    local ombres={}
    local function prepare(id,noir)
        local m=copie(modele(id),objets)
        local d=m:GetExtentsSize()
        -- Les doublures noires partagent le gabarit natif du gain.
        -- Le gain et son dernier profil gardent leur échelle d’auteur.
        if id~=ex[1] then m:ScaleTo(m:GetScale()*longueur/math.max(d.X,d.Y,d.Z)) end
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
        return {m=m,l=liste,k=m:GetScale(),h=size.Y,profil=if id~=ex[1] and size.Z>math.max(size.X,size.Y)*1.12 then math.rad(65) else 0,centre=pivot:PointToObjectSpace(cf.Position)}
    end
    for _,v in serie do
        local o=prepare(v.id,true)
        o.m.Name="Silhouette_"..v.id
        table.insert(ombres,o)
    end
    local gain=prepare(ex[1],false)
    local joueurX=corpsSize.Z*.5+2.42
    local function poserRig(z)
        rig:PivotTo(base*CFrame.new(0,hum.HipHeight+rig.HumanoidRootPart.Size.Y/2,-z)*CFrame.Angles(0,math.pi,0))
    end
    poserRig(joueurX)
    box:PivotTo(base)
    for _,o in banc:GetDescendants() do
        assert(not o:IsA("LuaSourceContainer") and not o:IsA("Highlight"),"Clone à nettoyer "..o.Name)
    end
    if ancien then ancien:Destroy() end
    banc.Parent=workspace
    -- En Edit, une texture secondaire en attente ne doit jamais bloquer le pilote.
    local cp=game:GetService("ContentProvider")
    local essentiels={}
    for _,p in lecteurs do table.insert(essentiels,p) end
    table.insert(essentiels,anim)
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
    assert(banc.Parent==workspace,"Lecture remplacée")

    for _,p in rig:GetDescendants() do
        if p:IsA("BasePart") then p.CanCollide=false end
    end
    for nom,p in lecteurs do
        local debut=os.clock()
        while not p.IsReady and os.clock()-debut<2 do task.wait() end
        assert(p.IsReady and p.TimeLength>0,nom.." non chargé")
    end
    -- Deux lignes de temps. La seconde ne peut commencer que pendant le compteur.
    local repere={}
    local function son(t,nom,volume,vitesse,duree,decal,grave)
        local voie=grave and 2 or 1
        assert(not grave or (grand and t>=compteur and t+duree<=atteint+.001))
        table.insert(repere,{at=t,id=nom,v=volume,vitesse=vitesse,duree=duree,offset=decal or 0,voie=voie})
    end
    son(0,"Unbox_BoxSlide",.54,.90,.32,.045)
    son(prise,"Unbox_OddsTick",.35,.80,.07)
    for j,t in arrivees do
        son(t,"Unbox_UpgradePop",math.min(.34,.20+.05*(j-1)),.86,.125)
    end
    for j,t in craquements do
        son(t,"Unbox_Rattle",.13+.055*(j-1),.90,.13,.02)
    end
    son(levee,"Unbox_Open",.44,.76,.32,.072)
    son(P,"Unbox_Smoke",.36,.90,.205,.048)
    for _,v in serie do
        son(v.debut,"Unbox_OddsTick",v.arret and .35 or .26,.79,.064)
        if v.poids and v.poids>W.Min then
            son(v.tenue,"Unbox_UpgradePop",if v.classe then .28 else .18,.85,.080)
        end
    end
    if grand then
        local function roule(a,b,volume)
            for i=0,math.floor((b-a-.07)/.15) do
                son(a+i*.15,"Unbox_OddsTick",volume,.82,.055)
            end
        end
        roule(compteur,gel,.15)
        roule(reprise,atteint,.21)
        local function coeur(a,b,volume)
            for i=0,math.floor((b-a-.19)/.37) do
                son(a+i*.37,"Reveal_LandColossal",volume,.74,.18,.295,true)
            end
        end
        coeur(compteur,gel,.12)
        son(gel+.20,"Reveal_LandColossal",.24,.70,.79,.295,true)
        coeur(reprise,atteint,.19)
    end
    son(T,"Reveal_LandColossal",.74,.91,.50,.295)
    son(L,"Cash_Collect",.46,.82,.39)
    table.sort(repere,function(a,b)
        if a.at==b.at then return a.voie<b.voie end
        return a.at<b.at
    end)
    local dernierCue={}
    for i,cue in repere do
        local sample=lecteurs[cue.id]
        cue.duree=math.min(cue.duree,(sample.TimeLength-cue.offset)/cue.vitesse)
        local prev=dernierCue[cue.voie]
        assert(cue.duree>0 and (not prev or prev.at+prev.duree<=cue.at+.0001),"Chevauchement "..cue.id)
        dernierCue[cue.voie]=cue
        sons:SetAttribute(string.format("Geste%02d",i),string.format("%.4f %s %.4f s vol %.3f x%.2f départ %.3f voie %d",
            cue.at,cue.id,cue.duree,cue.v,cue.vitesse,cue.offset,cue.voie))
    end
    local suivant,picSon,lances=1,0,0
    local function mixer(t)
        if ARRET or BALAYAGE then return end
        picSon=math.max(picSon,analyseur.RmsLevel)
        for _,v in voix do
            if v.p then
                if t>=v.fin then v.p:Stop() v.p=nil
                else v.p.Volume=v.volume*sat((v.fin-t)/.023) end
            end
        end
        -- Un même rendu peut franchir simultanément le tic et le grave.
        for i=suivant,#repere do
            if t<repere[i].at then break end
            local cue=repere[suivant]
            local p=lecteurs[cue.id]
            if p.IsPlaying then p:Stop() end
            if cue.id=="Reveal_LandColossal" and grand then
                sons.Grave.MidGain=cue.voie==2 and -16 or 0
                sons.Grave.HighGain=cue.voie==2 and -28 or 0
            end
            p.Volume=cue.v
            p.PlaybackSpeed=cue.vitesse
            p.TimePosition=cue.offset
            p:Play()
            voix[cue.voie]={p=p,fin=cue.at+cue.duree,volume=cue.v}
            lances+=1
            suivant+=1
        end
    end
    banc:SetAttribute("Compteur",grand)
    banc:SetAttribute("Appat",appat)
    banc:SetAttribute("CompteurDebut",grand and compteur or nil)
    banc:SetAttribute("Gel",grand and gel or nil)
    banc:SetAttribute("Reprise",grand and reprise or nil)
    banc:SetAttribute("NombreFragments",#blocs)
    banc:SetAttribute("V10Fins",string.format("%.3f / %.3f / %.3f / %.3f / %.3f",B,H,T,L,fin))
    banc:SetAttribute("Croissance",cible)
    banc:SetAttribute("RatioJeu",ratio(kg))
    banc:SetAttribute("Impact",I)
    banc:SetAttribute("CleImpact",marqueur)
    banc:SetAttribute("IndexNoir",table.concat(journal," | "))
    banc:SetAttribute("Zone",zone)
    banc:SetAttribute("Appats",nbAppats)
    banc:SetAttribute("Silhouettes",nb)
    local lu={}
    for j,v in luckValeurs do lu[j]=string.format("%.3f→%s",arrivees[j],LuckTiers.format(v)) end
    banc:SetAttribute("PaliersChance",table.concat(lu," / "))
    banc:SetAttribute("Fins",string.format("I %.3f F %.3f B %.3f P %.3f H %.3f blanc %.3f T %.3f D %.3f L %.3f fin %.3f",I,F,B,P,H,blancA,T,D,L,fin))
    banc:SetAttribute("DebutBlanc",grand and blancA or nil)
    banc:SetAttribute("DebutFragments",P)
    banc:SetAttribute("NombreSons",#repere)
    banc:SetAttribute("DebutChance",debutChance)
    local piste=animateur:LoadAnimation(anim)
    piste.Looped=false
    piste:Play(0,1,0)
    local depart=os.clock()
    while piste.Length<=0 and os.clock()-depart<N.ClientMargin do task.wait() end
    assert(piste.Length>0,"Animation non chargée")
    banc:SetAttribute("DureeAnimation",piste.Length)
    task.wait()
    actif=true
    starter.ShowDevelopmentGui=false
    cam.CameraType=Enum.CameraType.Scriptable
    cam.FieldOfView=cine.Camera.Fov
    -- Le texte suit la vue, y compris dans les captures Edit du MCP.
    local support=point("Cadre",0,0,0)
    ecran=nouveau("BillboardGui",UI,fx)
    ecran.Adornee=support
    ecran.AlwaysOnTop=false
    ecran.LightInfluence=0
    ecran.Size=UDim2.fromOffset(vue.X,vue.Y)
    local blanc=Color3.new(1,1,1)
    local hex=Color3.fromHex
    ecran.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    banc:SetAttribute("EtatIcone",tostring(cp:GetAssetFetchStatus(unique)))
    banc:SetAttribute("TrefleUnique",trefle.Image)
    local Tween=game:GetService("TweenService")
    -- Les bords accompagnent la reprise et la couleur. Pas de flash sur la traction.
    local chocs={}
    local function accent(t,force,bord) table.insert(chocs,{t,force,bord==true}) end
    for j,at in arrivees do accent(at,.18+.05*(j-1)) end
    accent(B,.31)
    if grand then accent(reprise,.33,true) end
    for _,ph in phasesKg do
        if ph.cible>W.Min then accent(ph.but,if ph.fort then .52 else .24,ph.fort) end
    end
    accent(T,grand and .61 or .39,grand)
    accent(L,.24)
    -- Couche derrière les textes. Aucune modification du rendu global.
    local voile=nouveau("Frame","Teinte",ecran)
    voile.BackgroundColor3=nuance
    voile.Size=UDim2.fromScale(1,1)
    voile.ZIndex=0
    voile.BorderSizePixel=0
    local degrade=nouveau("UIGradient","Centre clair",voile)
    degrade.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),
        NumberSequenceKeypoint.new(.5,sombre and .60 or .45),NumberSequenceKeypoint.new(1,0)})
    local barres={}
    for i=1,2 do
        local v=nouveau("Frame",i==1 and "CinemaHaut" or "CinemaBas",ecran)
        v.ZIndex=40
        v.BorderSizePixel=0
        v.BackgroundColor3=Color3.new()
        v.AnchorPoint=Vector2.new(0,i-1)
        v.Position=UDim2.fromScale(0,i-1)
        barres[i]=v
    end
    -- Voile de scène derrière les textes. Le creux central garde le contour noir lisible.
    local nuitScene=nouveau("Frame","Penombre",ecran)
    nuitScene.BorderSizePixel=0
    nuitScene.Size=UDim2.fromScale(1,1)
    nuitScene.BackgroundColor3=Color3.new()
    nuitScene.ZIndex=1
    local reserveCentre=nouveau("UIGradient","Fenetre",nuitScene)
    reserveCentre.Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.30,0),
        NumberSequenceKeypoint.new(.5,.31),NumberSequenceKeypoint.new(.70,0),NumberSequenceKeypoint.new(1,0)})
    local fondu=nouveau("Frame","SortieDuNoir",ecran)
    fondu.BorderSizePixel=0
    fondu.ZIndex=3
    fondu.Size=UDim2.fromScale(1,1)
    fondu.BackgroundColor3=Color3.new(1,1,1)
    local retraitBarre=0
    local function cinema(t)
        local entree=doux(t/.30)
        local sortie=doux((fin-t)/.32)
        retraitBarre=math.round(vue.Y*.06*entree*sortie)
        for _,v in barres do
            v.Size=UDim2.new(1,0,0,retraitBarre)
            v.Visible=retraitBarre>0
        end
        local gain=doux((t-B)/.35)
        local pic=doux((t-blancA)/.10)*(1-doux((t-T-.20)/.49))
        local obscur=.10*doux((t-I)/.39)+.15*doux((t-B)/.30)+.11*doux((t-H)/.37)
        if grand then
            obscur+=.22*doux((t-compteur)/.48)+.30*doux((t-gel)/.53)
                -.16*doux((t-reprise)/.29)-.14*doux((t-atteint)/.40)
        end
        obscur*=1-doux((t-blancA)/(grand and N.Overexpose or .23))
        nuitScene.BackgroundTransparency=1-obscur
        nuitScene.Visible=obscur>.001
        banc:SetAttribute("TransmissionBords",1-obscur)
        local eclair=grand and doux((t-blancA)/(N.Overexpose*.74))*(1-doux((t-T)/.195)) or 0
        fondu.Visible=eclair>.001
        fondu.BackgroundTransparency=1-eclair
        local alpha=if TEINTE then forceTeinte*(.49+.51*gain+.28*pic)*entree*sortie*(1-obscur) else 0
        -- Préserver les blancs et le vrai matériau à la pose des objets clairs.
        if not sombre then alpha*=1-doux((t-T-.20)/(L-T-.20)) end
        voile.BackgroundTransparency=1-alpha
        voile.Visible=alpha>.0001
    end
    local bords={}
    for i=1,4 do
        local horizontal=i<=2
        local bordEcran=nouveau("Frame","FlashBord",ecran)
        bordEcran.Size=if horizontal then UDim2.fromScale(.23,1) else UDim2.fromScale(1,.25)
        bordEcran.Position=UDim2.fromScale(i==2 and .77 or 0,i==4 and .75 or 0)
        bordEcran.BorderSizePixel=0
        local grad=nouveau("UIGradient","Fondu",bordEcran)
        grad.Rotation=({0,180,90,270})[i]
        grad.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.36,.79),NumberSequenceKeypoint.new(1,1)})
        bords[i]=bordEcran
    end
    local zoomHud=1
    local function flash(t,c)
        local fov,flashMax=0,0
        for _,choc in chocs do
            local dt=t-choc[1]
            if dt>=0 and dt<=math.max(safe.FlashTime,safe.FovInTime+safe.FovOutTime) then
                local attaque=Tween:GetValue(sat(dt/safe.FovInTime),safe.FovStyle,Enum.EasingDirection.Out)
                local retour=Tween:GetValue(sat((dt-safe.FovInTime)/safe.FovOutTime),safe.FovStyle,Enum.EasingDirection.Out)
                local a=Tween:GetValue(sat(dt/safe.FlashTime),safe.FlashStyle,Enum.EasingDirection.Out)
                fov=math.max(fov,choc[2]*attaque*(1-retour))
                if choc[3] then flashMax=math.max(flashMax,math.min(1,choc[2]*1.25)*(1-a)) end
            end
        end
        for _,b in bords do
            b.BackgroundColor3=c:Lerp(blanc,.72)
            b.BackgroundTransparency=1-(1-safe.FlashFrom)*flashMax
            b.Visible=flashMax>.003
        end
        zoomHud=1+.14*fov
        return safe.FovAdd*fov
    end
    -- Essai 4 du LAB, ouverture_lab_v4.luau. Largeurs des glyphes mises
    -- en cache avant le départ pour ne jamais attendre pendant le compteur.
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

    -- Marge conservatrice sur le texte peint (pas le Frame transparent de 1 400 px).
    -- Taille de la police, contour, ombre et largeur mesurée avant l'animation.
    local marge=math.huge
    local images=0
    local function cadre(x,y,demiL,demiH)
        marge=math.min(marge,x-demiL,vue.X-x-demiL,y-demiH-retraitBarre,vue.Y-y-demiH-retraitBarre)
    end
    local function coteLab(ui)
        -- cote fixe en bas (ScreenGui en jeu) : « 1 IN » blanc + le nombre, plaque floue derrière
        local coteBloc = frame(ui, "Cote", 14, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.837), Size = UDim2.fromOffset(10, 10) })
        local coteEchelle = Instance.new("UIScale")
        coteEchelle.Parent = coteBloc
        local plaque = {}
        for i = 1, 4 do
            local f = frame(coteBloc, "Plaque_" .. i, i, {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(150 + i * 45, 34 + i * 12),
                BackgroundColor3 = hex("5E5878"),
            })
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0.5, 0)
            c.Parent = f
            plaque[5 - i] = f
        end
        local TAILLE_COTE = 45 -- capitales ≈ 3,6 % de l'écran à l'échelle 1
        local coteIn = ligne(coteBloc, "OneIn", TAILLE_COTE, hex("0F0A1E"), 0, 10)
        local coteNb = ligne(coteBloc, "Nombre", TAILLE_COTE, hex("0F0A1E"), 0, 11)
        for _, L in { coteIn, coteNb } do
            L.ombre.Visible = false -- pas d'ombre sur la cote
            L.holder.Size = UDim2.fromOffset(600, TAILLE_COTE * 1.4)
            L.texte.TextXAlignment = Enum.TextXAlignment.Left
        end
        coteIn.ecrire("1 IN")
        coteIn.couleurs(Color3.new(1, 1, 1), Color3.new(1, 1, 1), Color3.new(1, 1, 1))
        local largeurs = {}
        local function largeur(s)
            if not largeurs[s] then
                local prm = Instance.new("GetTextBoundsParams")
                prm.Text = s
                prm.Font = FONT
                prm.Size = TAILLE_COTE
                prm.Width = 4000
                largeurs[s] = TextService:GetTextBoundsAsync(prm).X
            end
            return largeurs[s]
        end
        local wIn=largeur("1 IN")
        local chiffres={}
        for i=0,9 do chiffres[tostring(i)]=largeur(tostring(i)) end
        chiffres[","]=largeur(",")
        local function milliers(x)
            local txt=tostring(math.floor(x))
            local res=txt:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
            return res
        end
        local facteurVue=math.min(vue.Y/608,vue.X/920)
        return function(t)
            coteBloc.Visible=grand and t>=compteur and t<T
            if not coteBloc.Visible then return end
            local _,val=compteurCote(t)

            local nombre=milliers(val)
            local wNb=0
            for ch in nombre:gmatch(".") do wNb+=chiffres[ch] end
            local esp=TAILLE_COTE*.3
            local tot=wIn+esp+wNb
            local progression=sat((t-compteur)/(blancA-compteur))
            local pop=if t>=reprise then (1-doux((t-reprise)/.21)) else (1-doux((t-compteur)/.21))
            coteEchelle.Scale=math.min(facteurVue*(.97+.13*progression)*(1+.09*pop)*zoomHud,
                (vue.Y*.155-retraitBarre)/(TAILLE_COTE*.94),vue.X*.68/tot)
            cadre(vue.X*.5,vue.Y*.837,tot*.67*coteEchelle.Scale,TAILLE_COTE*.94*coteEchelle.Scale)
            coteNb.ecrire(nombre)
            if progression<.33 then
                coteNb.couleurs(hex("FFFEFF"),hex("FFFEFF"),hex("FFFEFF"))
                coteNb.strokes[2].Color=hex("090810")
            elseif progression<.65 then
                coteNb.couleurs(hex("F6EBFF"),hex("EAE0FA"),hex("DDD5F6"))
                coteNb.strokes[2].Color=hex("090810")
            else
                coteNb.couleurs(hex("FFE0AA"),hex("F6D097"),hex("EFC185"))
                coteNb.strokes[2].Color=hex("160B0C")
            end
            coteIn.holder.Position=UDim2.fromOffset(-tot/2+300,0)
            coteNb.holder.Position=UDim2.fromOffset(-tot/2+wIn+esp+300,0)
            for i,f in plaque do
                f.BackgroundTransparency=.86
                f.Size=UDim2.fromOffset(tot*(.7+i*.16),TAILLE_COTE*(.75+i*.28))
            end
        end
    end
    local afficherCote=coteLab(ecran)
    -- Essai 4 du LAB, mêmes TextLabel frères et mêmes couleurs que la pile.
    local function textesLab(ui)
        local pile = frame(ui, "Pile", 6, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(1, 1) })
        local pileEchelle = Instance.new("UIScale")
        pileEchelle.Parent = pile
        -- tailles à l'échelle finale (×1) : capitales 2,9 / 5,8 / 4,8 / 3,4 % de l'écran
        -- tour 2 : nom +12 %, classe +20 %, poids +15 % ; contours et dégradés de la critique
        local lNom = ligne(pile, "ItemName", 40, hex("160F14"), 0.12, 1)
        local lRarete = ligne(pile, "Rarity", 68, hex("482500"), 0.21, 2)
        local lClasse = ligne(pile, "SizeClass", 69, hex("16071B"), 0.19, 3)
        local lPoids = ligne(pile, "Weight", 45, hex("140617"), 0.16, 4)
        lRarete.ombre.TextColor3 = hex("351900")
        lRarete.strokes[1].Color = hex("351900")
        lNom.ecrire(fiche.DisplayName)
        lNom.couleurs(hex("FFFFFF"), hex("FFF9EA"), hex("FFF3D6"))
        lRarete.ecrire(info.DisplayNameUpper .. "!")
        lRarete.couleurs(hex("FFF9CF"), hex("FADF9F"), hex("F4C579"))
        lClasse.ecrire(string.upper(classe or "") .. "!")
        lClasse.couleurs(hex("F7ABE3"), hex("EE8BCF"), hex("E66ABB"))
        local unite=math.min(vue.Y/742,vue.X/990)
        local vert=V.WeightColors[2]
        local function couleurLigne(l,p)
            l.couleurs(hex(p.Top),hex(p.Mid),hex(p.Bottom))
        end
        local revenuLab=ligne(ui,"Revenu",54,hex("140617"),.16,7)
        couleurLigne(revenuLab,vert)
        revenuLab.ecrire(revenu)
        revenuLab.holder.Position=UDim2.fromScale(.5,.857)
        local rangee=frame(ui,"Chance",7,{AnchorPoint=Vector2.new(.5,.5),
            Position=UDim2.fromScale(.5,.170),Size=UDim2.fromOffset(1,1)})
        local sautChance=nouveau("UIScale","Entree",rangee)
        local luck=ligne(rangee,"Luck",55,hex("140617"),.16,2)
        couleurLigne(luck,vert)
        local mesure=Instance.new("GetTextBoundsParams")
        local Style=require(game.StarterPlayer.StarterPlayerScripts.Client.Controllers.ShelfOpen.LuckTierStyle)
        local function texteChance(valeur)
            if LuckTiers.on() then return LuckTiers.text(valeur) end
            return plan.luckText(valeur)
        end
        mesure.Text=texteChance(luckFinal)
        mesure.Font=FONT
        mesure.Size=luck.taille
        mesure.Width=4000
        local largeurTexte=TextService:GetTextBoundsAsync(mesure).X
        local largeurs={}
        local glyphes={}
        local function mesureRapide(texte)
            local largeur=0
            for _,code in utf8.codes(texte) do largeur+=glyphes[code] or 48 end
            return largeur
        end
        for _,code in utf8.codes("×0123456789.KMBT LUCK") do
            mesure.Text=utf8.char(code)
            glyphes[code]=TextService:GetTextBoundsAsync(mesure).X
        end
        for _,l in {lNom,lRarete,lPoids,lClasse,revenuLab} do
            mesure.Text=if l==lPoids then ItemWeight.Format(kg) else l.texte.Text
            mesure.Size=l.taille
            largeurs[l]=TextService:GetTextBoundsAsync(mesure).X+2*l.taille*.15
        end
        local function verifier(l,x,y,k)
            local z=k*l.echelle.Scale
            cadre(x,y,largeurs[l]*z*.5,l.taille*.80*z)
        end
        luck.holder.Position=UDim2.fromOffset(40,0)
        trefle.Position=UDim2.fromOffset(-largeurTexte/2,0)
        trefle.Parent=rangee
        luck.strokes[2].StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize
        luck.strokes[2].Thickness=.10
        -- Set conserve les Tier_NN mais ne reçoit aucun point d'émission 3D.
        local style=Style.new(luck.texte,trefle,nil,nil)
        local dernierTemps=0
        local function entree(u) return 1+1.4*(1-out((u-1/24)/.2)) end
        local function sortie(l,u)
            l.alpha(sat(1-u/.2))
            local a=sat(1-(u-.04)/.13)
            l.ombre.TextTransparency=a
            l.strokes[1].Transparency=a
        end
        local function chance(t,multiplicateur,delta,tier)
            local valeur=multiplicateur
            luck.ecrire(texteChance(valeur))
            local echelle=1
            if style then
                Style.Step(style,math.max(0,t-dernierTemps))
                Style.Set(style,valeur)
                echelle=Style.Scale(style)
                banc:SetAttribute("TierLuck",style.index)
            end
            dernierTemps=t
            banc:SetAttribute("LuckLue",valeur)
            local bump=if tier>0 then 1+.17*(1-doux(delta/.20)) else 1
            local suivant=arrivees[tier+1]
            if suivant then bump-=.10*doux((t-suivant+.13)/.07) end
            sautChance.Scale=math.min(unite*math.min(1.33,entree(t-intro))*bump*echelle*zoomHud,
                (vue.Y*.165-retraitBarre)/46)
            local w=mesureRapide(luck.texte.Text)
            if w<=0 then w=largeurTexte end
            trefle.Position=UDim2.fromOffset(-w/2-5,0)
            cadre(vue.X*.5,vue.Y*.170,(math.max(w,largeurTexte)*.5+55)*sautChance.Scale,46*sautChance.Scale)
            if B-t<.20 then sortie(luck,B-t) end
            premierPlan.ImageTransparency=sat(1-(B-t)/.2)
            banc:SetAttribute("TrefleCharge",premierPlan.IsLoaded)
        end
        -- ouverture_v5_sequence, attaque à +13 % selon le dernier retour.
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
        local dernierPalier,passage=1,-1
        return function(t,multiplicateur,delta,tier)
            rangee.Visible=t>=intro and t<B
            if rangee.Visible then chance(t,multiplicateur,delta,tier) end
            pile.Visible=t>=debutPile
            revenuLab.holder.Visible=t>=L
            if not pile.Visible then return end
            local u=t-debutPile
            local kilos,_,ageKg=poidsA(t)
            local index=compteurCote(t)
            local profil=serie[index]
            local titre=raretes.ById[profil.rare]
            lRarete.holder.Visible=true
            lNom.holder.Visible=t>=T+.25
            lRarete.ecrire(titre.DisplayNameUpper..(t>=T and "!" or ""))
            if t<T then
                local tint=titre.Color or hex("FFCC73")
                lRarete.couleurs(blanc,tint:Lerp(blanc,.38),tint)
            else
                lRarete.couleurs(hex("FFF9CF"),hex("FADF9F"),hex("F4C579"))
            end
            banc:SetAttribute("RareteLue",profil.rare)
            local choix=1
            for i,c in V.WeightColors do if kilos>=c.From then choix=i end end
            if choix~=dernierPalier then dernierPalier,passage=choix,t end
            local c=V.WeightColors[choix]
            local pulse=c.Pulse*(1-sat((t-passage)/V.PulseTime))^2
            lPoids.ecrire(ItemWeight.Format(kilos))
            couleurLigne(lPoids,c)
            local mot=ItemWeight.SizeMutationFor(kilos)
            local ressort=ressortKg(ageKg)
            lPoids.echelle.Scale=math.min(1.26,math.max(1+pulse,ressort))*1.12
            lClasse.holder.Visible=mot~=nil
            lClasse.ecrire(mot and string.upper(mot).."!" or "")
            banc:SetAttribute("TailleLue",mot or "")
            local passageCouleur=doux((t-blancA)/(grand and N.Overexpose or .22))
            local y=vue.Y*(.238+.087*passageCouleur)
            local sc=unite*zoomHud
            local choc=1+.065*(1-doux((t-profil.debut)/.115))
            lRarete.echelle.Scale=(.87+.08*passageCouleur)*choc
            lRarete.holder.Position=UDim2.fromOffset(0,-68)
            lNom.holder.Position=UDim2.fromOffset(0,-135)
            lClasse.echelle.Scale=.86*(1+.11*(1-doux(ageKg/.17)))
            local xPoids=if mot=="Huge" then 127 elseif mot then 192 else 0
            lClasse.holder.Position=UDim2.fromOffset(mot=="Huge" and -125 or -153,0)
            lPoids.holder.Position=UDim2.fromOffset(xPoids,0)
            pileEchelle.Scale=sc
            pile.Position=UDim2.fromOffset(vue.X*.5,y)
            revenuLab.echelle.Scale=unite*(1+.10*(1-sat((t-L)/V.PulseTime))^2)*zoomHud
            for _,l in {lNom,lRarete,lPoids,lClasse} do
                if l.holder.Visible then
                    verifier(l,vue.X*.5+l.holder.Position.X.Offset*sc,y+l.holder.Position.Y.Offset*sc,sc)
                    sortie(l,fin-t)
                end
            end
            if revenuLab.holder.Visible then
                verifier(revenuLab,vue.X*.5,vue.Y*.857,1)
                sortie(revenuLab,fin-t)
            end
            banc:SetAttribute("PoidsAffiche",kilos)
        end
    end
    local presenter=textesLab(ecran)
    local ambre=hex("FFB33B")
    local nuit=hex("0B1231")
    local function impulsion(age,duree)
        if age<0 or age>duree then return 0 end
        local x=age/duree
        return math.sin(math.pi*x)*(1-x)*1.61
    end
    local precedent=-1
    local ecart,angleFinal=0,0
    local function pose(t)
        local d=t-B
        local r=t-T
        local av=doux((t-prise)/(I-prise))
        local multiplicateur,tier=luckA(t)
        local dernier=if tier>0 then arrivees[tier] else prise
        local delta=t-dernier
        -- Chaque palier de chance claque sur le couvercle (de plus en plus fort).
        local bond=if tier>0 then impulsion(delta,.17) else 0
        local libre=impulsion(t-I,.30)
        -- Trois bascules lisibles à 30 i/s. L’impulsion s'éteint entre les craquements.
        local u=sat((t-F)/agitation)
        local tension,secousse,vibration=0,0,0
        for j,at in craquements do
            local duree=.30+.025*j
            local age=t-at
            local q=sat(age/duree)
            local pousseInterne=impulsion(age,duree)
            local sens=j==2 and -1 or 1
            local force=(.38+.2*j)
            vibration+=sens*math.rad(5+2*j)*math.sin(2*math.pi*q)*(1-q)
            secousse+=force*pousseInterne
            tension+=({.18,.32,.5})[j]*doux(q*1.65)
        end
        local calme=1-doux((t-levee)/.12)
        vibration+=math.rad(1.9)*math.sin(2*math.pi*8*(t-F))*tension*calme
        local couleur=info.Rainbow and Color3.fromHSV((.56+t*.21)%1,.76,1) or info.Color
        local facteur=1+(cible-1)*tension
        -- Blanchiment léger : la lumière intérieure fait le travail, pas un flash.
        local chargeBlanche=math.min(.42,.05*av+.22*tension+.10*libre)*(1-doux((t-levee)/course))
        local vol=if t>=H then 1 else sat((t-P)/N.React.Time)
        local poof=if t>=P+N.React.Time*.5 then 1 else doux((vol-.08)/.42)
        local recul=doux((t-P)/N.React.Time)
        local retrait=(1-.51*recul)*(1-.24*poof)
        local sx=math.min(1.25,facteur)*retrait
        local sy=sx
        local lift=out(t/intro)
        local saut=secousse*haut*.15+math.abs(math.sin(vibration))*taille.X*sx*.5
        local centreY=math.sin(math.pi*lift)*N.BoxHop*.21+bond*.05*(1+.35*tier)+saut
        local bas=base*CFrame.new(largeur*vibration*.31,centreY-largeur*.018*recul,(1-lift)*N.BoxOut+largeur*.265*recul)
            *CFrame.Angles(-.061*secousse,0,vibration)
        local ouverture=sat((t-levee)/course)
        local angle
        if d<0 then angle=(3+2.2*tier)*bond+10*libre+4*secousse
        elseif ouverture<.72 then angle=108*doux(ouverture/.72)
        elseif ouverture<.88 then angle=108-7*doux((ouverture-.72)/.16)
        else angle=101+3*doux((ouverture-.88)/.12) end
        angleFinal=angle
        local assombrir=recul*.72
        local k=Vector3.new(sx,sy,sx)
        local axe=bord*k
        local capot=bas*CFrame.new(axe)*CFrame.Angles(math.rad(angle),0,0)*CFrame.new(-axe)
        for _,e in morceaux do
            local x=e.x
            x.Size=e.size*k
            local localCF=CFrame.new(e.cf.Position*k)*e.cf.Rotation
            x.CFrame=(e.lid and capot or bas)*localCF
            if e.lid then
                local fixe=x.CFrame:PointToWorldSpace(localCF:PointToObjectSpace(axe))
                ecart=math.max(ecart,(fixe-bas:PointToWorldSpace(axe)).Magnitude)
            end
            x.Color=e.c:Lerp(blanc,chargeBlanche):Lerp(nuit,assombrir)
            x.Transparency=e.alpha+(1-e.alpha)*poof
        end
        if precedent<B and t>=B then banc:SetAttribute("LargeurOuverture",box:GetExtentsSize().X) end
        for _,bloc in blocs do
            local q=sat((vol-bloc.retard)/(1-bloc.retard))
            local part=bloc.m
            if q>0 and q<1 then
                local p=bloc.p+bloc.v*q-Vector3.yAxis*(q*q*.82)
                local angleBloc=bloc.spin*q
                part.CFrame=base*CFrame.new(largeur*Vector3.new(p.X+math.sign(p.X)*.46*out(q/.45),math.max(.028,p.Y),p.Z+.26))
                    *CFrame.Angles(angleBloc.X,angleBloc.Y,angleBloc.Z)
                part.Transparency=1-doux(q/.20)*(1-doux((q-.54)/.46))
            else part.Transparency=1 end
        end
        local h=haut*facteur
        local hautCorps=bord.Y*facteur
        local reserve=tier/nbLuck
        local fuite=if d<0 then math.min(1,.57*bond+.85*libre+.26*reserve+.68*tension) else math.sin(math.pi*ouverture)
        fente.Enabled=fuite>.01
        fente.Color=ColorSequence.new(blanc,couleur:Lerp(blanc,.72))
        fente.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.18,1-fuite*.69),NumberSequenceKeypoint.new(.82,1-fuite*.69),NumberSequenceKeypoint.new(1,1)})
        fente.Width0=h*(.045+.023*bond)*fuite
        fente.Width1=fente.Width0
        for i,at in {fente.Attachment0,fente.Attachment1} do
            at.Position=base:PointToObjectSpace(bas:PointToWorldSpace(Vector3.new((i-1.5)*corpsSize.X*sx*.94,
                axe.Y+bond*h*.074,-taille.Z*sx*.51)))
        end
        -- Un seul parcours monotone de la piste, à vitesse native avant et après l’effort.
        local xRig=joueurX-.13+.64*doux((t-I)/.48)
        poserRig(xRig)
        local ta=if t<prise then math.max(0,t-intro)
            elseif t<I-.09 then .30+(marqueur-.39)*sat((t-prise)/(I-.09-prise))
            else marqueur+t-I
        if piste.IsPlaying then
            piste.TimePosition=math.min(ta,piste.Length-.001)
            animateur:StepAnimations(math.max(0,t-math.max(precedent,0)))
        end
        for p,alpha in alphasRig do
            p.Transparency=alpha+(1-alpha)*doux((t-I-.20)/.20)
        end
        local idx=compteurCote(t)
        local etape=serie[idx]
        local age=t-etape.debut
        local noir=t>=H and t<blancA
        local bloque=grand and t>=gel and t<reprise
        local pic=if r<0 then 0 elseif r<.12 then out(r/.12) else 1-doux((r-.12)/.24)
        local arrivee=sat((t-D)/tour)
        local rotation=math.rad(360-22)*doux(arrivee)
        local kilos,continu,ageKg=poidsA(t)
        local masse=ratio(continu)
        local rebondKg=.11*impulsion(ageKg,.20)
        local echelle=masse*(1+rebondKg+.087*pic+.03*math.sin(math.pi*arrivee))
        local coteActuel=longueur*masse
        local altitude=coteActuel*(.38*(1-doux(arrivee))+.15*math.sin(math.pi*arrivee))
        local sujet=altitude+gain.h*echelle*.5
        local centreNoir=coteActuel*.91
        if t>=H then
            local _,coteLue=compteurCote(t)
            assert(kilos<=kg and continu<=kg and coteLue<=cibleCote)
            local ancienKg=banc:GetAttribute("PoidsAffiche") or W.Min
            local ancienneCote=banc:GetAttribute("CoteLue") or 1
            assert(ancienKg<=kilos and ancienneCote<=coteLue,"Compteur en recul")
            if bloque then assert(coteLue==appat and kilos==kg,"Palier instable") end
            banc:SetAttribute("CoteLue",coteLue)
            banc:SetAttribute("KgContinu",continu)
            banc:SetAttribute("RatioInstant",masse)
        end
        local function placer(o,kObjet,y,angleY)
            o.m:ScaleTo(o.k*kObjet)
            o.m:PivotTo(base*CFrame.new(0,y+o.h*kObjet*.5,0)
                *CFrame.Angles(0,angleY,0)*CFrame.new(-o.centre*kObjet))
        end
        local morceauxNoirs=0
        for j,o in ombres do
            local visible=t>=H and j==idx and r<0
            if visible then
                local tailleNoir=masse*(1+rebondKg)
                if noir then
                    local attaque=math.min(.11,(etape.fin-etape.debut)*.4)
                    if etape.arret and etape.genre=="n" then tailleNoir*=1+.08*impulsion(t-etape.tenue,.16) end
                    tailleNoir*=1-(idx==nb and .06 or .16)*(1-out(age/attaque))
                    if grand and t>=reprise then tailleNoir*=1+.067*impulsion(t-reprise,.24) end
                end
                -- Centre commun à toutes les formes, sans glissement latéral.
                local y=centreNoir-o.h*tailleNoir*.5
                placer(o,tailleNoir,y,o.profil)
                morceauxNoirs+=1
            end
            for x,alpha in o.l do
                x.Transparency=visible and alpha or 1
                x.Color=t>=blancA and blanc or Color3.new(0,0,0)
            end
        end
        if noir then assert(morceauxNoirs==1,"Une seule silhouette à la fois") end
        for x,alpha in gain.l do x.Transparency=r>=0 and alpha or 1 end
        if r>=0 then placer(gain,echelle,altitude,rotation) end
        if r>=0 and r<=.18 then banc:SetAttribute("PicObserve",math.max(banc:GetAttribute("PicObserve") or 0,echelle/ratio(kg))) end
        if precedent<T and t>=T or precedent<L and t>=L then
            local dims=gain.m:GetExtentsSize()
            banc:SetAttribute(t<L and "ObjetSorti" or "ObjetRevele",math.max(dims.X,dims.Y,dims.Z))
            banc:SetAttribute("HauteurObjet",dims.Y)
        end
        local mix=doux(ouverture)
        local seul=doux(arrivee)
        local transition=doux((t-I+.12)/1.01)
        local distance=6.28-.98*transition+.48*mix+1.1*(1-lift)
        local visee=2.06-.94*transition+.45*mix
        local yaw=2.17-.12*av-1.77*doux((t-I+.18)/(B-I+.18))-.28*mix
        local angleCam=.32*impulsion(d,.12)+.44*impulsion(r,.14)-.12*impulsion(t-L,.08)
        local angleVue=cine.Camera.Fov-(grand and 2 or .7)*doux((t-blancA+.15)/.15)*(1-doux(r/.20))
        local fovFort=flash(t,couleur)
        local tan=math.tan(math.rad(angleVue)*.5)
        local centreVue=base.Position+Vector3.new(0,visee,-1.46*(1-transition))
        local cameraCF=CFrame.lookAt(centreVue+Vector3.new(math.sin(yaw),.34+.32*mix,-math.cos(yaw))*distance,centreVue)
        -- Travelling à l’échelle réelle. La caméra suit la courbe de fond,
        -- sans annuler les rebonds ni déplacer le centre au changement de forme.
        local progres=sat((t-H)/(compteur-H))
        local profondeur=if kg>W.Min then math.log(masse/ratio(W.Min))/math.log(ratio(kg)/ratio(W.Min)) else doux(progres)
        local part=.307+.118*(.33*doux(progres)+.67*profondeur)
        local passage=doux((t-blancA)/(grand and N.Overexpose or .22))
        local objetY=centreNoir+(sujet-centreNoir)*passage
        local tailleCadree=if rang==1 then .548 else .492
        local occupe=part+(tailleCadree-part)*passage
        local dist=coteActuel*(1/(2*tan*occupe)+.21)
        local pointVue=base.Position+Vector3.yAxis*objetY
        local cadrage=CFrame.lookAt(pointVue+Vector3.new(0,.14,-1)*dist,pointVue)
            *CFrame.Angles(math.atan(2*tan*(.078*passage+.037*(1-passage))),0,0)
        cameraCF=cameraCF:Lerp(cadrage,recul)*CFrame.Angles(math.rad(angleCam),0,0)
        cam.CFrame=cameraCF
        cam.FieldOfView=math.deg(2*math.atan(math.tan(math.rad(angleVue+fovFort)*.5)*cam.ViewportSize.Y/vue.Y))
        support.Position=base:PointToObjectSpace(cameraCF:PointToWorldSpace(Vector3.new(0,0,-1.5)))
        local decorK=1+(dist/6.7-1)*recul
        if math.abs(decor:GetScale()-decorK)>.0001 then decor:ScaleTo(decorK) end
        murFond.Color=hex("496380"):Lerp(noir and hex("75BBD0") or hex("413562"),recul)
        sol.Color=hex("A56D53"):Lerp(hex("7C4A41"),recul)

        foyer.Position=bas:PointToWorldSpace(Vector3.new(0,y0*sy*.49,0))-base.Position
        reflet.Range=y0*sy*1.5
        -- Lumière intérieure : elle monte avec le tremblement (0,10 → 1), teinte vers la couleur de rareté.
        local charge=if t<F then .10*tier/nbLuck else .10+.90*u^1.15
        local clair=if t<B then charge else math.max(.85,mix)
        local chaud=hex("FFAF48")
        for i,b in rayonsCoffre do
            local j=i-2
            b.Enabled=t>B and ouverture>.22 and poof<1
            if b.Enabled then
                local cf=base:ToObjectSpace(bas)
                b.Attachment0.Position=cf:PointToWorldSpace(Vector3.new(j*x0*sx*.116,y0*sy*.36,0))
                b.Attachment1.Position=cf:PointToWorldSpace(Vector3.new(j*x0*sx*.215,y0*sy*(1.5+.4*clair+.31*math.sin(4*i)),-.12*z0*sx))
                b.Width0=x0*sx*.034*(.5+.5*clair)
                b.Width1=x0*sx*(i%2==0 and .16 or .095)*(.45+.55*clair)
                b.Color=ColorSequence.new(chaud:Lerp(couleur,.45*clair),hex("FFF8C2"))
                b.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.82-.16*clair),NumberSequenceKeypoint.new(.38,1-.5*clair),NumberSequenceKeypoint.new(1,1)})
            end
        end
        reflet.Color=chaud:Lerp(couleur,.5*clair)
        reflet.Brightness=(1-poof)*(.62*fuite+(t<B and .64 or 1.65)*clair)
        centre.Position=Vector3.new(0,if r>=0 then math.max(.6,sujet*.72) else hautCorps,-taille.Z*facteur*.21*(1-mix))
        lumiere.Color=if t<T then hex("FFF0BE") else couleur:Lerp(ambre,.29)
        lumiere.Range=if d<0 then largeur*.46 else largeur*.96
        lumiere.Brightness=if r>=0 then .20+pic*.64+.14*seul elseif d>=0 then .85*(1-mix)
            else fuite*.16
        local function passe(v) return precedent<v and t>=v end
        if passe(P) and t<H then
            assert(angle>=100 and t>B,"Rupture anticipée")
            banc:SetAttribute("Ruptures",(banc:GetAttribute("Ruptures") or 0)+1)
            for i,g in gerbes do
                local poussiere=g.fumee
                poussiere.Parent.Position=Vector3.new(i*largeur*(i<0 and .48 or .54),largeur*(i<0 and .15 or .08),largeur*.22)
                poussiere.Color=ColorSequence.new(hex("CFB799"),hex("F0D8B5"))
                poussiere:Emit(1)
            end
        end
        if passe(H) then
            for _,g in gerbes do
                g.fumee:Clear()
                g.fumee.TimeScale=0
            end
        end
        cinema(t)
        mixer(t)
        afficherCote(t)
        presenter(t,multiplicateur,delta,tier)
        if passe(H) or passe(blancA) or passe(T) or passe(L) then
            local visibles=0
            for _,ensemble in {boites,debris} do
                for _,obj in ensemble:GetDescendants() do
                    if obj:IsA("BasePart") and obj.Transparency<1 then visibles+=1 end
                end
            end
            for _,g in gerbes do assert(not g.fumee.Enabled and g.fumee.TimeScale==0,"Fumée persistante") end
            assert(visibles==0,"Résidu sous le gain")
            banc:SetAttribute(if passe(H) then "VisiblesIndex" elseif passe(blancA) then "VisiblesBlanc" elseif passe(T) then "VisiblesCouleur" else "VisiblesPose",visibles)
        end
        if t>=blancA then assert(poof==1 and vol==1,"Retour du coffre") end
        images+=1
        precedent=t
        return cameraCF
    end
    local limite=ARRET and arrets[ARRET] or fin
    local cf=pose(0)
    -- Le temps de préparation ne débite jamais la scène. Un retard de rendu
    -- ne doit pas consommer la pause suivante. Un seul dt, aucune vitesse globale.
    local horloge=0
    if ARRET and limite>.55 then
        horloge=limite-.55
        cf=pose(horloge)
        for _,e in pre do if e:IsA("ParticleEmitter") then e:Clear() end end
    end
    local dernier=os.clock()
    repeat
        if not BALAYAGE or images%10==0 then task.wait() end
        local maintenant=os.clock()
        local dt=if BALAYAGE then 1/60 else math.min(1/24,maintenant-dernier)
        dernier=maintenant
        horloge=math.min(horloge+dt,limite)
        cf=pose(horloge)
    until horloge>=limite
    sons:SetAttribute("PicRMS",picSon)
    sons:SetAttribute("Lances",lances)
    if not ARRET then
        assert(retraitBarre==0 and not voile.Visible and not nuitScene.Visible and not fondu.Visible,"Habillage persistant")
        assert(banc:GetAttribute("Ruptures")==1,"Une seule rupture attendue")
        if not BALAYAGE then assert(lances==#repere,"Repère audio manquant") end
    end
    banc:SetAttribute("Cadre",tostring(vue))
    banc:SetAttribute("Images",images)
    banc:SetAttribute("MargePx",marge)
    assert(marge>0,"Texte hors champ")
    banc:SetAttribute("EcartAxe",ecart)
    banc:SetAttribute("AngleCapot",angleFinal)
    if ARRET then
        for _,e in pre do if e:IsA("ParticleEmitter") then e.TimeScale=0 end end
        local fovPhoto=cam.FieldOfView
        task.delay(.25,function()
            if actif and banc.Parent then
                cam.CameraType=Enum.CameraType.Scriptable
                cam.CFrame,cam.FieldOfView=cf,fovPhoto
            end
        end)
        -- Délai technique de prise de vue, indépendant de la séquence de jeu.
        task.delay(25,function() if ecran and ecran.Parent then restaurer() end end)
    else
        -- Fin de film. Les clones restent dans le banc, le plateau ne montre que le gain.
        piste:Stop(0)
        lumiere.Brightness=0
        for _,e in pre do if e:IsA("ParticleEmitter") then e:Clear() end end
        restaurer()
    end
end
local ok,err=xpcall(jouer,debug.traceback)
if not ok then restaurer() error(err) end
return statut.." • "..(ARRET or "terminé").." • "..#banc:GetDescendants().." descendants"
