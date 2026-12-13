# TUT-002 v4 (validé par Clément le 13/12) : publie les 13 images du guidage du tuto (main de clic sans pouce, repos et clic,
# 4 coins dorés, anneau piste et remplissage, cadenas fermé et ouvert, chevrons des Steps, flèche de bord, rendu de la
# ventouse en repli) au nom du groupe RoundStone Studio, par l'API Open Cloud (Assets, type Decal), note chaque ID dans
# icones_tuto_ids.csv (dans StealAShop-Art\Icons\Tuto_2026-12-13) et écrit tut002_guidage_pret.luau à côté des PNG :
# c'est tools\clement\tut002_guidage.luau avec la table IMAGES remplie.
# Même façon de faire que tools\clement\publier_icones_manquantes.ps1 : la clé API est demandée au lancement, sans
# s'afficher ni s'enregistrer nulle part ; rien n'est envoyé sans elle. C'est Clément qui lance, au nom du groupe.
#
#   Essai sur une seule image :  pwsh -File tools\clement\publier_icones_tuto.ps1 -Limite 1
#   Toutes :                     pwsh -File tools\clement\publier_icones_tuto.ps1
#
# Rejouable : une image déjà publiée (ID dans le CSV) est sautée ; une opération restée en attente est seulement relue,
# jamais renvoyée. Seuls les noms ci-dessous partent. Le script de Studio produit se lance en Edit dans le DEV,
# DRY_RUN = true d'abord, par l'exécutant Studio.
param(
    [string]$Dossier = "C:\Users\Charment\Documents\StealAShop-Art\Icons\Tuto_2026-12-13",
    [string]$Csv = "",
    [string]$GroupId = "207192094",
    [int]$Limite = 0,
    [string[]]$Seulement = @()
)

$NOMS = @(
    "UI_Tuto_HandCursor", "UI_Tuto_HandCursorClick",
    "UI_Icon_Tuto_CornerTL", "UI_Icon_Tuto_CornerTR", "UI_Icon_Tuto_CornerBL", "UI_Icon_Tuto_CornerBR",
    "UI_Icon_Tuto_RingTrack", "UI_Icon_Tuto_RingFill", "UI_Icon_Tuto_LockClosed", "UI_Icon_Tuto_LockOpen",
    "UI_Icon_Tuto_Steps", "UI_Icon_Tuto_EdgeArrow", "UI_Icon_Tuto_PlungerRender"
)
# Clé de la table IMAGES de tut002_guidage.luau pour chaque image.
$CLES = @{
    "UI_Tuto_HandCursor" = "HandCursor"; "UI_Tuto_HandCursorClick" = "HandCursorClick";
    "UI_Icon_Tuto_CornerTL" = "CornerTL"; "UI_Icon_Tuto_CornerTR" = "CornerTR"; "UI_Icon_Tuto_CornerBL" = "CornerBL"; "UI_Icon_Tuto_CornerBR" = "CornerBR";
    "UI_Icon_Tuto_RingTrack" = "RingTrack"; "UI_Icon_Tuto_RingFill" = "RingFill"; "UI_Icon_Tuto_LockClosed" = "LockClosed"; "UI_Icon_Tuto_LockOpen" = "LockOpen";
    "UI_Icon_Tuto_Steps" = "Steps"; "UI_Icon_Tuto_EdgeArrow" = "EdgeArrow"; "UI_Icon_Tuto_PlungerRender" = "PlungerRender"
}
function Chemin-Image([string]$nom) {
    return Join-Path $Dossier "$nom.png"
}
if (-not $Csv) { $Csv = Join-Path $Dossier "icones_tuto_ids.csv" }
$modele = Join-Path $PSScriptRoot "tut002_guidage.luau"
if (-not (Test-Path $modele)) { Write-Host "Modèle introuvable : $modele" -ForegroundColor Red; exit 1 }
foreach ($n in $Seulement) { if ($NOMS -notcontains $n) { Write-Host "Nom inconnu : $n" -ForegroundColor Red; exit 1 } }
$manquants = $NOMS | Where-Object { -not (Test-Path (Chemin-Image $_)) }
if ($manquants) { Write-Host "Images introuvables : $(($manquants | ForEach-Object { Chemin-Image $_ }) -join ', ')" -ForegroundColor Red; exit 1 }

$etat = @{}
if (Test-Path $Csv) { Import-Csv $Csv | ForEach-Object { $etat[$_.ItemId] = $_ } }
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
        description = "Steal a Shop, icône $itemId (ICO-001)"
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
Write-Host "IDs notés dans $Csv"

# Script de Studio : le modèle avec les ID publiés (une ligne « Nom = 0, » par icône ; 0 = pas encore publié, sauté).
$texte = Get-Content $modele -Raw -Encoding utf8
$poses = 0
foreach ($nom in $NOMS) {
    $l = $etat[$nom]
    if ($l -and $l.AssetId) { $cle2 = $CLES[$nom]; $texte = $texte.Replace("`t$cle2 = 0,", "`t$cle2 = $($l.AssetId),"); $poses++ }
}
$sortie = Join-Path $Dossier "tut002_guidage_pret.luau"
Set-Content -Path $sortie -Value $texte -Encoding utf8 -NoNewline
Write-Host "Script de Studio écrit : $sortie ($poses ID sur $($NOMS.Count)). À lancer en Edit (DEV ou LAB), DRY_RUN = true d'abord."
