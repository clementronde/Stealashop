# Packs de la boutique Robux selon la quantité (15/12, demande de Clément). UNE commande publie les images de
# StealAShop-Art\Icons\Packs_quantite_2026-12-15 qui n'ont pas encore d'ID, au nom du groupe RoundStone Studio, par l'API
# Open Cloud (Assets, type Decal), et note chaque ID dans ids.csv du même dossier (ItemId, AssetId = ID de Decal ; l'image est
# sa Texture, lue par le script de Studio avec InsertService:LoadAsset). Même façon de faire que
# publier_images_manquantes_2026-12-14.ps1 : la clé API (Assets API : lecture + écriture, groupe 207192094) est demandée au
# lancement, sans s'afficher ni s'enregistrer nulle part ; rien n'est envoyé sans elle. C'est Clément qui lance.
#
#   Les 3 images dont la boutique a besoin tout de suite :
#     pwsh -File tools\clement\publier_packs_quantite_2026-12-15.ps1 -Seulement UI_F2R_PackCash300,UI_F2R_PackSpeed30,UI_F2R_PackSpeed60
#   Les 5 (UI_F2R_PackSpeed180 et _480 ne servent qu'avec la retouche du Template, RETOUCHE_TEMPLATE_SPEED) :
#     pwsh -File tools\clement\publier_packs_quantite_2026-12-15.ps1
#   Essai sur une seule image : ajouter -Limite 1
#
# Rejouable : une image déjà publiée (ID dans ids.csv) est sautée ; une opération restée en attente est seulement relue.
# À la fin, le script écrit Packs_quantite_2026-12-15\packs_icones_quantite.luau : le modèle tools\clement\packs_icones_quantite.luau
# avec les ID remplis (à lancer en Edit, DEV ou LAB, DRY_RUN = true d'abord, par l'exécutant Studio).
param(
    [string]$Dossier = "C:\Users\Charment\Documents\StealAShop-Art\Icons\Packs_quantite_2026-12-15",
    [string]$GroupId = "207192094",
    [int]$Limite = 0,
    [string[]]$Seulement = @()
)
Add-Type -AssemblyName System.Net.Http

$NOMS = @("UI_F2R_PackCash300", "UI_F2R_PackSpeed30", "UI_F2R_PackSpeed60", "UI_F2R_PackSpeed180", "UI_F2R_PackSpeed480")
$Csv = Join-Path $Dossier "ids.csv"
$modele = Join-Path $PSScriptRoot "packs_icones_quantite.luau"
function Chemin-Image([string]$nom) { return Join-Path $Dossier "$nom.png" }
if (-not (Test-Path $modele)) { Write-Host "Modèle introuvable : $modele" -ForegroundColor Red; exit 1 }
foreach ($n in $Seulement) { if ($NOMS -notcontains $n) { Write-Host "Nom inconnu : $n" -ForegroundColor Red; exit 1 } }
$manquants = $NOMS | Where-Object { -not (Test-Path (Chemin-Image $_)) }
if ($manquants) { Write-Host "Images introuvables : $(($manquants | ForEach-Object { Chemin-Image $_ }) -join ', ')" -ForegroundColor Red; exit 1 }

$etat = @{}
if (Test-Path $Csv) { Import-Csv $Csv | ForEach-Object { $etat[$_.ItemId] = $_ } }
$aFaire = $NOMS | Where-Object { ($Seulement.Count -eq 0 -or $Seulement -contains $_) -and -not ($etat[$_] -and $etat[$_].AssetId) }
Write-Host "$(@($aFaire).Count) image(s) à publier sur $($NOMS.Count)"

$client = $null
$cle = $null
if (@($aFaire).Count -gt 0) {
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
    $requete = @{
        assetType = "Decal"
        displayName = $itemId
        description = "Steal a Shop, image de pack de la boutique Robux $itemId (15/12)"
        creationContext = @{ creator = @{ groupId = $GroupId } }
    } | ConvertTo-Json -Depth 5 -Compress
    $form = [System.Net.Http.MultipartFormDataContent]::new()
    $form.Add([System.Net.Http.StringContent]::new($requete), "request")
    $contenu = [System.Net.Http.ByteArrayContent]::new([System.IO.File]::ReadAllBytes((Chemin-Image $itemId)))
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

# Script de Studio : le modèle avec les ID publiés (une ligne « Nom = 0, » par image ; 0 = pas encore publiée, sautée).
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
$sortie = Join-Path $Dossier "packs_icones_quantite.luau"
Set-Content -Path $sortie -Value $texte -Encoding utf8 -NoNewline
Write-Host "Script de Studio écrit : $sortie ($poses ID sur $($NOMS.Count)). À lancer en Edit (DEV ou LAB), DRY_RUN = true d'abord, par l'exécutant." -ForegroundColor Cyan
