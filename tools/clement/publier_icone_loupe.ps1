# UI-004 partie B (L-654) : publie la loupe du vigile (Search_512.png, PNG 512 transparent) au nom du groupe
# RoundStone Studio, par l'API Open Cloud (Assets, type Decal), note l'ID dans un CSV et écrit poser_decal_loupe.luau.
# Même façon de faire que tools\clement\publier_icones_offres.ps1 : la clé API est demandée au lancement, sans
# s'afficher ni s'enregistrer nulle part ; rien n'est envoyé sans elle. C'est Clément qui lance, au nom du groupe.
#
#   pwsh -File tools\clement\publier_icone_loupe.ps1
#
# Rejouable : si l'ID est déjà dans le CSV, rien n'est renvoyé ; une opération restée en attente est seulement relue.
# À la fin, le script écrit poser_decal_loupe.luau à côté du PNG : à lancer en Edit dans Studio (LAB), il crée le Decal
# ReplicatedStorage/Assets/Icons/UI_Icon_Search (image de la loupe). Ensuite relancer tools\clement\ui004_b_guardalert.luau,
# qui lit ce Decal et pose Search dans BB_GuardAlert.
param(
    [string]$Fichier = "C:\Users\Charment\Documents\StealAShop-Art\UI\UI-004\B3_Search_512_transparent.png",
    [string]$Csv = "C:\Users\Charment\Documents\StealAShop-Art\UI\UI-004\loupe_ids.csv",
    [string]$GroupId = "207192094",
    [string]$Nom = "UI_Icon_Search"
)

if (-not (Test-Path $Fichier)) { Write-Host "Image introuvable : $Fichier" -ForegroundColor Red; exit 1 }
$dossier = Split-Path $Fichier -Parent

$etat = $null
if (Test-Path $Csv) { $etat = Import-Csv $Csv | Where-Object { $_.ItemId -eq $Nom } | Select-Object -First 1 }

$cle = $null
$client = $null
function Ouvrir-Client {
    $secure = Read-Host "Clé API Open Cloud du groupe (Assets API : lecture + écriture)" -AsSecureString
    $script:cle = [System.Net.NetworkCredential]::new("", $secure).Password
    if ([string]::IsNullOrWhiteSpace($script:cle)) { Write-Host "Pas de clé, rien n'est envoyé." -ForegroundColor Red; exit 1 }
    $script:client = [System.Net.Http.HttpClient]::new()
    $script:client.DefaultRequestHeaders.Add("x-api-key", $script:cle)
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

function Noter([string]$assetId, [string]$opId) {
    [pscustomobject]@{ ItemId = $Nom; AssetId = $assetId; Operation = $opId } | Export-Csv $Csv -NoTypeInformation -Encoding utf8
}

$assetId = $null
if ($etat -and $etat.AssetId) {
    $assetId = $etat.AssetId
    Write-Host "déjà publiée : $Nom -> $assetId"
} else {
    Ouvrir-Client
    if ($etat -and $etat.Operation) {
        $assetId = Lire-Operation $etat.Operation
        if ($assetId) { Noter $assetId $etat.Operation; Write-Host "OK $Nom -> $assetId" -ForegroundColor Green }
        else { Write-Host "toujours en attente ($($etat.Operation)), relance plus tard" -ForegroundColor Yellow }
    } else {
        $requete = @{
            assetType = "Decal"
            displayName = $Nom
            description = "Steal a Shop, loupe du vigile qui cherche (UI-004, L-654)"
            creationContext = @{ creator = @{ groupId = $GroupId } }
        } | ConvertTo-Json -Depth 5 -Compress
        $form = [System.Net.Http.MultipartFormDataContent]::new()
        $form.Add([System.Net.Http.StringContent]::new($requete), "request")
        $contenu = [System.Net.Http.ByteArrayContent]::new([System.IO.File]::ReadAllBytes($Fichier))
        $contenu.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::new("image/png")
        $form.Add($contenu, "fileContent", (Split-Path $Fichier -Leaf))
        $rep = $client.PostAsync("https://apis.roblox.com/assets/v1/assets", $form).Result
        $txt = $rep.Content.ReadAsStringAsync().Result
        if (-not $rep.IsSuccessStatusCode) {
            Write-Host "ERREUR $Nom : $([int]$rep.StatusCode) $txt" -ForegroundColor Red
        } else {
            $opId = (($txt | ConvertFrom-Json).path -split '/')[-1]
            Noter "" $opId
            $assetId = Lire-Operation $opId
            if ($assetId) { Noter $assetId $opId; Write-Host "OK $Nom -> $assetId" -ForegroundColor Green }
            else { Write-Host "en attente ($opId), relance le script plus tard" -ForegroundColor Yellow }
        }
    }
    if ($client) { $client.Dispose() }
    $cle = $null
}

if (-not $assetId) { Write-Host "Pas d'ID : poser_decal_loupe.luau n'est pas écrit." -ForegroundColor Yellow; exit 0 }

# Script de Studio : crée le Decal UI_Icon_Search dans Assets/Icons (jamais renommé ni supprimé s'il existe : on change sa Texture).
$luau = @"
--!nocheck
-- UI-004 B : donne la loupe au Decal ReplicatedStorage/Assets/Icons/UI_Icon_Search (créé s'il manque).
-- Écrit par tools/clement/publier_icone_loupe.ps1 (Decal publié au nom du groupe). À lancer en Edit dans le LAB.
-- Ne crée aucun script. Ancienne image gardée dans l'attribut TextureAvant (une seule fois).
local DECAL_ID = $assetId
if game.PlaceId ~= 97573431489081 then error("refus : ce n'est pas le LAB") end
local InsertService = game:GetService("InsertService")
local dossier = game:GetService("ReplicatedStorage"):WaitForChild("Assets"):WaitForChild("Icons")
local ok, modele = pcall(function() return InsertService:LoadAsset(DECAL_ID) end)
local source = ok and modele and modele:FindFirstChildWhichIsA("Decal", true)
if not source then error("LoadAsset a échoué pour le Decal " .. tostring(DECAL_ID)) end
local cible = dossier:FindFirstChild("$Nom")
if not cible then
	cible = Instance.new("Decal")
	cible.Name = "$Nom"
	cible.Parent = dossier
elseif cible:GetAttribute("TextureAvant") == nil then
	cible:SetAttribute("TextureAvant", cible.Texture)
end
cible.Texture = source.Texture
modele:Destroy()
print("UI_Icon_Search : " .. cible.Texture)
"@
$sortie = Join-Path $dossier "poser_decal_loupe.luau"
Set-Content -Path $sortie -Value $luau -Encoding utf8
Write-Host "Script de Studio écrit : $sortie"
