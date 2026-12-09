# VFX-002 : publie les deux empreintes de pied du trail Empreintes (PNG 256 blancs sur fond transparent) au nom du
# groupe RoundStone Studio, par l'API Open Cloud (Assets, type Decal), note les ID dans un CSV et écrit
# poser_empreintes_trail.luau. Même façon de faire que tools\clement\publier_icone_loupe.ps1 : la clé API est
# demandée au lancement, sans s'afficher ni s'enregistrer nulle part ; rien n'est envoyé sans elle. C'est Clément qui
# lance, au nom du groupe.
#
#   pwsh -File tools\clement\publier_empreintes_trail.ps1
#
# Rejouable : un ID déjà dans le CSV n'est pas renvoyé ; une opération restée en attente est seulement relue.
# À la fin, le script écrit poser_empreintes_trail.luau à côté des PNG : à lancer en Edit dans Studio (LAB). Il donne
# l'image du pied gauche aux émetteurs Empreinte/EmpreinteOmbre de LeftFoot et celle du pied droit à ceux de RightFoot,
# dans ReplicatedStorage/Assets/FX/Trails/FX_Trail_Empreintes.
param(
    [string]$Dossier = "C:\Users\Charment\Documents\StealAShop-Art\VFX\Trails\Empreinte",
    [string]$GroupId = "207192094"
)

$images = @(
    @{ Nom = "FX_Trail_Empreinte_Gauche"; Fichier = Join-Path $Dossier "FX_Trail_Empreinte_Gauche.png" },
    @{ Nom = "FX_Trail_Empreinte_Droit"; Fichier = Join-Path $Dossier "FX_Trail_Empreinte_Droit.png" }
)
$Csv = Join-Path $Dossier "empreintes_ids.csv"
foreach ($im in $images) { if (-not (Test-Path $im.Fichier)) { Write-Host "Image introuvable : $($im.Fichier)" -ForegroundColor Red; exit 1 } }

$etat = @{}
if (Test-Path $Csv) { foreach ($l in Import-Csv $Csv) { $etat[$l.ItemId] = $l } }

$client = $null
function Ouvrir-Client {
    $secure = Read-Host "Clé API Open Cloud du groupe (Assets API : lecture + écriture)" -AsSecureString
    $cle = [System.Net.NetworkCredential]::new("", $secure).Password
    if ([string]::IsNullOrWhiteSpace($cle)) { Write-Host "Pas de clé, rien n'est envoyé." -ForegroundColor Red; exit 1 }
    $script:client = [System.Net.Http.HttpClient]::new()
    $script:client.DefaultRequestHeaders.Add("x-api-key", $cle)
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

function Noter {
    $etat.Values | Select-Object ItemId, AssetId, Operation | Export-Csv $Csv -NoTypeInformation -Encoding utf8
}

foreach ($im in $images) {
    $nom = $im.Nom
    $e = $etat[$nom]
    if ($e -and $e.AssetId) { Write-Host "déjà publiée : $nom -> $($e.AssetId)"; continue }
    if (-not $client) { Ouvrir-Client }
    if ($e -and $e.Operation) {
        $id = Lire-Operation $e.Operation
        if ($id) { $e.AssetId = $id; Noter; Write-Host "OK $nom -> $id" -ForegroundColor Green }
        else { Write-Host "toujours en attente ($($e.Operation)), relance plus tard" -ForegroundColor Yellow }
        continue
    }
    $requete = @{
        assetType = "Decal"
        displayName = $nom
        description = "Steal a Shop, empreinte de pied du trail Empreintes (VFX-002)"
        creationContext = @{ creator = @{ groupId = $GroupId } }
    } | ConvertTo-Json -Depth 5 -Compress
    $form = [System.Net.Http.MultipartFormDataContent]::new()
    $form.Add([System.Net.Http.StringContent]::new($requete), "request")
    $contenu = [System.Net.Http.ByteArrayContent]::new([System.IO.File]::ReadAllBytes($im.Fichier))
    $contenu.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::new("image/png")
    $form.Add($contenu, "fileContent", (Split-Path $im.Fichier -Leaf))
    $rep = $client.PostAsync("https://apis.roblox.com/assets/v1/assets", $form).Result
    $txt = $rep.Content.ReadAsStringAsync().Result
    if (-not $rep.IsSuccessStatusCode) { Write-Host "ERREUR $nom : $([int]$rep.StatusCode) $txt" -ForegroundColor Red; continue }
    $opId = (($txt | ConvertFrom-Json).path -split '/')[-1]
    $e = [pscustomobject]@{ ItemId = $nom; AssetId = ""; Operation = $opId }
    $etat[$nom] = $e
    Noter
    $id = Lire-Operation $opId
    if ($id) { $e.AssetId = $id; Noter; Write-Host "OK $nom -> $id" -ForegroundColor Green }
    else { Write-Host "en attente ($opId), relance le script plus tard" -ForegroundColor Yellow }
}
if ($client) { $client.Dispose() }

$g = $etat["FX_Trail_Empreinte_Gauche"]; $d = $etat["FX_Trail_Empreinte_Droit"]
if (-not ($g -and $g.AssetId -and $d -and $d.AssetId)) { Write-Host "Il manque un ID : poser_empreintes_trail.luau n'est pas écrit." -ForegroundColor Yellow; exit 0 }

$luau = @"
--!nocheck
-- VFX-002 : donne les images d'empreinte (Decals publiés au nom du groupe) aux émetteurs du trail Empreintes.
-- Écrit par tools/clement/publier_empreintes_trail.ps1. À lancer en Edit dans le LAB. Ne crée aucun script.
local IDS = { LeftFoot = $($g.AssetId), RightFoot = $($d.AssetId) }
if game.PlaceId ~= 97573431489081 then error("refus : ce n'est pas le LAB") end
local InsertService = game:GetService("InsertService")
local modele = game:GetService("ReplicatedStorage").Assets.FX.Trails:FindFirstChild("FX_Trail_Empreintes")
if not modele then error("FX_Trail_Empreintes introuvable") end
local n = 0
for pied, id in IDS do
	local ok, m = pcall(function() return InsertService:LoadAsset(id) end)
	local decal = ok and m and m:FindFirstChildWhichIsA("Decal", true)
	if not decal then error("LoadAsset a échoué pour " .. id) end
	for _, e in modele[pied]:GetDescendants() do
		if e:IsA("ParticleEmitter") and (e.Name == "Empreinte" or e.Name == "EmpreinteOmbre") then
			e.Texture = decal.Texture
			e.Squash = NumberSequence.new(0)
			n += 1
		end
	end
	m:Destroy()
end
print("Empreintes : " .. n .. " émetteurs avec l'image de pied")
"@
$sortie = Join-Path $Dossier "poser_empreintes_trail.luau"
Set-Content -Path $sortie -Value $luau -Encoding utf8
Write-Host "Script de Studio écrit : $sortie"
