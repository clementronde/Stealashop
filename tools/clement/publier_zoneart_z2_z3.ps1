# UI-012 : publie les deux images de zone de l'Index (ZoneArt_Z2.png = port pirate, ZoneArt_Z3.png = village de Noel,
# PNG 288 x 768, rapport 3:8 = celui du cadre ZoneArt de UI_Index_v3) au nom du groupe RoundStone Studio, par l'API Open
# Cloud (Assets, type Decal), note les ID dans un CSV et ecrit relever_image_zoneart.luau. Meme facon de faire que
# tools\clement\publier_icone_doorbreaker.ps1 : la cle API est demandee au lancement, sans s'afficher ni s'enregistrer
# nulle part ; rien n'est envoye sans elle. C'est Clement qui lance, au nom du groupe.
#
#   pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\publier_zoneart_z2_z3.ps1"
#
# Une seule image (la ligne de la CSV est remplacee, l'autre est gardee) :
#   pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\publier_zoneart_z2_z3.ps1" -Seulement ZoneArt_Z2
#
# Rejouable : une image dont l'ID est deja dans le CSV n'est pas renvoyee ; une operation restee en attente est
# seulement relue. A la fin, le script ecrit relever_image_zoneart.luau a cote des PNG : a lancer en Edit dans Studio (LAB,
# lecture seule), il charge chaque Decal publie et affiche l'ID de son image (rbxassetid://...). Ces deux valeurs se collent
# dans IMAGE_Z2 et IMAGE_Z3, en tete de tools\clement\assets_zoneart_z2_z3.luau (et de ui_index_zoneart_z2_z3.luau).
param(
    [string]$Dossier = "C:\Users\Charment\Documents\StealAShop-Art\Publication\2026-12-10_ZoneArt_Z2_Z3",
    [string]$Csv = "C:\Users\Charment\Documents\StealAShop-Art\Publication\2026-12-10_ZoneArt_Z2_Z3\zoneart_ids.csv",
    [string]$GroupId = "207192094",
    [string]$Seulement = ""   # "ZoneArt_Z2" ou "ZoneArt_Z3" : ne publie que celle-la (une nouvelle publication, ID remplace)
)

$images = @("ZoneArt_Z2", "ZoneArt_Z3")
foreach ($nom in $images) {
    if (-not (Test-Path (Join-Path $Dossier "$nom.png"))) { Write-Host "Image introuvable : $Dossier\$nom.png" -ForegroundColor Red; exit 1 }
}

if ($Seulement -ne "" -and ($images -notcontains $Seulement)) { Write-Host "-Seulement doit valoir ZoneArt_Z2 ou ZoneArt_Z3 (recu : $Seulement)" -ForegroundColor Red; exit 1 }
$aPublier = if ($Seulement -ne "") { @($Seulement) } else { $images }

# Etat connu : une ligne par image (ItemId, AssetId, Operation).
$etat = @{}
if (Test-Path $Csv) { Import-Csv $Csv | ForEach-Object { $etat[$_.ItemId] = $_ } }
# Avec -Seulement : l'ancien ID de cette image est oublie (la ligne est remplacee par la nouvelle publication).
if ($Seulement -ne "") { $etat.Remove($Seulement) }

function Noter-Tout {
    $lignes = foreach ($nom in $images) {
        $e = $etat[$nom]
        [pscustomobject]@{ ItemId = $nom; AssetId = $(if ($e) { $e.AssetId } else { "" }); Operation = $(if ($e) { $e.Operation } else { "" }) }
    }
    $lignes | Export-Csv $Csv -NoTypeInformation -Encoding utf8
}

$besoinCle = $false
foreach ($nom in $aPublier) { if (-not ($etat[$nom] -and $etat[$nom].AssetId)) { $besoinCle = $true } }

$client = $null
if ($besoinCle) {
    $secure = Read-Host "Cle API Open Cloud du groupe (Assets API : lecture + ecriture)" -AsSecureString
    $cle = [System.Net.NetworkCredential]::new("", $secure).Password
    if ([string]::IsNullOrWhiteSpace($cle)) { Write-Host "Pas de cle, rien n'est envoye." -ForegroundColor Red; exit 1 }
    $client = [System.Net.Http.HttpClient]::new()
    $client.DefaultRequestHeaders.Add("x-api-key", $cle)
}

function Lire-Operation([string]$opId) {
    for ($i = 0; $i -lt 30; $i++) {
        Start-Sleep -Seconds 2
        $rep = $client.GetAsync("https://apis.roblox.com/assets/v1/operations/$opId").Result
        $txt = $rep.Content.ReadAsStringAsync().Result
        if (-not $rep.IsSuccessStatusCode) { Write-Host "  lecture $opId : $($rep.StatusCode) $txt" -ForegroundColor Yellow; continue }
        $r = $txt | ConvertFrom-Json
        if ($r.done) { return $r.response.assetId }
    }
    return $null
}

