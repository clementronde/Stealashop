# Objets v5.2 (chef 3D, 02/12) : publie au nom du groupe RoundStone Studio (207192094), par l'API Open Cloud (Assets) :
#   - chaque modèle préparé StealAShop-Art/Items/V5_Meshy_Lots/<Zone>/ITM_<ItemId>.glb (type Model : maillage meshy-t2
#     à la taille de règle L-591, pivot en bas, texture n1 embarquée) ;
#   - ses 3 cartes du « mélange » <Zone>/cartes/v52_<ItemId>_color|metallic|roughness.png (type Decal).
# Chaque ID est noté dans V5_Meshy_Lots/ids_objets_v52.csv. Même façon de faire que publier_armes_x3.ps1 : la clé API
# (Assets API, lecture + écriture) est demandée au lancement, sans s'afficher ni s'enregistrer nulle part.
#
#   Essai sur un seul fichier :   pwsh -File tools\clement\publier_objets_v52.ps1 -Limite 1
#   Zones 1 et 2 (par défaut) :   pwsh -File tools\clement\publier_objets_v52.ps1
#   D'autres zones :              pwsh -File tools\clement\publier_objets_v52.ps1 -Zones Z3,Z4
#
# Rejouable : un fichier déjà publié (ID dans le CSV) est sauté ; une opération restée en attente est seulement relue,
# jamais renvoyée (pas de doublon). Un asset publié est permanent : seul le Creator Dashboard peut l'archiver.
# À la fin, le script écrit V5_Meshy_Lots/assembler_objets_v52.luau : à lancer en Edit dans Studio (DEV), il charge
# les assets publiés et range les modèles ITM_<ItemId> dans Workspace/_INBOX_CLEMENT/ITM_v52.
param(
    [string[]]$Zones = @("Z1", "Z2"),
    [string]$Racine = "C:\Users\Charment\Documents\StealAShop-Art\Items\V5_Meshy_Lots",
    [string]$GroupId = "207192094",
    [int]$Limite = 0
)

$Csv = Join-Path $Racine "ids_objets_v52.csv"
$fichiers = @()
$manque = @()
foreach ($z in $Zones) {
    $dz = Join-Path $Racine $z
    foreach ($g in (Get-ChildItem $dz -Filter "ITM_*.glb" -ErrorAction SilentlyContinue | Sort-Object Name)) {
        $id = $g.BaseName.Substring(4)
        # Cartes d'origine : l'argent gris (cartes « ag ») a été refusé par Clément le 02/12 au soir.
        $cartes = "color", "metallic", "roughness" | ForEach-Object { Join-Path $dz "cartes\v52_${id}_$_.png" }
        $absentes = @($cartes | Where-Object { -not (Test-Path $_) })
        if ($absentes.Count -gt 0) { $manque += $id; continue }
        $fichiers += [pscustomobject]@{ Type = "Model"; Nom = $g.BaseName; Fichier = $g.FullName; Mime = "model/gltf-binary"; Cartes = @($cartes | ForEach-Object { [IO.Path]::GetFileNameWithoutExtension($_) }) }
        foreach ($c in $cartes) {
            $fichiers += [pscustomobject]@{ Type = "Decal"; Nom = [IO.Path]::GetFileNameWithoutExtension($c); Fichier = $c; Mime = "image/png" }
        }
    }
}
if ($manque.Count -gt 0) { Write-Host "Sautés (cartes absentes) : $($manque -join ', ')" -ForegroundColor Yellow }
if ($fichiers.Count -eq 0) { Write-Host "Aucun objet trouvé pour $($Zones -join ', ') dans $Racine" -ForegroundColor Red; exit 1 }

$etat = @{}
if (Test-Path $Csv) { Import-Csv $Csv | ForEach-Object { $etat[$_.Nom] = $_ } }
$reste = @($fichiers | Where-Object { -not ($etat[$_.Nom] -and $etat[$_.Nom].AssetId) })
$nObj = @($fichiers | Where-Object { $_.Type -eq "Model" }).Count
Write-Host "$nObj objets ($($Zones -join ', ')), $($fichiers.Count) fichiers, $($reste.Count) à publier ou à relire."

