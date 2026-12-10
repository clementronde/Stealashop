# L-713 / L-745 : publie les images du cercle du crochetage (UI_Lockpick, maquette UI-003 validée par Clément le 10/12)
# au nom du groupe RoundStone Studio par l'API Open Cloud (Assets, type Decal), note les ID dans un CSV et les écrit
# dans tools\clement\ui_lockpick_build.luau (lignes « local ID_… = »). Même chaîne que publier_empreintes_trail.ps1 :
# la clé API est demandée au lancement, sans s'afficher ni s'enregistrer ; rien n'est envoyé sans elle. C'est Clément
# qui lance, au nom du groupe.
#
#   pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\publier_lockpick.ps1"
#
# 6 images blanches sur fond transparent, teintées dans Studio (UIGradient ou ImageColor3) :
#   UI_Lockpick_Track       l'anneau (0,70 à 1,00 du rayon), 512 × 512
#   UI_Lockpick_TrackEdge   ses deux liserés (dehors et dedans, 0,036 du rayon), 512 × 512
#   UI_Lockpick_Zone46      l'arc de 46° vers le haut (le liseré blanc de la zone), 512 × 512
#   UI_Lockpick_Zone46_Fill le même arc rentré de 2 % (le remplissage vert), 512 × 512
#   UI_Lockpick_Zone46_Glow le halo flou de l'arc, 640 × 640 (1,25 fois le cercle)
#   UI_Lockpick_Needle      l'aiguille vers le haut, contour noir, 512 × 512
# Rejouable : un ID déjà dans le CSV n'est pas renvoyé ; une opération restée en attente est seulement relue.
param(
    [string]$Dossier = "C:\Users\Charment\Documents\StealAShop-Art\Publication\2026-12-10_Lockpick",
    [string]$GroupId = "207192094",
    [string]$ScriptPose = "C:\Users\Charment\Documents\Stealashop\tools\clement\ui_lockpick_build.luau"
)

$images = @(
    @{ Nom = "UI_Lockpick_Track"; Ligne = "ID_TRACK" },
    @{ Nom = "UI_Lockpick_TrackEdge"; Ligne = "ID_TRACK_EDGE" },
    @{ Nom = "UI_Lockpick_Zone46"; Ligne = "ID_ZONE" },
    @{ Nom = "UI_Lockpick_Zone46_Fill"; Ligne = "ID_ZONE_FILL" },
    @{ Nom = "UI_Lockpick_Zone46_Glow"; Ligne = "ID_ZONE_GLOW" },
    @{ Nom = "UI_Lockpick_Needle"; Ligne = "ID_NEEDLE" }
)
foreach ($im in $images) { $im.Fichier = Join-Path $Dossier "$($im.Nom).png" }
$Csv = Join-Path $Dossier "lockpick_ids.csv"
foreach ($im in $images) { if (-not (Test-Path $im.Fichier)) { Write-Host "Image introuvable : $($im.Fichier)" -ForegroundColor Red; exit 1 } }
if (-not (Test-Path $ScriptPose)) { Write-Host "Script de construction introuvable : $ScriptPose" -ForegroundColor Red; exit 1 }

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
        description = "Steal a Shop, cercle du crochetage (UI_Lockpick)"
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

foreach ($im in $images) {
    $e = $etat[$im.Nom]
    if (-not ($e -and $e.AssetId)) { Write-Host "Il manque l'ID de $($im.Nom) : le script de construction n'est pas modifié." -ForegroundColor Yellow; exit 0 }
}

# recopie les ID des Decals dans le script de construction, sans toucher au reste
$lignes = Get-Content -Path $ScriptPose -Encoding utf8
foreach ($im in $images) {
    $id = $etat[$im.Nom].AssetId
    $motif = "^local $($im.Ligne) = \d+"
    $n = 0
    $lignes = $lignes | ForEach-Object {
        if ($_ -match $motif) { $n++; "local $($im.Ligne) = $id -- $($im.Nom), écrit par publier_lockpick.ps1" } else { $_ }
    }
    if ($n -ne 1) { Write-Host "Ligne « local $($im.Ligne) = » introuvable dans $ScriptPose" -ForegroundColor Red; exit 1 }
}
Set-Content -Path $ScriptPose -Value $lignes -Encoding utf8
Write-Host "$($images.Count) ID écrits dans $ScriptPose" -ForegroundColor Green
