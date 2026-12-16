# Icônes de zone du 16/12 (faites par ChatGPT, validées par Clément le 16/12 : « Validées »). UNE commande publie les 7 PNG
# UI_Icon_Zone1 à UI_Icon_Zone7 de StealAShop-Art\Icons\Zones_2026-12-16 au nom du groupe RoundStone Studio, par l'API
# Open Cloud (Assets, type Decal), et note chaque ID dans Icons\Zones_2026-12-16\ids.csv (ItemId, AssetId).
# Elles remplacent les anciennes UI_Icon_Zone2 à 7 (copies d'icônes d'objets) : ce sont de NOUVELLES images, publiées même si
# les anciennes ont un ID (seul ids.csv de ce dossier compte pour sauter une image déjà publiée).
# ID de Decal : l'image est la Texture du Decal ; le script de Studio la lit lui-même (InsertService:LoadAsset).
# La clé API (Assets API : lecture + écriture, groupe 207192094) est demandée au lancement, sans s'afficher ni s'enregistrer.
#   Essai sur une seule image :  pwsh -File tools\clement\publier_icones_zones_2026-12-16.ps1 -Limite 1
#   Toutes :                     pwsh -File tools\clement\publier_icones_zones_2026-12-16.ps1
# À la fin : écrit Icons\Zones_2026-12-16\poser_icones_zones_2026-12-16.luau (modèle tools\clement\poser_icones_zones_2026-12-16.luau
# avec les ID remplis ; en Edit dans le DEV ou le LAB, DRY_RUN = true d'abord, par l'exécutant Studio).
param(
    [string]$Dossier = "C:\Users\Charment\Documents\StealAShop-Art\Icons\Zones_2026-12-16",
    [string]$Csv = "",
    [string]$GroupId = "207192094",
    [int]$Limite = 0,
    [string[]]$Seulement = @()
)
Add-Type -AssemblyName System.Net.Http

$NOMS = @(
    "UI_Icon_Zone1", "UI_Icon_Zone2", "UI_Icon_Zone3", "UI_Icon_Zone4", "UI_Icon_Zone5", "UI_Icon_Zone6", "UI_Icon_Zone7"
)
# Les 5 images aussi listées par publier_icones_manquantes.ps1 (Manquantes_2026-12-13) : leurs ID y sont reportés à la fin.
$COMMUNS = @()
# CSV des lots précédents : un nom qui y a un ID est déjà publié.
$racine = "C:\Users\Charment\Documents"
$DEJA = @()
function Chemin-Image([string]$nom) { return Join-Path $Dossier "$nom.png" }
if (-not $Csv) { $Csv = Join-Path $Dossier "ids.csv" }
$modele = Join-Path $PSScriptRoot "poser_icones_zones_2026-12-16.luau"
if (-not (Test-Path $modele)) { Write-Host "Modèle introuvable : $modele" -ForegroundColor Red; exit 1 }
foreach ($n in $Seulement) { if ($NOMS -notcontains $n) { Write-Host "Nom inconnu : $n" -ForegroundColor Red; exit 1 } }
$manquants = $NOMS | Where-Object { -not (Test-Path (Chemin-Image $_)) }
if ($manquants) { Write-Host "Images introuvables : $(($manquants | ForEach-Object { Chemin-Image $_ }) -join ', ')" -ForegroundColor Red; exit 1 }

# État : ids.csv d'abord ; les CSV des lots précédents servent seulement à sauter ce qui est déjà publié.
$etat = @{}
if (Test-Path $Csv) { Import-Csv $Csv | ForEach-Object { $etat[$_.ItemId] = $_ } }
$dejaPublie = @{}
foreach ($f in $DEJA) {
    if (Test-Path $f) { Import-Csv $f | ForEach-Object { if ($_.AssetId) { $dejaPublie[$_.ItemId] = $_.AssetId } } }
}
foreach ($n in $NOMS) {
    if (-not ($etat[$n] -and $etat[$n].AssetId) -and $dejaPublie[$n]) {
        $etat[$n] = [pscustomobject]@{ ItemId = $n; AssetId = $dejaPublie[$n]; Operation = "" }
        Write-Host "déjà publié ailleurs : $n -> $($dejaPublie[$n])" -ForegroundColor DarkGray
    }
}
$aFaire = $NOMS | Where-Object { ($Seulement.Count -eq 0 -or $Seulement -contains $_) -and -not ($etat[$_] -and $etat[$_].AssetId) }
Write-Host "$($aFaire.Count) image(s) à publier sur $($NOMS.Count)"