function Ecrire-Assemblage {
    $tailles = @{}
    Import-Csv (Join-Path $Racine "..\V5_Meshy_Essai\tailles_v52_regle.csv") | ForEach-Object { $tailles[$_.ItemId] = $_.Propose_studs }
    $lignes = @()
    foreach ($m in ($fichiers | Where-Object { $_.Type -eq "Model" })) {
        $id = $m.Nom.Substring(4)
        $ids = @(@($m.Nom) + $m.Cartes) | ForEach-Object { if ($etat[$_]) { $etat[$_].AssetId } else { "" } }
        if (@($ids | Where-Object { -not $_ }).Count -gt 0) { continue }
        $lignes += "`t{ id = `"$id`", model = $($ids[0]), color = $($ids[1]), metal = $($ids[2]), rough = $($ids[3]), taille = $($tailles[$id]) },"
    }
    $luau = @'
-- Objets v5.2 (chef 3D, 02/12), écrit par tools/clement/publier_objets_v52.ps1 : à lancer en Edit dans Studio (barre de
-- commande ou MCP), SANS Play. Charge les assets publiés au nom du groupe et range un modèle ITM_<ItemId> par objet dans
-- Workspace/_INBOX_CLEMENT/ITM_v52 : Root invisible (PrimaryPart, pivot en bas au centre), maillage « Body » à la taille de
-- règle L-591 (plus grande dimension), SurfaceAppearance du mélange (couleur n1, métal, rugosité ; pas de normales),
-- attribut ItemId. Aucun script. Refait le dossier à chaque lancement. Ensuite : contrôle de la face avant (comparer au
-- banc du LAB, Workspace/_PROTO_OBJETS_V5) ; FLIP = 180 si les objets regardent à l'envers après l'import glTF.
local FLIP = 0
local OBJ = {
__LIGNES__
}
local IS = game:GetService("InsertService")
local function image(decalId: number): string?
	local ok, m = pcall(function() return IS:LoadAsset(decalId) end)
	if not ok then return nil end
	local d = m:FindFirstChildWhichIsA("Decal", true)
	local t = d and d.Texture
	m:Destroy()
	return t
end
local inbox = workspace:FindFirstChild("_INBOX_CLEMENT") or Instance.new("Folder")
inbox.Name = "_INBOX_CLEMENT"
inbox.Parent = workspace
local old = inbox:FindFirstChild("ITM_v52")
if old then old:Destroy() end
local F = Instance.new("Folder")
F.Name = "ITM_v52"
local out = {}
for i, o in OBJ do
	local ok, src = pcall(function() return IS:LoadAsset(o.model) end)
	local mp = ok and src:FindFirstChildWhichIsA("MeshPart", true)
	if not mp then
		table.insert(out, o.id .. " : modèle " .. o.model .. " introuvable")
		continue
	end
	mp = mp:Clone()
	src:Destroy()
	for _, c in mp:GetChildren() do c:Destroy() end
	mp.Name, mp.Anchored, mp.CanCollide, mp.CanTouch, mp.CanQuery = "Body", true, false, false, false
	mp.CollisionFidelity = Enum.CollisionFidelity.Box
	mp.TextureID = ""
	local sa = Instance.new("SurfaceAppearance")
	for _, spec in { { "ColorMap", o.color }, { "MetalnessMap", o.metal }, { "RoughnessMap", o.rough } } do
		local t = image(spec[2])
		if t then (sa :: any)[spec[1]] = t else table.insert(out, o.id .. " : image " .. spec[2] .. " introuvable") end
	end
	sa.Parent = mp
	local M = Instance.new("Model")
	M.Name = "ITM_" .. o.id
	mp.CFrame = mp.CFrame.Rotation * CFrame.Angles(0, math.rad(FLIP), 0)
	mp.Parent = M
	local _, e = M:GetBoundingBox()
	mp.Size *= o.taille / math.max(e.X, e.Y, e.Z)
	local cf, e2 = M:GetBoundingBox()
	local base = Vector3.new((i - 1) * 6, 0, 0)
	mp.CFrame = (mp.CFrame - cf.Position) + base + Vector3.new(0, e2.Y / 2, 0)
	local root = Instance.new("Part")
	root.Name, root.Size, root.Transparency = "Root", Vector3.new(1, 0.2, 1), 1
	root.Anchored, root.CanCollide, root.CanTouch, root.CanQuery = true, false, false, false
	root.CFrame = CFrame.new(base + Vector3.new(0, 0.1, 0))
	root.Parent = M
	M.PrimaryPart = root
	M:SetAttribute("ItemId", o.id)
	M.Parent = F
	local _, e3 = M:GetBoundingBox()
	table.insert(out, ("%s : %.1f × %.1f × %.1f"):format(M.Name, e3.X, e3.Y, e3.Z))
end
F.Parent = inbox
return table.concat(out, "\n")
'@
    $luau = $luau.Replace("__LIGNES__", ($lignes -join "`n"))
    $sortie = Join-Path $Racine "assembler_objets_v52.luau"
    [IO.File]::WriteAllText($sortie, $luau, [Text.UTF8Encoding]::new($false))
    Write-Host "$($lignes.Count) objets complets dans $sortie (à lancer en Edit dans Studio)." -ForegroundColor Green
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
