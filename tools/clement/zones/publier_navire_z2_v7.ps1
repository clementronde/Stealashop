# MAP-033 (12/12) : COPIE de publier_navire_z2.ps1 pour le galion court de 288 (v7_court300, 31 maillages, nouveaux IDs). Meme methode (Open Cloud, groupe 207192094, cle demandee au lancement).
# Racine par defaut = portage_v6\v7_court300 ; l'assembleur ecrit pose les navires au pivot actuel du DEV (x 430, z +-118,6) : changer ORIGINE et AXE_RUE (x) dans assembler_navire_z2.luau si la zone 2 a deja ete translatee.
# Zone 2 pirate, portage v6 phase 1 puis 1b (map, 07/12) : publie au nom du groupe RoundStone Studio (207192094), par l'API Open Cloud
# (Assets), les maillages du galion (un GLB par couleur, type Model, géométrie seule : ni matériau ni texture) rangés dans
# StealAShop-Art\References\Map\Zones\Zone2_pirate\portage_v6\glb\ENV_Z2_Navire_<Partie>.glb (liste : pieces_navire_z2.csv).
# PHASE 1b : la salle du magasin est creusée dans la coque, 1 pièce change (CoqueInterieur) ; pieces_navire_z2.csv liste maintenant
# 32 pièces : 31 déjà publiées à la phase 1 (leur ID est dans ids_navire_z2.csv, elles ne sont PAS renvoyées) et ENV_Z2_Navire_CoqueInterieur_V2
# (nouveau nom, donc sans ID : seule à publier). Les 4 pièces Salle* de la phase 1 sont retirées de la liste : l'assembleur ne les pose plus
# (leurs lignes restent dans ids_navire_z2.csv, sans effet). La liste de la phase 1 est gardée dans pieces_navire_z2_phase1.csv.
# Chaque ID est noté dans portage_v6\ids_navire_z2.csv. Même façon de faire que publier_objets_v52.ps1 : la clé API
# (Assets API, lecture + écriture) est demandée au lancement, sans s'afficher ni s'enregistrer nulle part.
#
#   Voir ce qui serait envoyé, sans clé :  pwsh -File tools\clement\zones\publier_navire_z2.ps1 -VerifierSeulement
#   Essai sur un seul fichier :           pwsh -File tools\clement\zones\publier_navire_z2.ps1 -Limite 1
#   Tout publier :                        pwsh -File tools\clement\zones\publier_navire_z2.ps1
#
# Rejouable : une pièce déjà publiée (ID dans le CSV) est sautée ; une opération restée en attente est seulement relue, jamais
# renvoyée (pas de doublon). Un asset publié est permanent : seul le Creator Dashboard peut l'archiver.
# À la fin, quand TOUTES les pièces ont un ID, le script écrit portage_v6\assembler_navire_z2.luau : à lancer en Edit dans le DEV, il
# charge les assets publiés et range Workspace/_INBOX_CLEMENT/ENV_Z2_Navire_Maillages (deux navires : rouge et bleu marine), chaque
# ancienne pièce étant remplacée par sa _V2 (une pièce _V2 ne reste jamais à côté de son ancienne). S'il manque un ID (par exemple avec
# -VerifierSeulement avant la publication), l'assembleur n'est PAS réécrit : celui de la phase 1 reste en place (copie : assembler_navire_z2_phase1.luau).
# Ensuite : lancer tools\clement\zones\zone2_navire_salle.luau (la salle en Parts et les murs de collision, dans chacun des deux navires).
param(
    [string]$Racine = "C:\Users\Charment\Documents\StealAShop-Art\References\Map\Zones\Zone2_pirate\portage_v6\v7_court300",
    [string]$GroupId = "207192094",
    [int]$Limite = 0,
    [switch]$VerifierSeulement
)