$ids = @{}
# Les images non republiees gardent leur ID de la CSV.
foreach ($nom in $images) { if ($aPublier -notcontains $nom -and $etat[$nom] -and $etat[$nom].AssetId) { $ids[$nom] = $etat[$nom].AssetId } }
foreach ($nom in $aPublier) {
    $e = $etat[$nom]
    if ($e -and $e.AssetId) { $ids[$nom] = $e.AssetId; Write-Host "deja publiee : $nom -> $($e.AssetId)"; continue }
    if ($e -and $e.Operation) {
        $assetId = Lire-Operation $e.Operation
        if ($assetId) { $etat[$nom] = [pscustomobject]@{ ItemId = $nom; AssetId = $assetId; Operation = $e.Operation }; Noter-Tout; $ids[$nom] = $assetId; Write-Host "OK $nom -> $assetId" -ForegroundColor Green }
        else { Write-Host "toujours en attente ($($e.Operation)), relance plus tard" -ForegroundColor Yellow }
        continue
    }
    $fichier = Join-Path $Dossier "$nom.png"
    $requete = @{
        assetType = "Decal"
        displayName = $nom
        description = "Steal a Shop, image de zone de l'Index (UI-012)"
        creationContext = @{ creator = @{ groupId = $GroupId } }
    } | ConvertTo-Json -Depth 5 -Compress
    $form = [System.Net.Http.MultipartFormDataContent]::new()
    $form.Add([System.Net.Http.StringContent]::new($requete), "request")
    $contenu = [System.Net.Http.ByteArrayContent]::new([System.IO.File]::ReadAllBytes($fichier))
    $contenu.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::new("image/png")
    $form.Add($contenu, "fileContent", (Split-Path $fichier -Leaf))
    $rep = $client.PostAsync("https://apis.roblox.com/assets/v1/assets", $form).Result
    $txt = $rep.Content.ReadAsStringAsync().Result
    if (-not $rep.IsSuccessStatusCode) { Write-Host "ERREUR $nom : $([int]$rep.StatusCode) $txt" -ForegroundColor Red; continue }
    $opId = (($txt | ConvertFrom-Json).path -split '/')[-1]
    $etat[$nom] = [pscustomobject]@{ ItemId = $nom; AssetId = ""; Operation = $opId }
    Noter-Tout
    $assetId = Lire-Operation $opId
    if ($assetId) { $etat[$nom] = [pscustomobject]@{ ItemId = $nom; AssetId = $assetId; Operation = $opId }; Noter-Tout; $ids[$nom] = $assetId; Write-Host "OK $nom -> $assetId" -ForegroundColor Green }
    else { Write-Host "en attente ($opId), relance le script plus tard" -ForegroundColor Yellow }
}
if ($client) { $client.Dispose() }
$cle = $null

if ($ids.Count -lt $images.Count) { Write-Host "Il manque des ID : relever_image_zoneart.luau n'est pas ecrit. Relance le script." -ForegroundColor Yellow; exit 0 }

# Script de Studio (lecture seule) : charge chaque Decal publie et affiche l'ID de son image, a coller dans IMAGE_Z2 / IMAGE_Z3.
$z2 = $ids["ZoneArt_Z2"]; $z3 = $ids["ZoneArt_Z3"]
$luau = @"
--!nocheck
-- UI-012 : releve l'image des Decals ZoneArt_Z2 (Decal $z2) et ZoneArt_Z3 (Decal $z3) publies. Ecrit par
-- tools/clement/publier_zoneart_z2_z3.ps1. A lancer en Edit dans le LAB. Ne change rien dans le jeu.
local InsertService = game:GetService("InsertService")
local function image(decalId)
	local ok, modele = pcall(function() return InsertService:LoadAsset(decalId) end)
	local source = ok and modele and modele:FindFirstChildWhichIsA("Decal", true)
	if not source then error("LoadAsset a echoue pour le Decal " .. tostring(decalId)) end
	local texture = source.Texture
	modele:Destroy()
	return texture
end
local z2 = image($z2)
local z3 = image($z3)
print("IMAGE_Z2 = " .. z2)
print("IMAGE_Z3 = " .. z3)
return { Z2 = z2, Z3 = z3 }
"@
$sortie = Join-Path $Dossier "relever_image_zoneart.luau"
Set-Content -Path $sortie -Value $luau -Encoding utf8
Write-Host "Script de Studio ecrit : $sortie"