$client = $null
$cle = $null
if ($aFaire.Count -gt 0) {
    $secure = Read-Host "Clé API Open Cloud du groupe (Assets API : lecture + écriture)" -AsSecureString
    $cle = [System.Net.NetworkCredential]::new("", $secure).Password
    if ([string]::IsNullOrWhiteSpace($cle)) { Write-Host "Pas de clé, rien n'est envoyé." -ForegroundColor Red; exit 1 }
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

function Noter([string]$itemId, [string]$assetId, [string]$opId) {
    $etat[$itemId] = [pscustomobject]@{ ItemId = $itemId; AssetId = $assetId; Operation = $opId }
    $NOMS | ForEach-Object {
        if ($etat[$_]) { $etat[$_] } else { [pscustomobject]@{ ItemId = $_; AssetId = ""; Operation = "" } }
    } | Export-Csv $Csv -NoTypeInformation -Encoding utf8
}

$faits = 0
foreach ($itemId in $aFaire) {
    if ($Limite -gt 0 -and $faits -ge $Limite) { break }
    $ligne = $etat[$itemId]
    if ($ligne -and $ligne.Operation) {
        $assetId = Lire-Operation $ligne.Operation
        if ($assetId) { Noter $itemId $assetId $ligne.Operation; Write-Host "OK $itemId -> $assetId" -ForegroundColor Green }
        else { Write-Host "toujours en attente : $itemId ($($ligne.Operation))" -ForegroundColor Yellow }
        $faits++
        continue
    }
    $chemin = Chemin-Image $itemId
    $requete = @{
        assetType = "Decal"
        displayName = $itemId
        description = "Steal a Shop, image d'UI $itemId (images manquantes du 14/12)"
        creationContext = @{ creator = @{ groupId = $GroupId } }
    } | ConvertTo-Json -Depth 5 -Compress
    $form = [System.Net.Http.MultipartFormDataContent]::new()
    $form.Add([System.Net.Http.StringContent]::new($requete), "request")
    $contenu = [System.Net.Http.ByteArrayContent]::new([System.IO.File]::ReadAllBytes($chemin))
    $contenu.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::new("image/png")
    $form.Add($contenu, "fileContent", "$itemId.png")
    $rep = $client.PostAsync("https://apis.roblox.com/assets/v1/assets", $form).Result
    $txt = $rep.Content.ReadAsStringAsync().Result
    $faits++
    if (-not $rep.IsSuccessStatusCode) {
        Write-Host "ERREUR $itemId : $([int]$rep.StatusCode) $txt" -ForegroundColor Red
        if ([int]$rep.StatusCode -eq 401 -or [int]$rep.StatusCode -eq 403) { break }
        if ([int]$rep.StatusCode -eq 429) { Write-Host "  trop de requêtes, pause de 30 s" -ForegroundColor Yellow; Start-Sleep -Seconds 30 }
        continue
    }
    $opId = (($txt | ConvertFrom-Json).path -split '/')[-1]
    Noter $itemId "" $opId
    $assetId = Lire-Operation $opId
    if ($assetId) { Noter $itemId $assetId $opId; Write-Host "OK $itemId -> $assetId" -ForegroundColor Green }
    else { Write-Host "en attente : $itemId ($opId), relance le script plus tard" -ForegroundColor Yellow }
    Start-Sleep -Milliseconds 500
}
if ($client) { $client.Dispose() }
$cle = $null
if (Test-Path $Csv) { Write-Host "IDs notés dans $Csv" } else { Write-Host "Aucun ID noté (rien publié)." }

# Script de Studio : le modèle avec les ID publiés (une ligne « Nom = 0, » par icône ; 0 = pas encore publié, sauté).
$texte = Get-Content $modele -Raw -Encoding utf8
$poses = 0
foreach ($nom in $NOMS) {
    $l = $etat[$nom]
    if ($l -and $l.AssetId) {
        $avant = $texte
        $texte = $texte.Replace("`t$nom = 0,", "`t$nom = $($l.AssetId),")
        if ($texte -ne $avant) { $poses++ }
    }
}
$sortie = Join-Path $Dossier "poser_icones_zones_2026-12-16.luau"
Set-Content -Path $sortie -Value $texte -Encoding utf8 -NoNewline
Write-Host "Script de Studio écrit : $sortie ($poses ID sur 7 icônes). À lancer en Edit (DEV ou LAB), DRY_RUN = true d'abord, par l'exécutant." -ForegroundColor Cyan

# Reporte les 5 ID communs dans le CSV du lot du 13/12 (évite un doublon si publier_icones_manquantes.ps1 est lancé ensuite).
$ancien = Join-Path $racine "StealAShop-Art\Icons\Manquantes_2026-12-13\icones_manquantes_ids.csv"
if (Test-Path $ancien) {
    $lignes = @(Import-Csv $ancien)
    $change = $false
    foreach ($nom in $COMMUNS) {
        $l = $etat[$nom]
        if (-not ($l -and $l.AssetId)) { continue }
        $existe = $lignes | Where-Object { $_.ItemId -eq $nom }
        if ($existe) {
            if (-not $existe.AssetId) { $existe.AssetId = $l.AssetId; $existe.Operation = $l.Operation; $change = $true }
        } else {
            $lignes += [pscustomobject]@{ ItemId = $nom; AssetId = $l.AssetId; Operation = $l.Operation }; $change = $true
        }
    }
    if ($change) { $lignes | Export-Csv $ancien -NoTypeInformation -Encoding utf8; Write-Host "ID reportés dans $ancien" -ForegroundColor Cyan }
}
