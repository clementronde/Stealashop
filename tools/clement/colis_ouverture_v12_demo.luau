-- VFX-011 · Astra · Banc d'ouverture muet, sur clones, uniquement en Edit.
-- Coller le fichier entier dans execute_luau (datamodel_type = "Edit").
-- Vérifier le retour à blanc, puis passer DRY_RUN à false et choisir RARETE.
-- Recrée uniquement notre dossier Workspace/_PROTO_VFX011_ASTRA (signature vérifiée).
-- V6 · Durées additives, coffre blanc, lecture à vitesse réelle. Trèfle unique de Cloverfall, silhouettes 3D de la zone, cote LAB, fragments avant le blanc.
-- ARRET = nil joue le film entier. Photos possibles avec "charge", "contact", "montee", "bump",
-- "pause", "saut", "feinte" (Mythic/Secret), "ouverture", "rebond", "ouvert",
-- "noir1", "noir2", "appat" ou "palier" (dès Rare), "gagnant", "blanc", "reveal", "fragments", "rotation" ou "prix" (objet seul).
-- "kg99", "kg999" si le poids les atteint et "classe" pour le Secret colossal.
-- En photo le cadrage temporaire se libère seul. Relancer après sa libération.
-- Ni écriture dans les sources, ni tirage économique, ni lecture de son.
local DRY_RUN = true
local RARETE = "Mythic" -- Common, Uncommon, Rare, Epic, Legendary, Mythic, Secret
local ARRET = nil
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
local act, roll = N.OpenSequence.Action, N.ItemRoll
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
local info=raretes.ById[RARETE]
local rang=info.Order
local kg = W.Tiers[ex[2]].Min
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
local haut=A.Boxes["BOX_"..RARETE]:GetExtentsSize().Y
local cote=math.max(dim.X,dim.Y,dim.Z)*W.ScaleAt(kg)
local brut,tiny=plan.crateTarget(cote,haut)
-- Proposition de montage pour Cantin. Les réglages de jeu restent ceux du DEV.
local fenetre=plan.crateWindow(kg,cote,haut,RARETE)
local intensite=sat((fenetre-K.Min)/(K.Max-K.Min))
local cible=if tiny then brut else math.min(K.MaxScale,1+(brut-1)*.68+(K.MaxScale-1)*.32*intensite)
local function centieme(x) return math.round(x*100)/100 end
local intro=N.Intro
local I=intro+K.ItemGrow
local petit=tiny or rang==1
local fort=rang>=raretes.ById.Mythic.Order and not tiny
local pal=V.Milestones[fort and 2 or 1]
-- Six contributions normales, regroupées par le plan. Aucun tirage de gain.
local baseLuck=rayon.LuckTable[1].Luck
local hits=plan.hitsDraw(function() return 1 end)
local seuils={}
for j=1,N.CounterSteps.Min-1 do
    seuils[j]=plan.hitsFinal(baseLuck,hits,plan.hitsUpTo(#hits,j,N.CounterSteps.Min))
end
local paliers=plan.counterStops(baseLuck,plan.hitsFinal(baseLuck,hits),seuils)
-- Une impulsion, un point fixe, puis une nouvelle poussée. Plus de division
-- de la fenêtre par le nombre de paliers ni de raccourci en cas de gros gain.
local tranche=centieme(if tiny then .39 else .43+.37*intensite)
local debutChance=I+N.LuckPop.Time
local coups,depart,pauses={I},{debutChance},{}
for j=1,#paliers do
    local ecart=tranche+(j-2)*.04
    coups[j+1]=coups[j]+ecart
    if j>1 then
        pauses[j-1]=centieme(ecart*N.CounterSteps.Hold)
        depart[j]=coups[j]+pauses[j-1]
    end
end
pauses[#paliers]=centieme(K.PlainHold+intensite*.14)
local function saut(j)
    return math.min(j==1 and .15 or pauses[j-1]-.02,.13+.025*(j-1))
end
local function compteur(t)
    for j,ciblePalier in paliers do
        if t<coups[j+1] then
            local q=sat((t-depart[j])/(coups[j+1]-depart[j]))
            local v=plan.counterStepped(q*(1-N.CounterSteps.Hold),paliers[j-1] or baseLuck,{ciblePalier})
            return v,j-1,q
        end
    end
    return paliers[#paliers],#paliers,1
end
local F=coups[#coups]+pauses[#paliers]
local B=F+(fort and roll.FeintPause or 0)
-- Les morceaux dégagent le cadre avant le premier candidat.
local levee=B+N.LuckPop.Time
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
local catalogue={}
local cibleCote=assert(odds.OneIn(ex[1],nil))
for _,it in items.List do
    if it.Zone==zone and not it.Exclusive and not it.TutorialOnly and not it.OutOfDraw
        and (zones[zone][it.Rarity] or 0)>0 and raretes.ById[it.Rarity].Order<=rang then
        local v=odds.OneIn(it.Id,nil)
        if v and v<cibleCote then
            table.insert(catalogue,{id=it.Id,ordre=raretes.ById[it.Rarity].Order,cote=v,rang=it.Rank})
        end
    end
end
table.sort(catalogue,function(a,b)
    if a.ordre~=b.ordre then return a.ordre<b.ordre end
    if a.cote~=b.cote then return a.cote<b.cote end
    return a.rang<b.rang
end)
local choix={}
for _,v in catalogue do
    if #choix==0 or v.cote>choix[#choix].cote then table.insert(choix,v) end
end
-- Petits extraits de l'index. Une seule forme noire à la fois, sans déplacement.
local nb=math.min(tiny and 2 or ({3,4,4,5,6,6,6})[rang],#choix+1)
local serie={}
for j=1,nb-1 do
    local ix=1+math.floor((#choix-1)*(j-1)/math.max(1,nb-2)+.5)
    serie[j]={id=choix[ix].id,valeur=choix[ix].cote}
end
serie[nb]={id=ex[1],valeur=cibleCote}
local nbAppats=math.min(({0,0,1,1,2,2,2})[rang],math.floor((nb-1)/2))
local seuilsCote={}
for _,m in V.Milestones do
    if cibleCote>=m.At then table.insert(seuilsCote,m) end
end
local arretsCote={}
for j=1,nbAppats do
    local ix=nb-1-2*(nbAppats-j)
    local etape=serie[ix]
    local m=seuilsCote[j-(nbAppats-#seuilsCote)]
    etape.appat=true
    etape.palier=m
    etape.blocage=if m then m.Hold else K.PlainHold+(j-1)*.08
    -- 99 et 999 sont des valeurs transitoires du compteur, jamais des chances
    -- attribuées à un autre objet. La valeur de fin reste celle du vrai gain.
    if m then etape.valeur=m.At-1 end
    table.insert(arretsCote,etape)
end
-- Sur le Secret, laisser la cote repartir entre les blocages à 99 et 999.
for j=2,nb-1 do
    local v=serie[j]
    if v.valeur<=serie[j-1].valeur then
        local cible=serie[j+1].valeur
        v.valeur=math.floor(math.sqrt(serie[j-1].valeur*cible))
    end
end
-- Le budget des formes s'ajoute à celui des faux arrêts, jamais l'inverse.
local instant=H
local journal={}
for j,v in serie do
    local apres=j>1 and serie[j-1].appat
    local duree=if j==nb then roll.Land+(petit and 0 or .09)
        elseif v.appat then roll.Slow.MinInterval
        elseif apres then .18 else .16+.03*(j-1)
    v.debut=instant
    v.tenue=instant+duree*(v.appat and 1 or .62)
    instant+=duree+(v.blocage or 0)
    v.fin=instant
    journal[j]=string.format("%.4f %s → %d%s",v.debut,v.id,v.valeur,
        v.appat and string.format(" (%.4f + %.3f)",v.tenue,v.blocage) or "")
end
local function compteurCote(t)
    local j=1
    for k,v in serie do if t>=v.debut then j=k end end
    local v=serie[j]
    local de=if j==1 then v.valeur else serie[j-1].valeur
    local q=sat((t-v.debut)/(v.tenue-v.debut))
    local valeur=if q>=1 then v.valeur else math.floor(de+(v.valeur-de)*q)
    return j,valeur
end
local blancA=instant
local T=blancA+N.Overexpose
local D=T+(petit and K.ItemGrow or N.React.Before)
local tour=centieme(.60+.20*intensite)
local L=D+tour
-- Deux compteurs indépendants. Les blocages ne modifient ni la cote ni le poids.
local ItemWeight=require(S.ItemWeight)
local classe=ItemWeight.SizeClassFor(kg)
local avecClasse=kg>=W.ColossalFrom and classe~=nil
local debutPile=T+roll.JoltTime
local phasesKg={}
local prochain=debutPile
local depuis=V.StartWeight
local function phaseKg(cibleKg,duree,m)
    local but=prochain+duree
    local reprise=but+(m and m.Hold or 0)
    table.insert(phasesKg,{debut=prochain,avant=depuis,cible=cibleKg,but=but,reprise=reprise,m=m})
    depuis=m and m.At or cibleKg
    prochain=reprise+(m and m.Show or 0)
end
for _,m in V.Milestones do
    if kg>=m.At then phaseKg(m.At-1,roll.Land,m) end
end
if depuis<kg then phaseKg(kg,K.ItemGrow,nil) end
local debutClasse=math.max(prochain,debutPile+V.WeightSpring[#V.WeightSpring][1])
local fin=math.max(L,prochain,avecClasse and debutClasse+roll.Land or 0)
    +K.TopHold+(rang>=raretes.ById.Legendary.Order and K.PlainHold or 0)
local function poidsA(t)
    for _,v in phasesKg do
        if t<v.but then
            local q=(1-math.cos(math.pi*sat((t-v.debut)/(v.but-v.debut))))*.5
            return math.min(v.cible-1,math.round(math.exp(math.log(v.avant)+(math.log(v.cible)-math.log(v.avant))*q)))
        elseif t<v.reprise then return v.cible end
    end
    return kg
end
local arrets={contact=I+saut(1)*.43,montee=debutChance+(coups[2]-debutChance)*.42,
    bump=coups[2]+saut(2)*.43,pause=coups[2]+pauses[1]*.94,
    saut=coups[#coups]+saut(#coups)*.43,
    feinte=fort and F+roll.FeintPause*.5 or nil,ouverture=levee+course*.41,
    rebond=levee+course*.72,ouvert=levee+course,blanc=T-N.Overexpose*.5,
    reveal=T+.11,fragments=P+N.React.Time*.49,
    rotation=D+tour*.49,prix=fin-K.TopHold*.60,charge=B-.055}
for _,v in phasesKg do
    if v.m then arrets["kg"..v.cible]=(v.but+v.reprise)*.5 end
end
if avecClasse then arrets.classe=debutClasse+.245 end
for j,v in serie do
    arrets["noir"..j]=v.debut+(v.fin-v.debut)*.60
end
arrets.gagnant=serie[nb].tenue+(blancA-serie[nb].tenue)*.55
for j,v in arretsCote do
    local milieu=v.tenue+v.blocage*.50
    if j==1 then arrets.appat=milieu end
    arrets.palier=milieu
end
assert(not ARRET or arrets[ARRET],"Arrêt indisponible")
local statut=string.format("V6 %s · %s · %g kg · %s · impact %.3f · dernier coup %.3f · index %.3f · couleur %.3f · tour %.3f · pose %.3f · fin %.3f s",
    RARETE,fiche.DisplayName,kg,revenu,I,B,H,T,D,L,fin)..string.format(" · Z%d · %d silhouettes · %d appâts",zone,nb,nbAppats)
local ancien=workspace:FindFirstChild(NOM)
assert(not ancien or (ancien:IsA("Folder") and ancien:GetAttribute("VFX011")=="Astra"),"Dossier non reconnu, conservé")
if DRY_RUN then return "Simulation sans écriture • créer ou remplacer Workspace/"..NOM.." et jouer en muet • "..statut end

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
local function restaurer()
    if ecran then ecran:Destroy() ecran=nil end
    if not actif then return end
    actif=false
    starter.ShowDevelopmentGui=affichage
    cam.CFrame,cam.FieldOfView,cam.CameraType=avant,fov,mode
    task.delay(1,function()
        if workspace.CurrentCamera==cam and not core:FindFirstChild(UI) then
            cam.CameraType=Enum.CameraType.Fixed
        end
    end)
end
local function jouer()
    local decor=nouveau("Folder","Decor",banc)
    local interieur=workspace.Map.Zone_1.STORE_Z1_Superette.Interior
    local function fond(obj,taille,pos,teinte)
        local m=copie(obj,decor)
        m.Size,m.CFrame,m.Color=taille,base*pos,Color3.fromHex(teinte)
        return m
    end
    local sol=fond(interieur.FloorShop,Vector3.new(230,.2,140),CFrame.new(0,-.1,4),"705044")
    sol.Material=Enum.Material.WoodPlanks
    local murFond=fond(interieur.InnerWall_B,Vector3.new(520,105,.2),CFrame.new(0,52.5,14),"293259")
    -- Le centre du fond reste libre, même avec la focale serrée.
    for _,j in {-1,1} do
        fond(interieur.FridgeShelf_1,Vector3.new(235,.34,.3),CFrame.new(j*135,5.3,13.8),"DA902C")
        fond(interieur.FridgeShelf_1,Vector3.new(235,.10,.3),CFrame.new(j*135,4.87,13.8),"FFDA93")
        local mur=copie(interieur.RayonsMuraux.RayonMural_1,decor)
        for _,part in mur:GetDescendants() do
            if part:IsA("BasePart") then
                if part:IsA("UnionOperation") then part.UsePartColor=true end
                part.Color=part.Color:Lerp(Color3.fromRGB(25,27,51),.83)
            end
        end
        local cf,sz=mur:GetBoundingBox()
        mur:PivotTo(base*CFrame.new(j*25,sz.Y/2,12.5)*CFrame.Angles(0,math.pi/2,0)*cf:ToObjectSpace(mur:GetPivot()))
    end
    local boites=nouveau("Folder","Colis",banc)
    local objets=nouveau("Folder","Objets",banc)
    local fx=nouveau("Folder","Effets",banc)
    local sons=nouveau("Folder","SonsMuets",banc)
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
    local anim=copie(A.Animations.Player[act.Anim],rig)
    local ancre=copie(interieur.FridgeShelf_1,fx)
    ancre.Name="Origine"
    ancre.Transparency=1
    ancre.Size=Vector3.one*.1
    ancre.CFrame=base
    -- FX_Clover_Single, Decal 127876663591185. La texture vient du DEV.
    local unique=A.FX.FX_Event_Cloverfall.RainCell.Clover_Main.Texture
    local trefle=nouveau("ImageLabel","TrefleUnique",nil)
    trefle.Image=unique
    trefle.BackgroundTransparency=1
    trefle.Size=UDim2.fromOffset(70,70)
    trefle.ScaleType=Enum.ScaleType.Fit
    trefle.AnchorPoint=Vector2.new(.5,.5)
    local pre={anim,trefle}
    for _,nom in {"Unbox_BoxSlide","Unbox_Kick","UI_Click_Tick","Unbox_CrowbarCreak","Unbox_Smoke","Unbox_Suspense","Unbox_OddsTick","Reveal_LandColossal","Cash_Collect"} do
        local modeleSon=assert(A.Sounds:FindFirstChild(nom,true))
        local son=modeleSon:Clone()
        son.Volume=0
        son.PlayOnRemove=false
        son:Stop()
        son.Parent=sons
        table.insert(pre,son)
    end
    local function point(n,x,y,z)
        local at=nouveau("Attachment",n,ancre)
        at.Position=Vector3.new(x,y,z)
        return at
    end
    local centre=point("Coeur",0,1,0)
    local lumiere=nouveau("PointLight","Reflet",centre)
    lumiere.Brightness=0
    local colonne=A.FX.FX_Unbox_RevealColumn
    local function trait(n,texture)
        local b=nouveau("Beam",n,fx)
        if texture then b.Texture=colonne:FindFirstChild("Envelope",true).Texture end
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
    local faisceaux={}
    for i=1,4 do faisceaux[i]=trait("Contrejour",true) end
    local traits={}
    local budget=({0,0,3,5,8,14,18})[rang]
    for i=1,budget do traits[i]=trait("Eclat",false) end
    local function em(n,at)
        local e=colonne:FindFirstChild(n,true):Clone()
        e.Enabled=false
        e.Rate=0
        e.Parent=at
        table.insert(pre,e)
        return e
    end
    local grains=em("Glitter",centre)
    grains.Lifetime=NumberRange.new(.11,.21)
    local zigzag={{.21,.04},{.41,.21},{.38,.13},{.63,.32},{.58,.22},{.87,.44},{.63,.09},{.78,.13}}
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
        local at=point("Couronne",i,2,0)
        local e=sourceFx(A.FX.FX_Unbox_Ambient:FindFirstChild("Sparkles4",true),at)
        local conf=sourceFx(A.FX.FX_ShelfReveal:FindFirstChild("Confetti",true),at)
        local arc={}
        if rang>=3 then
            for j=1,7 do arc[j]=trait("Branche",false) end
        end
        local fumee=sourceFx(A.FX.FX_Unbox_Chips:FindFirstChild("ChipDust",true),point("Poussiere",i,1,0))
        local lueur=em("Stars",point("Flanc",i,2,0))
        gerbes[i]={at=at,etoiles=e,conf=conf,arc=arc,fumee=fumee,lueur=lueur}
    end
    -- Axe X commun sur l'arête arrière haute du corps. Le plan de collage
    -- des deux maillages ne sert jamais de charnière.
    local repos=box:GetPivot()
    local taille=box:GetExtentsSize()
    local corps=box.Body
    local corpsSize=corps.Size
    local bord=repos:PointToObjectSpace(corps.Position)+Vector3.new(0,corpsSize.Y/2,corpsSize.Z/2)
    local largeur=taille.X*cible
    local function doublure(x,y,z,dx,dz,teinte)
        local m=copie(interieur.FridgeShelf_1,box)
        m.Name="Doublure"
        m.Size=Vector3.new(dx,.035,dz)
        m.CFrame=repos*CFrame.new(x,y,z)
        m.Color=Color3.fromHex(teinte)
        m.Material=Enum.Material.SmoothPlastic
    end
    doublure(0,bord.Y+.012,0,corpsSize.X*.94,corpsSize.Z*.92,"281B36")
    for _,i in {-1,1} do doublure(i*corpsSize.X*.475,bord.Y+.018,0,.065,corpsSize.Z*.94,"F2B761") end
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
        g.at.Orientation=Vector3.new(0,0,-i*90)
        for _,e in {g.etoiles,g.conf,g.lueur} do
            e.EmissionDirection=Enum.NormalId.Top
            e.Speed=NumberRange.new(largeur*1.1,largeur*3.1)
            e.SpreadAngle=Vector2.new(78,78)
            e.Drag=3
            e.Lifetime=NumberRange.new(.19,.32)
            e.LightEmission=.85
            e.LightInfluence=0
            e.Transparency=NumberSequence.new(.01,.65)
        end
        g.etoiles.Size=decroit(largeur*.055,largeur*.14)
        g.conf.Size=decroit(largeur*.019,largeur*.038)
        g.conf.RotSpeed=NumberRange.new(-240,240)
        g.conf.Rotation=NumberRange.new(0,90)
        g.conf.LightEmission=.32
        g.lueur.Size=decroit(largeur*.043,largeur*.094)
        g.lueur.Lifetime=NumberRange.new(.26,K.TopHold)
        g.lueur.Speed=NumberRange.new(largeur*.87,largeur*1.55)
        g.fumee.Texture="rbxasset://textures/particles/smoke_main.dds"
        g.fumee.Size=decroit(largeur*.13,largeur*.32)
        g.fumee.Speed=NumberRange.new(largeur*.4,largeur*1.15)
        g.fumee.SpreadAngle=Vector2.new(75,75)
        g.fumee.Lifetime=NumberRange.new(.17,N.React.Time)
        g.fumee.Transparency=NumberSequence.new(.26,1)
        g.fumee.LightEmission=.10
        g.fumee.LightInfluence=.24
        g.fumee.Acceleration=Vector3.new(0,largeur*1.4,0)
    end
    -- Le bois et les ferrures se détachent du corps après la sortie du gain.
    -- Aucun morceau ne part du capot. Trajectoires reproductibles en Edit.
    local debris=nouveau("Folder","Fragments",banc)
    local blocs={}
    local hasard=Random.new(1103)
    local function alea(a,b) return hasard:NextNumber(a,b) end
    for j=1,10+3*rang do
        local m=copie(interieur.FridgeShelf_1,debris)
        local coteBloc=largeur*alea(.023,.055)
        m.Name="Morceau"
        m.Size=Vector3.new(coteBloc*alea(1.1,2.4),coteBloc,coteBloc*alea(.35,.8))
        m.Material=corps.Material
        m.Transparency=1
        m.Color=if j%10==0 then Color3.fromHex("FFECC7") elseif j%4==0 then Color3.fromHex("F8A934") else corps.Color
        local x=alea(-.47,.47)
        table.insert(blocs,{m=m,p=Vector3.new(x,alea(.08,.38),alea(-.31,.27)),
            v=Vector3.new(math.sign(x)*alea(.14,.66),alea(.12,.66),alea(-.46,.35)),
            spin=Vector3.new(alea(-7,7),alea(-6,6),alea(-8,8)),retard=alea(0,.14)})
    end
    local longueur=math.max(dim.X,dim.Y,dim.Z)
    local presentation=largeur*(1.12+.18*sat(1-2*dim.X/longueur))
    local fondGain=math.max(.08*largeur,dim.Z*presentation/longueur*.54)
    local rayonX=math.max(.90*dim.X*presentation/longueur,.75*dim.Y*presentation/longueur,largeur)
    local rayonY=math.max(.65*dim.Y*presentation/longueur,largeur*.68)
    local ombres={}
    local function prepare(id,noir)
        local m=copie(modele(id),objets)
        local d=m:GetExtentsSize()
        m:ScaleTo(m:GetScale()*presentation/math.max(d.X,d.Y,d.Z))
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
        return {m=m,l=liste,k=m:GetScale(),h=size.Y,centre=pivot:PointToObjectSpace(cf.Position)}
    end
    for _,v in serie do
        local o=prepare(v.id,true)
        o.m.Name="Silhouette_"..v.id
        table.insert(ombres,o)
    end
    local gain=prepare(ex[1],false)
    local joueurX=taille.X/2+N.StandFaceGap
    local function poserRig(x)
        rig:PivotTo(base*CFrame.new(x,hum.HipHeight+rig.HumanoidRootPart.Size.Y/2,0)*CFrame.Angles(0,math.pi/2,0))
    end
    poserRig(joueurX)
    box:PivotTo(base)
    if ancien then ancien:Destroy() end
    banc.Parent=workspace
    -- En Edit, une texture secondaire en attente ne doit jamais bloquer le pilote.
    local cp=game:GetService("ContentProvider")
    local essentiels=sons:GetChildren()
    table.insert(essentiels,anim)
    table.insert(essentiels,unique)
    local pret=false
    task.spawn(function()
        cp:PreloadAsync(essentiels)
        pret=true
        cp:PreloadAsync(pre)
    end)
    local attente=os.clock()
    while not pret and os.clock()-attente<6 do task.wait() end
    assert(banc.Parent==workspace,"Lecture remplacée")
    -- 14/12 (Chef de projet) : en Edit, la texture du trèfle peut rester en Loading ou Failure (lot n° 10) ; on filme quand
    -- même et on le signale, au lieu de tout arrêter.
    if cp:GetAssetFetchStatus(unique)~=Enum.AssetFetchStatus.Success then
        warn("Texture du trèfle pas encore chargée ("..tostring(cp:GetAssetFetchStatus(unique))..") : lecture continuée")
    end
    for _,p in rig:GetDescendants() do
        if p:IsA("BasePart") then p.CanCollide=false end
    end
    for _,o in sons:GetChildren() do
        assert(o.IsLoaded and o.TimeLength>0,o.Name.." non chargé")
    end
    -- Feuille de conduite muette sur les clones. Chaque nouveau geste coupe le précédent.
    local repere={}
    local function son(t,nom,volume,duree)
        table.insert(repere,{at=t,id=nom,v=volume,duree=duree})
    end
    son(0,"Unbox_BoxSlide",.22,intro)
    local appuis={.30,.36,.43,.50}
    for j,t in coups do
        son(t,"Unbox_Kick",appuis[j] or .50,math.min(saut(j),j==1 and .08 or N.LuckPop.Time))
        if rang>1 then son(t+saut(j),"UI_Click_Tick",.18,sons.UI_Click_Tick.TimeLength) end
    end
    for j=1,#paliers do
        local debut=math.max(depart[j],coups[j]+saut(j)+sons.UI_Click_Tick.TimeLength+.025)
        local duree=coups[j+1]-debut
        local nombre=if petit then 0 else math.clamp(math.floor(duree/N.OddsTick),1,2)
        for i=0,nombre-1 do
            local q=i/nombre
            local at=debut+duree*(1.34*q-.34*q*q)
            if coups[j+1]-at>=.06 and compteur(at+.02)>compteur(at) then
                son(at,"Unbox_OddsTick",.10+.02*j,.035)
            end
        end
    end
    son(B,"Unbox_Kick",.62,N.LuckPop.Time)
    son(levee,"Unbox_CrowbarCreak",.38,if rang<3 then .18 elseif rang<5 then .23 else .28)
    for _,v in serie do
        son(v.debut,"Unbox_OddsTick",.145,.055)
        if v.appat then son(v.tenue,"Unbox_Suspense",.22,math.min(v.blocage,.18)) end
    end
    -- Première fenêtre disponible après le début des fragments. Le noir final
    -- laisse la place au silence avant que la couleur ne déclenche la récompense.
    table.sort(repere,function(a,b) return a.at<b.at end)
    local air=P
    for _,cue in repere do
        if cue.at<=air+.018 and cue.at+math.min(.018,cue.duree)>air then air=cue.at+.018 end
    end
    if air<blancA-.10 then son(air,"Unbox_Smoke",.20,math.min(.20,blancA-.08-air)) end
    son(T,"Reveal_LandColossal",.64+.025*(rang-1),roll.Land)
    if fort then son(F,"Unbox_Suspense",.22,N.React.Time) end
    if rang>2 then son(D,"Unbox_BoxSlide",.13,.20) end
    for _,v in phasesKg do
        if v.m then son(v.reprise,"UI_Click_Tick",.18,sons.UI_Click_Tick.TimeLength) end
    end
    if avecClasse then son(debutClasse,"Unbox_Kick",.32,N.LuckPop.Time) end
    son(L,"Cash_Collect",.29,rang<5 and .20 or .33)
    table.sort(repere,function(a,b) return a.at<b.at end)
    local dernierSon=0
    for i,cue in repere do
        local suivant=repere[i+1]
        local coupe=if suivant then suivant.at else fin
        local sample=sons[cue.id]
        cue.duree=math.min(cue.duree,coupe-cue.at,sample.TimeLength/sample.PlaybackSpeed)
        assert(cue.duree>0 and cue.at>=dernierSon-1e-6,"Conflit de sons "..cue.id)
        dernierSon=cue.at+cue.duree
        sons:SetAttribute(string.format("Geste%02d",i),string.format("%.4f %s %.4f s vol %.3f",cue.at,cue.id,cue.duree,cue.v))
    end
    banc:SetAttribute("V6Fins",string.format("%.3f / %.3f / %.3f / %.3f / %.3f",B,H,T,L,fin))
    banc:SetAttribute("IndexNoir",table.concat(journal," | "))
    banc:SetAttribute("Zone",zone)
    banc:SetAttribute("Appats",nbAppats)
    banc:SetAttribute("Silhouettes",nb)
    banc:SetAttribute("Paliers",table.concat(paliers," / "))
    banc:SetAttribute("Contacts",table.concat(coups," / "))
    banc:SetAttribute("Pauses",table.concat(pauses," / "))
    banc:SetAttribute("DebutBlanc",blancA)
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
    -- 14/12 (Chef de projet) : même règle qu'au préchargement : un trèfle pas encore chargé n'arrête pas la lecture.
    if game:GetService("ContentProvider"):GetAssetFetchStatus(unique)~=Enum.AssetFetchStatus.Success then
        warn("Trèfle unique pas encore chargé : lecture continuée")
    end
    banc:SetAttribute("TrefleUnique",trefle.Image)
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
        marge=math.min(marge,x-demiL,vue.X-x-demiL,y-demiH,vue.Y-y-demiH)
    end
    local function coteLab(ui)
        -- cote fixe en bas (ScreenGui en jeu) : « 1 IN » blanc + le nombre, plaque floue derrière
        local coteBloc = frame(ui, "Cote", 14, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.761), Size = UDim2.fromOffset(10, 10) })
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
        local facteurVue=math.min(vue.Y/960,vue.X/990)
        return function(t)
            coteBloc.Visible=t>=H and t<T
            if not coteBloc.Visible then return end
            local _,val=compteurCote(t)
            local _,avantVal=compteurCote(t-1/24)
            local nombre=milliers(val)
            local wNb=0
            for ch in nombre:gmatch(".") do wNb+=chiffres[ch] end
            local esp=TAILLE_COTE*.3
            local tot=wIn+esp+wNb
            local progression=sat((t-H)/(blancA-H))
            coteEchelle.Scale=facteurVue*(.83+.29*progression)*(val~=avantVal and 1.04 or 1)
            cadre(vue.X*.5,vue.Y*.761,tot*.67*coteEchelle.Scale,TAILLE_COTE*.94*coteEchelle.Scale)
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
        local unite=math.min(vue.Y/960,vue.X/990)
        local vert=V.WeightColors[2]
        local function couleurLigne(l,p)
            l.couleurs(hex(p.Top),hex(p.Mid),hex(p.Bottom))
        end
        local revenuLab=ligne(ui,"Revenu",54,hex("140617"),.16,7)
        couleurLigne(revenuLab,vert)
        revenuLab.ecrire(revenu)
        revenuLab.holder.Position=UDim2.fromScale(.5,.91)
        local rangee=frame(ui,"Chance",7,{AnchorPoint=Vector2.new(.5,.5),
            Position=UDim2.fromScale(.5,.135),Size=UDim2.fromOffset(1,1)})
        local sautChance=nouveau("UIScale","Entree",rangee)
        local luck=ligne(rangee,"Luck",55,hex("140617"),.16,2)
        couleurLigne(luck,vert)
        local mesure=Instance.new("GetTextBoundsParams")
        mesure.Text=plan.luckText(paliers[#paliers])
        mesure.Font=FONT
        mesure.Size=luck.taille
        mesure.Width=4000
        local largeurTexte=TextService:GetTextBoundsAsync(mesure).X
        local largeurs={}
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
        local function entree(u) return 1+1.4*(1-out((u-1/24)/.2)) end
        local function sortie(l,u)
            l.alpha(sat(1-u/.2))
            local a=sat(1-(u-.04)/.13)
            l.ombre.TextTransparency=a
            l.strokes[1].Transparency=a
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
        return function(t,multiplicateur,delta,tier,haut)
            rangee.Visible=t>=intro and t<B
            if rangee.Visible then
                luck.ecrire(plan.luckText(multiplicateur))
                local bump=if tier>1 then 1+.14*(1-sat(delta/V.PulseTime))^2 else 1
                sautChance.Scale=unite*entree(t-intro)*bump
                cadre(vue.X*.5,vue.Y*.135,(largeurTexte*.5+54)*sautChance.Scale,44*sautChance.Scale)
                sortie(luck,B-t)
                trefle.ImageTransparency=sat(1-(B-t)/.2)
            end
            pile.Visible=t>=debutPile
            revenuLab.holder.Visible=t>=L
            if not pile.Visible then return end
            local u=t-debutPile
            local kilos=poidsA(t)
            local choix=1
            for i,c in V.WeightColors do if kilos>=c.From then choix=i end end
            if choix~=dernierPalier then dernierPalier,passage=choix,t end
            local c=V.WeightColors[choix]
            local pulse=c.Pulse*(1-sat((t-passage)/V.PulseTime))^2
            lPoids.ecrire(ItemWeight.Format(kilos))
            couleurLigne(lPoids,c)
            local motFinal=avecClasse and t>=debutClasse
            local ressort=if motFinal or (pulse>0 and t-passage<V.PulseOverSpring) then 1 else ressortKg(u)
            lPoids.echelle.Scale=({1,1,1,1,1.17,1.24})[choix]*(1+pulse)*ressort
            lPoids.holder.Position=UDim2.fromOffset(0,-8)
            lClasse.holder.Visible=motFinal
            local hautPile=180
            if motFinal then
                local age=t-debutClasse
                local x=sat(age/.33)-1
                local sc=1-.7*(2.70158*x^3+1.70158*x^2)
                local monte=math.max(0,sc-1)*68
                local e=1-(1-sat(age/V.SizeClass.RarityTime))^2
                lClasse.echelle.Scale=sc
                lClasse.holder.Position=UDim2.fromOffset(0,-67-math.max(0,sc-1)*32)
                lRarete.echelle.Scale=1-(1-V.SizeClass.RarityScale)*e
                lRarete.holder.Position=UDim2.fromOffset(0,-155-monte+10*e)
                lNom.holder.Position=UDim2.fromOffset(0,-227-monte+18*e)
                hautPile=264+monte-18*e
            else
                lRarete.holder.Position=UDim2.fromOffset(0,-78)
                lNom.holder.Position=UDim2.fromOffset(0,-142)
            end
            local v=cam:WorldToViewportPoint(haut)
            -- Réserver la descente du contour quand le poids rouge grossit.
            local y=v.Y-decalage.Y-(kg>=V.Milestones[2].At and 43 or 30)*unite
            local basePile=.39+.61*doux(u/(L-debutPile))
            pileEchelle.Scale=math.min(unite*basePile*entree(u),math.max(.01,(y-6)/hautPile))
            pile.Position=UDim2.fromOffset(v.X-decalage.X,y)
            revenuLab.echelle.Scale=unite*(1+.14*(1-sat((t-L)/V.PulseTime))^2)
            for _,l in {lNom,lRarete,lPoids,lClasse} do
                if l.holder.Visible then
                    verifier(l,v.X-decalage.X,y+l.holder.Position.Y.Offset*pileEchelle.Scale,pileEchelle.Scale)
                    sortie(l,fin-t)
                end
            end
            if revenuLab.holder.Visible then
                verifier(revenuLab,vue.X*.5,vue.Y*.91,1)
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
        local av=sat((t-debutChance)/(coups[#coups]-debutChance))
        local multiplicateur,acquis,prog=compteur(t)
        local tier,dernier=0,I
        for j,q in coups do if t>=q then tier,dernier=j,q end end
        local delta=t-dernier
        local force=tier/#coups
        local rel=sat(delta/saut(math.max(1,tier)))
        local bond=if tier==0 or rel>=1 or t>=B then 0 elseif rel<.43 then out(rel/.43) else 1-((rel-.43)/.57)^2
        local nouvel=if tier==0 then I else coups[tier+1] or B
        local avantCoup=sat(1-(nouvel-t)/pal.Crush)
        local ressort=tier>0 and courbe(V.Spring,delta*N.ActionSpeed)*(1-rel) or 0
        local flash=math.max(0,1-rel)
        local vibration=bond*math.sin(2*math.pi*pal.Hz*delta)*pal.Amp*(.25+force)
        local faux=fort and t>=F and t<B
        local tension=if faux and t<B-.08 then math.sin(math.pi*sat((t-F)/(B-F-.08))) else 0
        local couleur=info.Rainbow and Color3.fromHSV((.56+t*.21)%1,.76,1) or info.Color
        local palierVisuel=(acquis+(acquis<#paliers and doux(prog) or 0))/#paliers
        local facteur=1+(cible-1)*(.15*av+.85*palierVisuel)
        local chargeBlanche=math.min(1,K.White.Max*palierVisuel+K.White.Pulse*bond)
        chargeBlanche+=(1-chargeBlanche)*doux((t-coups[#coups])/pauses[#paliers])
        chargeBlanche*=1-doux((t-levee)/course)
        local squeeze=if d>=0 or (fort and t>B-.08) then 0 else avantCoup*pal.CrushY+N.React.Squash*flash*.35
        local vol=if t>=H then 1 else sat((t-P)/N.React.Time)
        local poof=if t>=P+N.React.Time*.5 then 1 else doux((vol-.08)/.42)
        local recul=doux((t-P)/N.React.Time)
        local retrait=(1-.51*recul)*(1-.24*poof)
        local sx=facteur*(1+squeeze*.55-ressort*.21)*retrait
        local sy=facteur*(1+ressort-squeeze)*retrait
        local lift=out(t/intro)
        local centreY=math.sin(math.pi*lift)*N.BoxHop*.36+bond*N.React.Jump*.16*force
        local bas=base*CFrame.new(0,centreY-largeur*.018*recul,(1-lift)*N.BoxOut+largeur*.265*recul)*CFrame.Angles(0,0,vibration+tension*pal.Amp*math.sin(t*pal.Hz*6))
        local ouverture=sat((t-levee)/course)
        local angle
        if d<0 then angle=(2+3*tier)*bond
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
        local reserve=acquis/#paliers
        local fuite=if d<0 then math.max(bond*(.2+.8*force),reserve*(faux and .89 or .57)) else math.sin(math.pi*ouverture)
        fente.Enabled=fuite>.01
        fente.Color=ColorSequence.new(blanc,couleur:Lerp(blanc,.72))
        fente.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.18,1-fuite*.69),NumberSequenceKeypoint.new(.82,1-fuite*.69),NumberSequenceKeypoint.new(1,1)})
        fente.Width0=h*(.045+.023*bond)*fuite
        fente.Width1=fente.Width0
        for i,at in {fente.Attachment0,fente.Attachment1} do
            at.Position=base:PointToObjectSpace(bas:PointToWorldSpace(Vector3.new((i-1.5)*corpsSize.X*sx*.94,
                axe.Y+bond*h*.074,-taille.Z*sx*.51)))
        end
        -- Revenir à la pose Impact à chaque contact sans déclencher de marqueur en Edit.
        local xRig=taille.X*facteur/2+N.StandFaceGap+.15-avantCoup*.22+bond*.22+N.Recoil*doux(d/N.RecoilTime)
        poserRig(xRig)
        local cle=plan.actionTime(act)*act.Impacts[1]
        local ta=cle*sat((t-intro)/(I-intro))
        if t>=B then ta=cle+d
        elseif tier>0 then
            local part=sat(delta/(nouvel-dernier))
            ta=cle+math.min(.19,(nouvel-dernier)*.45)*math.sin(2*math.pi*part)
        end
        if piste.IsPlaying then
            piste.TimePosition=math.min(ta,piste.Length-.001)
            animateur:StepAnimations(math.max(0,t-math.max(precedent,0)))
        end
        for p,alpha in alphasRig do
            p.Transparency=alpha+(1-alpha)*doux(d/N.LuckPop.Time)
        end
        local idx=compteurCote(t)
        local etape=serie[idx]
        local age=t-etape.debut
        local palier=etape.palier
        local noir=t>=H and t<blancA
        local bloque=noir and etape.appat and t>=etape.tenue
        local extrait=doux((t-P)/N.React.Time)
        local pic=if r<0 then 0 elseif r<.12 then out(r/.12) else 1-doux((r-.12)/.24)
        local arrivee=sat((t-D)/tour)
        local rotation=math.rad(360)*doux(arrivee)
        local echelle=.82*(1+.12*pic)+.18*out(arrivee)+(N.GrowBounce-1)*.36*math.sin(math.pi*arrivee)
        local altitude=(hautCorps+.59*largeur)*extrait*(1-doux(arrivee))+math.sin(math.pi*arrivee)*largeur*.18
        local function placer(o,kObjet,y,angleY)
            o.m:ScaleTo(o.k*kObjet)
            o.m:PivotTo(base*CFrame.new(0,y+o.h*kObjet*.5,-largeur*.085*(1-arrivee))
                *CFrame.Angles(0,angleY,0)*CFrame.new(-o.centre*kObjet))
        end
        local morceauxNoirs=0
        for j,o in ombres do
            local visible=t>=H and j==idx and r<0
            if visible then
                local tailleNoir=.82
                if noir then
                    local attaque=math.min(.11,(etape.fin-etape.debut)*.4)
                    tailleNoir*=1-(idx==nb and .06 or .16)*(1-out(age/attaque))
                    if bloque then
                        local temps=t-etape.tenue
                        local reculPalier=palier and palier.Freeze or 0
                        local ecrase=palier and palier.Crush or 0
                        if temps<etape.blocage-reculPalier then
                            tailleNoir*=1+.04*math.sin(math.pi*temps/etape.blocage)
                        end
                        if ecrase>0 then
                            tailleNoir*=1-palier.CrushY*doux((temps-etape.blocage+reculPalier+ecrase)/ecrase)
                        end
                    end
                end
                -- Centre commun à toutes les formes, sans glissement latéral.
                local y=hautCorps+.59*largeur+gain.h*.41-o.h*tailleNoir*.5
                placer(o,tailleNoir,y,0)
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
        if r>=0 and r<=.18 then banc:SetAttribute("PicObserve",math.max(banc:GetAttribute("PicObserve") or 0,echelle/.82)) end
        if precedent<T and t>=T or precedent<L and t>=L then
            local dims=gain.m:GetExtentsSize()
            banc:SetAttribute(t<L and "ObjetSorti" or "ObjetRevele",math.max(dims.X,dims.Y,dims.Z))
            banc:SetAttribute("HauteurObjet",dims.Y)
        end
        local mix=doux(ouverture)
        local hauteurMax=math.max(hautCorps+corpsSize.Z*facteur,hautCorps+largeur*.59+gain.h*.91)
        local reculCam=math.max(7.5,h*1.95,taille.X*facteur*1.18)
        local seul=doux(arrivee)
        local distance=reculCam+(math.max(hauteurMax*.982,largeur*1.36,6.6)-reculCam)*mix+(1-lift)*3
        distance+=(math.max(5.6,presentation*1.19,gain.h*1.32)-distance)*seul
        local visee=h*.72+(hauteurMax*.612-h*.72)*mix
        visee+=(gain.h*.59-visee)*seul+gain.h*.25*math.sin(math.pi*arrivee)
        local sweep=math.rad(cine.V2.OrbitMax)*(.28+.09*rang)
        local yaw=.18+sweep*(1-av)*.40+.25*math.sin(math.pi*ouverture)-.18*mix
        local angleCam=if tier>1 then ({0,.08,.15,.24})[tier]*impulsion(delta,.10) else 0
        angleCam+=.35*impulsion(d,.12)+(rang==7 and .60 or .45)*impulsion(r,.14)-.12*impulsion(t-L,.08)
        -- Garder le haut du modèle et la pile dans le cadre pendant le tour.
        local placeTexte=doux((t-T)/N.React.Time)
        local centreObjet=altitude+gain.h*echelle*.5
        local planFinal=math.max(distance,gain.h*echelle*1.54)
        distance+=(planFinal-distance)*placeTexte
        visee+=(centreObjet+distance*(avecClasse and .116 or .068)-visee)*placeTexte
        local regard=base.Position+Vector3.new(0,visee,0)
        local cameraCF=CFrame.lookAt(regard+Vector3.new(math.sin(yaw),.245-.12*seul,-math.cos(yaw))*distance,regard)
            *CFrame.Angles(math.rad(angleCam),0,0)
        cam.CFrame=cameraCF
        local angleVue=cine.Camera.Fov-3*doux((t-blancA+.15)/.15)*(1-doux(r/.12))
        cam.FieldOfView=math.deg(2*math.atan(math.tan(math.rad(angleVue)*.5)*cam.ViewportSize.Y/vue.Y))
        support.Position=base:PointToObjectSpace(cameraCF:PointToWorldSpace(Vector3.new(0,0,-1.5)))
        local sujet=altitude+gain.h*echelle*.5
        local contraste=doux((t-P)/N.React.Time)
        murFond.Color=hex("293259"):Lerp(noir and hex("607CB7") or hex("131B40"),contraste)
        sol.Color=hex("705044"):Lerp(hex("48343F"),contraste)
        centre.Position=Vector3.new(0,if r>=0 then math.max(.6,sujet*.72) else hautCorps,-taille.Z*facteur*.21*(1-mix))
        lumiere.Color=if t<T then hex("FFF0BE") else couleur:Lerp(ambre,.29)
        lumiere.Range=if d<0 then largeur*.46 else largeur*.96
        lumiere.Brightness=if r>=0 then .20+pic*.64+.14*seul elseif d>=0 then .85*(1-mix)
            else fuite*.16
        local intensite=if r>=0 then (.12+.19*pic)*(1-seul) elseif d>=0 then .55*math.sin(math.pi*ouverture) else 0
        for i,b in faisceaux do
            b.Enabled=intensite>.01 and (i<=2 or rang>=4)
            local signe=i%2==1 and -1 or 1
            local large=i>2
            local origine=if r>=0 then sujet else hautCorps
            b.Width0=largeur*(large and .24 or .13)
            b.Width1=b.Width0*1.35
            b.Attachment0.Position=Vector3.new(signe*largeur*.21,origine*.78,largeur*.6)
            b.Attachment1.Position=Vector3.new(signe*largeur*(large and 1.18 or .71),
                origine+largeur*(large and .58 or 1.06)+signe*largeur*.10,largeur*.68)
            b.Color=ColorSequence.new(couleur:Lerp(ambre,.25),couleur)
            b.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.24,1-intensite),NumberSequenceKeypoint.new(1,1)})
        end
        -- Rayons effilés discontinus dans le plan du gagnant. Le centre reste libre.
        local seconde=rang==7 and r>=.13
        local u=if seconde then sat((r-.13)/.18) else sat(r/N.React.Time)
        for i,b in traits do
            b.Enabled=u>0 and u<1 and (not seconde or i%3~=0)
            if b.Enabled then
                local a=(i-.22)*math.pi*2/budget+.105*math.sin(i*15)+(seconde and .26 or 0)
                local dir=Vector3.new(math.cos(a)*rayonX*1.30,math.sin(a)*rayonY*1.23,0)
                local departRayon=Vector3.new(0,sujet,fondGain)
                local tailleRayon=(1+.31*math.sin(11*i+.4))*(seconde and 1.25 or 1)*(rang==7 and 1.14 or 1)
                b.Attachment0.Position=departRayon+dir*tailleRayon*(.19+.78*doux(u))
                b.Attachment1.Position=departRayon+dir*tailleRayon*(.46+.54*out(u))
                b.Width0=largeur*(.014+.013*(i%3))*math.sin(math.pi*math.sqrt(u))
                b.Width1=.001
                b.Color=ColorSequence.new(blanc,i%3==0 and couleur or ambre)
                b.Transparency=NumberSequence.new(.01+.96*u*u,.42+.57*u*u)
            end
        end
        local function passe(v) return precedent<v and t>=v end
        local function jet(e,n,color)
            e.Color=ColorSequence.new(color,blanc)
            e:Emit(n)
        end
        if tier>0 and passe(dernier) then
            jet(grains,2+tier,ambre)
        end
        if passe(levee) then jet(grains,6+rang,ambre) end
        for i,g in gerbes do
            -- Éclairs courts et anguleux. Les branches sont entièrement contenues
            -- dans le cadre et ne traversent ni les lettres ni l'axe du gagnant.
            local chargeArc=if t<B and tier>=1 then math.max(bond*force,.66*tension) else 0
            local arcGain=if fort and r>=0 then math.max(0,1-r/.24) else 0
            for j,b in g.arc do
                b.Enabled=chargeArc>0 or arcGain>0
                if b.Enabled then
                    local function sommet(k)
                        local xy=zigzag[k]
                        local x,y=xy[1],xy[2]
                        if arcGain>0 then
                            local portee=rayonX*(rang==7 and 1.50 or 1.18)*(seconde and 1.25 or 1)
                            local vertical=(y-.09)*(i==1 and 1 or -1)+(i<0 and x*.18 or 0)
                            return Vector3.new(i*portee*x,sujet+rayonY*vertical*1.24,fondGain)
                        end
                        return Vector3.new(i*taille.X*facteur*(.39+x*.45),hautCorps+h*(y-.035),-.06*largeur)
                    end
                    b.Attachment0.Position=sommet(j==6 and 3 or j)
                    b.Attachment1.Position=sommet(j+1)
                    b.Width0=largeur*(.013*chargeArc+.034*arcGain)*(j>5 and .48 or 1)
                    b.Width1=b.Width0*((j==5 or j==7) and .02 or .88)
                    b.Color=ColorSequence.new(blanc,arcGain>0 and ambre or hex("FFB789"))
                    b.Transparency=NumberSequence.new(.1,.18)
                end
            end
            if passe(T) or (rang==7 and passe(T+.13)) then
                local n=({3,4,6,9,13,18,22})[rang]
                if seconde then
                    n=math.round(n*.65)
                    g.conf.Lifetime=NumberRange.new(.16,.18)
                    g.etoiles.Lifetime=NumberRange.new(.16,.18)
                end
                local etoiles=math.ceil(n/3)
                local decal=(i<0 and .42 or .53)*(rang==7 and 1.19 or 1)*(seconde and 1.25 or 1)
                g.at.Position=Vector3.new(i*rayonX*decal,sujet+rayonY*(i<0 and -.25 or .13),fondGain)
                jet(g.etoiles,etoiles,ambre)
                jet(g.conf,n-etoiles,couleur)
            end
            if passe(P) and t<H then
                g.fumee.Parent.Position=Vector3.new(i*largeur*(i<0 and .60 or .71),largeur*(i<0 and .15 or .08),largeur*.22)
                jet(g.fumee,(i<0 and 5 or 2)+rang,hex("CFB799"))
            end
            if passe(H) then
                g.fumee:Clear()
                g.fumee.TimeScale=0
            end
            if passe(L) then
                g.lueur.Parent.Position=Vector3.new(i*largeur*.23,gain.h*(i<0 and .24 or .56),.05*largeur)
                jet(g.lueur,1+rang,ambre)
            end
        end
        afficherCote(t)
        local haut=base:PointToWorldSpace(Vector3.new(0,altitude+gain.h*echelle,-largeur*.085*(1-arrivee)))
        presenter(t,multiplicateur,delta,tier,haut)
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
        if not BALAYAGE or images%12==0 then task.wait() end
        local maintenant=os.clock()
        local dt=if BALAYAGE then 1/60 else math.min(1/24,maintenant-dernier)
        dernier=maintenant
        horloge=math.min(horloge+dt,limite)
        cf=pose(horloge)
    until horloge>=limite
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