$Csv = Join-Path $Racine "ids_navire_z2.csv"
$Liste = Join-Path $Racine "pieces_navire_z2.csv"
if (-not (Test-Path $Liste)) { Write-Host "Liste absente : $Liste" -ForegroundColor Red; exit 1 }
$pieces = @(Import-Csv $Liste -Delimiter ";" -Encoding utf8)
$fichiers = @()
$manque = @()
foreach ($p in $pieces) {
    $f = Join-Path $Racine ("glb\" + $p.Fichier)
    if (-not (Test-Path $f)) { $manque += $p.Fichier; continue }
    $fichiers += [pscustomobject]@{ Type = "Model"; Nom = $p.Nom; Fichier = $f; Mime = "model/gltf-binary" }
}
if ($manque.Count -gt 0) { Write-Host "GLB absents : $($manque -join ', ')" -ForegroundColor Red; exit 1 }
if ($fichiers.Count -eq 0) { Write-Host "Aucune pièce dans $Liste" -ForegroundColor Red; exit 1 }

# une pièce _V2 ne doit jamais rester dans la liste à côté de son ancienne version
$noms = @($pieces | ForEach-Object { $_.Nom })
$doubles = @($noms | Where-Object { $_ -like "*_V2" } | Where-Object { $noms -contains ($_ -replace "_V2$", "") })
if ($doubles.Count -gt 0) { Write-Host "Une pièce _V2 est listée avec son ancienne version : $($doubles -join ', ')" -ForegroundColor Red; exit 1 }

$etat = @{}
if (Test-Path $Csv) { Import-Csv $Csv | ForEach-Object { $etat[$_.Nom] = $_ } }
$reste = @($fichiers | Where-Object { -not ($etat[$_.Nom] -and $etat[$_.Nom].AssetId) })
$ko = [math]::Round((($fichiers | ForEach-Object { (Get-Item $_.Fichier).Length } | Measure-Object -Sum).Sum) / 1KB)
$nV2 = @($fichiers | Where-Object { $_.Nom -like "*_V2" }).Count
$retirees = @($etat.Keys | Where-Object { $noms -notcontains $_ } | Sort-Object)
Write-Host "$($fichiers.Count) maillages ($ko Ko) dont $nV2 en _V2, $($reste.Count) à publier ou à relire ($($fichiers.Count - $reste.Count) déjà publiés : jamais renvoyés). Groupe $GroupId."
if ($retirees.Count -gt 0) { Write-Host "Retirés de la liste (non assemblés, non renvoyés) : $($retirees -join ', ')" -ForegroundColor DarkGray }

function Ecrire-Assemblage {
    $lignes = @()
    $sansId = 0
    foreach ($p in $pieces) {
        if (-not ($etat[$p.Nom] -and $etat[$p.Nom].AssetId)) { $sansId++; continue }
        $cast = if ($p.CastShadow -eq "true") { "true" } else { "false" }
        $lignes += "`t{ n = `"$($p.Nom)`", id = $($etat[$p.Nom].AssetId), c = Vector3.new($($p.Centre_X), $($p.Centre_Y), $($p.Centre_Z)), s = Vector3.new($($p.Taille_X), $($p.Taille_Y), $($p.Taille_Z)), c1 = `"$($p.Couleur_navire1)`", c2 = `"$($p.Couleur_navire2)`", role = `"$($p.Role)`", ombre = $cast, tri = $($p.Triangles) },"
    }
    if ($sansId -gt 0) {
        Write-Host "$sansId pièce(s) sans ID : l'assembleur n'est PAS réécrit (celui de la phase 1 reste en place). Publie d'abord ($sansId à envoyer)." -ForegroundColor Yellow
        return
    }
    $luau = @'
-- Zone 2 pirate, portage v6 phase 1b (map, 07/12), écrit par tools/clement/zones/publier_navire_z2.ps1 : à lancer en Edit dans le
-- DEV (barre de commande ou MCP), SANS Play. Charge les maillages publiés au nom du groupe et range
-- Workspace/_INBOX_CLEMENT/ENV_Z2_Navire_Maillages avec deux sous-modèles : Navire1 (rouge, Captain's Loot) et Navire2 (le même,
-- tourné de 180° autour de l'axe de la rue, bleu marine, Davy's Locker).
-- Repère : origine de chaque GLB = centre de la vitre ; position Roblox attendue = (-x, z, y) Blender (constaté sur l'ancre, armes x3).
-- Le script MESURE ce que l'importeur a fait (taille et position de la 1re pièce lue) et s'y adapte : échelle (si la taille lue n'est pas
-- celle du fichier, la pièce est remise à la taille attendue) et retournement de 180° ; il l'écrit dans son compte rendu.
-- Aucun script, aucun Highlight, aucun tag. Refait le modèle à chaque lancement. Ne touche ni aux 4 dossiers d'Ironix ni à la vraie map.
-- COULEURS (maillage -> couleur navire 1 -> couleur navire 2) : attributs ColorNavire1 / ColorNavire2 de chaque pièce, et le tableau
-- complet dans l'attribut TableCouleurs du modèle. Les pièces à couleur « bleu » ou « rouge » changent ; l'or terne #C39443 ne change pas.
-- COLLISIONS : CanCollide coupé partout, CollisionFidelity Box. Une coque en Box remplirait toute la salle : la vraie collision (flanc,
-- murs, plancher de la salle) est en Parts, dans le dossier Salle_Z2 posé par tools/clement/zones/zone2_navire_salle.luau (à lancer APRES ce script :
-- celui-ci refait tout le modèle et efface Salle_Z2).
-- PHASE 1b : la liste ci-dessous porte la coque creusée (ENV_Z2_Navire_CoqueInterieur_V2, salle de 112,5 x 157,5 x 50,4) à la place de l'ancienne
-- pièce CoqueInterieur, et plus aucune pièce Salle* (la salle est en Parts).
local ORIGINE = Vector3.new(430, 18, 118.6)   -- centre de la vitre du navire 1 : rue en (2825, 0, 0), zone 2 de x 2640 a 3010, mer du navire 1 vers +Z (phase 2a, 07/12 ; avant : 7000, hors gabarit)
local AXE_RUE = Vector3.new(430, 0, 0)         -- le navire 2 est le navire 1 tourne de 180° autour de la verticale de ce point
local PIECES = {
__LIGNES__
}
local IS = game:GetService("InsertService")
local inbox = workspace:FindFirstChild("_INBOX_CLEMENT") or Instance.new("Folder")
inbox.Name = "_INBOX_CLEMENT"
inbox.Parent = workspace
local old = inbox:FindFirstChild("ENV_Z2_Navire_Maillages")
if old then old:Destroy() end

local out = {}
local function note(s) table.insert(out, s) end

-- 1) chargement des maillages
local loaded = {}
for _, p in PIECES do
	local ok, src = pcall(function() return IS:LoadAsset(p.id) end)
	local mp = ok and src:FindFirstChildWhichIsA("MeshPart", true)
	if not mp then
		note(p.n .. " : asset " .. p.id .. " introuvable (" .. tostring(src) .. ")")
		continue
	end
	local n = 0
	for _, d in src:GetDescendants() do if d:IsA("MeshPart") then n += 1 end end
	if n ~= 1 then note(p.n .. " : " .. n .. " MeshPart dans le modèle chargé (1 attendu)") end
	loaded[p.n] = { part = mp:Clone(), src = src, def = p }
	src:Destroy()
end

-- 2) ce que fait l'importeur : échelle k (taille lue / taille du fichier) et retournement (position lue contre position attendue)
local ks, votesId, votesFlip = {}, 0, 0
for _, L in loaded do
	local p, mp = L.def, L.part
	local k = (mp.Size.X + mp.Size.Y + mp.Size.Z) / (p.s.X + p.s.Y + p.s.Z)
	table.insert(ks, k)
	if p.c.Magnitude * k > 8 then
		local dId = (mp.Position - p.c * k).Magnitude
		local dFlip = (mp.Position - Vector3.new(-p.c.X, p.c.Y, -p.c.Z) * k).Magnitude
		if dId < 1 + 0.01 * p.c.Magnitude and dId <= dFlip then votesId += 1
		elseif dFlip < 1 + 0.01 * p.c.Magnitude then votesFlip += 1 end
	end
end
table.sort(ks)
local K = ks[math.ceil(#ks / 2)] or 1
local FLIP = votesFlip > votesId
note(("importeur : échelle lue x%.4f (médiane sur %d pièces), positions conformes au repère attendu : %d, retournées de 180° : %d%s"):format(
	K, #ks, votesId, votesFlip, (votesId + votesFlip == 0) and " (position non lisible : repère attendu supposé, À CONTRÔLER à l'oeil)" or ""))

-- 3) assemblage
local root = Instance.new("Model")
root.Name = "ENV_Z2_Navire_Maillages"
local navs = {}
for i = 1, 2 do
	local m = Instance.new("Model")
	m.Name = "Navire" .. i
	m.Parent = root
	navs[i] = m
end
local ROT2 = CFrame.new(AXE_RUE) * CFrame.Angles(0, math.pi, 0) * CFrame.new(-AXE_RUE)
local table_couleurs = { "maillage ; navire 1 ; navire 2" }
local tris, nbp, mism = 0, 0, 0
local order = {}
for _, p in PIECES do table.insert(order, p) end
table.sort(order, function(a, b) return a.n < b.n end)
for _, p in order do
	local L = loaded[p.n]
	if not L then continue end
	table.insert(table_couleurs, ("%s ; %s ; %s"):format(p.n, p.c1, p.c2))
	for i = 1, 2 do
		local mp = L.part:Clone()
		local tol = 0.05 * p.s.Magnitude + 0.1
		if (mp.Size - p.s).Magnitude > tol then       -- l'importeur a changé l'échelle : on remet la taille du fichier
			if (mp.Size - p.s * K).Magnitude > tol and i == 1 then
				mism += 1
				note(p.n .. " : taille lue " .. tostring(mp.Size) .. " au lieu de " .. tostring(p.s * K))
			end
			mp.Size = p.s
		end
		local cf = CFrame.new(ORIGINE + p.c)
		if FLIP then cf = cf * CFrame.Angles(0, math.pi, 0) end
		if i == 2 then cf = ROT2 * cf end
		for _, c in mp:GetChildren() do c:Destroy() end
		mp.Name = p.n
		mp.CFrame = cf
		mp.Anchored = true
		mp.CanCollide = false
		mp.CanTouch = false
		mp.CollisionFidelity = Enum.CollisionFidelity.Box
		mp.CastShadow = p.ombre
		mp.TextureID = ""
		mp.Color = Color3.fromHex(i == 1 and p.c1 or p.c2)
		mp.Material = p.n:find("Lumiere$") and Enum.Material.Neon or Enum.Material.Plastic
		mp:SetAttribute("ColorNavire1", p.c1)
		mp:SetAttribute("ColorNavire2", p.c2)
		mp:SetAttribute("Role", p.role)
		mp:SetAttribute("Triangles", p.tri)
		mp.Parent = navs[i]
		if i == 1 then tris += p.tri; nbp += 1 end
	end
end
navs[1].WorldPivot = CFrame.new(ORIGINE)
navs[2].WorldPivot = ROT2 * CFrame.new(ORIGINE)
root:SetAttribute("TableCouleurs", table.concat(table_couleurs, "\n"))
root:SetAttribute("Origine", "centre de la vitre du navire 1 = pivot de Navire1 ; Navire2 = Navire1 tourné de 180° autour de l'axe de la rue")
root.Parent = inbox
for _, L in loaded do L.part:Destroy() end
note(("%d maillages par navire, %d triangles par navire, %d pièces au total (2 navires), tailles hors tolérance : %d"):format(nbp, tris, nbp * 2, mism))
local nv2 = 0
for _, p in PIECES do if p.n:find("_V2$") then nv2 += 1 end end
note(("pièces _V2 posées : %d (la coque creusée) ; Salle* absentes : %s"):format(nv2, tostring(navs[1]:FindFirstChild("ENV_Z2_Navire_SalleBois") == nil)))
note("collision : aucune sur les maillages ; la salle et les murs invisibles viennent de zone2_navire_salle.luau (à lancer maintenant) ; pilote de 370 dans le DEV : phase 2")
return table.concat(out, "\n")
'@
    $luau = $luau.Replace("__LIGNES__", ($lignes -join "`n"))
    $sortie = Join-Path $Racine "assembler_navire_z2.luau"
    [IO.File]::WriteAllText($sortie, $luau, [Text.UTF8Encoding]::new($false))
    $msg = "$($lignes.Count) pièces avec un ID dans $sortie (à lancer en Edit dans le DEV)."
    if ($sansId -gt 0) { $msg += " $sansId pièces sans ID : relance la publication d'abord." }
    Write-Host $msg -ForegroundColor Green
}

if ($VerifierSeulement) {
    Write-Host "Vérification seule : rien n'est envoyé, aucune clé demandée." -ForegroundColor Cyan
    foreach ($f in $reste) { Write-Host ("  à envoyer : {0}  ({1} Ko)" -f $f.Nom, [math]::Round((Get-Item $f.Fichier).Length / 1KB)) }
    Ecrire-Assemblage
    exit 0
}
if ($reste.Count -eq 0) { Write-Host "Tout est déjà publié. IDs dans $Csv" -ForegroundColor Green; Ecrire-Assemblage; exit 0 }

$secure = Read-Host "Clé API Open Cloud du groupe (Assets API : lecture + écriture)" -AsSecureString
$cle = [System.Net.NetworkCredential]::new("", $secure).Password
if ([string]::IsNullOrWhiteSpace($cle)) { Write-Host "Pas de clé, rien n'est envoyé." -ForegroundColor Red; exit 1 }

$client = [System.Net.Http.HttpClient]::new()
$client.DefaultRequestHeaders.Add("x-api-key", $cle)

function Lire-Operation([string]$opId) {
    for ($i = 0; $i -lt 60; $i++) {
        Start-Sleep -Seconds 3
        $rep = $client.GetAsync("https://apis.roblox.com/assets/v1/operations/$opId").Result
        $txt = $rep.Content.ReadAsStringAsync().Result
        if (-not $rep.IsSuccessStatusCode) { Write-Host "  lecture $opId : $($rep.StatusCode) $txt" -ForegroundColor Yellow; continue }
        $r = $txt | ConvertFrom-Json
        if ($r.done) {
            $mod = $r.response.moderationResult.moderationState
            if ($mod) { Write-Host "  modération : $mod" }
            return $r.response.assetId
        }
    }
    return $null
}

function Noter($f, [string]$assetId, [string]$opId) {
    $etat[$f.Nom] = [pscustomobject]@{ Type = $f.Type; Nom = $f.Nom; Fichier = (Split-Path $f.Fichier -Leaf); AssetId = $assetId; Operation = $opId }
    $etat.Values | Sort-Object Type, Nom | Export-Csv $Csv -NoTypeInformation -Encoding utf8
}

$envoyes = 0
foreach ($f in $reste) {
    if ($Limite -gt 0 -and $envoyes -ge $Limite) { break }
    $ligne = $etat[$f.Nom]
    if ($ligne -and $ligne.Operation) {
        $assetId = Lire-Operation $ligne.Operation
        if ($assetId) { Noter $f $assetId $ligne.Operation; Write-Host "OK $($f.Nom) -> $assetId" -ForegroundColor Green }
        else { Write-Host "toujours en attente : $($f.Nom) ($($ligne.Operation)), relance le script plus tard" -ForegroundColor Yellow }
        continue
    }
    $requete = @{
        assetType = $f.Type
        displayName = $f.Nom
        description = "Steal a Shop"
        creationContext = @{ creator = @{ groupId = $GroupId } }
    } | ConvertTo-Json -Depth 5 -Compress
    $form = [System.Net.Http.MultipartFormDataContent]::new()
    $form.Add([System.Net.Http.StringContent]::new($requete), "request")
    $contenu = [System.Net.Http.ByteArrayContent]::new([System.IO.File]::ReadAllBytes($f.Fichier))
    $contenu.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::new($f.Mime)
    $form.Add($contenu, "fileContent", (Split-Path $f.Fichier -Leaf))
    $rep = $client.PostAsync("https://apis.roblox.com/assets/v1/assets", $form).Result
    $txt = $rep.Content.ReadAsStringAsync().Result
    $envoyes++
    if (-not $rep.IsSuccessStatusCode) {
        Write-Host "ERREUR $($f.Nom) : $([int]$rep.StatusCode) $txt" -ForegroundColor Red
        Write-Host "Arrêt : rien d'autre n'est envoyé. Le CSV garde ce qui est déjà publié." -ForegroundColor Red
        break
    }
    $opId = (($txt | ConvertFrom-Json).path -split '/')[-1]
    Noter $f "" $opId
    $assetId = Lire-Operation $opId
    if ($assetId) { Noter $f $assetId $opId; Write-Host "OK $($f.Type) $($f.Nom) -> $assetId" -ForegroundColor Green }
    else { Write-Host "en attente : $($f.Nom) ($opId), relance la même commande plus tard (rien ne sera renvoyé)" -ForegroundColor Yellow }
}
$client.Dispose()
$cle = $null
Write-Host "IDs notés dans $Csv"
Ecrire-Assemblage
