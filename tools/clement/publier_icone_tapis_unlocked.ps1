# L-910 point 5 (15/12) : icône de l'amélioration du tapis pour le bandeau Unlocked (UI_NextPurchase).
# 1. Publie UI_Icon_Upgrade_Treadmill.png (docs\claude\produits-robux\icones_15-12) en Decal au nom du groupe RoundStone
#    Studio, par l'API Open Cloud (Assets, type Decal), et note l'ID dans tapis_unlocked_ids.csv, à côté du PNG.
# 2. Écrit à côté du PNG poser_icone_tapis_unlocked.luau : le modèle tools\clement\poser_icone_tapis_unlocked.luau avec
#    l'ID rempli. L'exécutant Studio le lance en Edit, dans le DEV ou le LAB, DRY_RUN = true d'abord.
# Même façon de faire que publier_icone_longlock.ps1 : la clé API est demandée au lancement, sans s'afficher ni
# s'enregistrer nulle part ; rien n'est envoyé sans elle. C'est Clément qui lance, au nom du groupe.
#
#   Voir sans rien envoyer : pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\publier_icone_tapis_unlocked.ps1" -Essai
#   Publier :                pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\publier_icone_tapis_unlocked.ps1"
#
# Rejouable : une icône déjà publiée (ID dans le CSV) n'est pas renvoyée ; une opération restée en attente est seulement
# relue, jamais renvoyée (pas de doublon).
param(
    [switch]$Essai,
    [string]$Dossier = "C:\Users\Charment\Documents\Stealashop\docs\claude\produits-robux\icones_15-12",
    [string]$GroupId = "207192094"
)

$NOM = "UI_Icon_Upgrade_Treadmill"
$fichier = Join-Path $Dossier "$NOM.png"
if (-not (Test-Path $fichier)) { Write-Host "Image introuvable : $fichier" -ForegroundColor Red; exit 1 }

$client = $null
$cle = $null
function Ouvrir-Client([string]$invite) {
    $secure = Read-Host $invite -AsSecureString
    $script:cle = [System.Net.NetworkCredential]::new("", $secure).Password
    if ([string]::IsNullOrWhiteSpace($script:cle)) { Write-Host "Pas de clé, rien n'est envoyé." -ForegroundColor Red; exit 1 }
    $script:client = [System.Net.Http.HttpClient]::new()
    $script:client.DefaultRequestHeaders.Add("x-api-key", $script:cle)
}
function Fermer-Client {
    if ($script:client) { $script:client.Dispose() }
    $script:client = $null
    $script:cle = $null
}

$Csv = Join-Path $Dossier "tapis_unlocked_ids.csv"
$lignes = @()
if (Test-Path $Csv) { $lignes = @(Import-Csv $Csv) }
$etat = $lignes | Where-Object { $_.ItemId -eq $NOM } | Select-Object -First 1

function Noter([string]$assetId, [string]$opId) {
    $autres = @($script:lignes | Where-Object { $_.ItemId -ne $NOM })
    $script:lignes = $autres + [pscustomobject]@{ ItemId = $NOM; AssetId = $assetId; Operation = $opId }
    $script:lignes | Export-Csv $Csv -NoTypeInformation -Encoding utf8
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

$assetId = $null
if ($etat -and $etat.AssetId) {
    $assetId = $etat.AssetId
    Write-Host "déjà publiée : $NOM -> $assetId"
} elseif ($Essai) {
    Write-Host "Essai : publierait $fichier en Decal « $NOM » du groupe $GroupId. Rien n'est envoyé." -ForegroundColor Yellow
    exit 0
} else {
    Ouvrir-Client "Clé API Open Cloud du groupe (Assets API : lecture + écriture)"
    if ($etat -and $etat.Operation) {
        $assetId = Lire-Operation $etat.Operation
        if ($assetId) { Noter $assetId $etat.Operation; Write-Host "OK $NOM -> $assetId" -ForegroundColor Green }
        else { Write-Host "toujours en attente ($($etat.Operation)), relance plus tard" -ForegroundColor Yellow }
    } else {
        $requete = @{
            assetType = "Decal"
            displayName = $NOM
            description = "Steal a Shop, icône de l'amélioration du tapis dans le bandeau Unlocked (L-910 point 5)"
            creationContext = @{ creator = @{ groupId = $GroupId } }
        } | ConvertTo-Json -Depth 5 -Compress
        $form = [System.Net.Http.MultipartFormDataContent]::new()
        $form.Add([System.Net.Http.StringContent]::new($requete), "request")
        $contenu = [System.Net.Http.ByteArrayContent]::new([System.IO.File]::ReadAllBytes($fichier))
        $contenu.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::new("image/png")
        $form.Add($contenu, "fileContent", (Split-Path $fichier -Leaf))
        $rep = $client.PostAsync("https://apis.roblox.com/assets/v1/assets", $form).Result
        $txt = $rep.Content.ReadAsStringAsync().Result
        if (-not $rep.IsSuccessStatusCode) {
            Write-Host "ERREUR $NOM : $([int]$rep.StatusCode) $txt" -ForegroundColor Red
        } else {
            $opId = (($txt | ConvertFrom-Json).path -split '/')[-1]
            Noter "" $opId
            $assetId = Lire-Operation $opId
            if ($assetId) { Noter $assetId $opId; Write-Host "OK $NOM -> $assetId" -ForegroundColor Green }
            else { Write-Host "en attente ($opId), relance le script plus tard" -ForegroundColor Yellow }
        }
    }
    Fermer-Client
}

# Script de Studio : le modèle avec l'ID publié.
if ($assetId) {
    $modele = Join-Path $PSScriptRoot "poser_icone_tapis_unlocked.luau"
    if (-not (Test-Path $modele)) { Write-Host "Modèle introuvable : $modele" -ForegroundColor Red; exit 1 }
    $texte = (Get-Content $modele -Raw -Encoding utf8).Replace("local DECAL_ID = 0 ", "local DECAL_ID = $assetId ")
    $sortie = Join-Path $Dossier "poser_icone_tapis_unlocked.luau"
    Set-Content -Path $sortie -Value $texte -Encoding utf8 -NoNewline
    Write-Host "Script de Studio écrit : $sortie. À lancer en Edit (DEV ou LAB), DRY_RUN = true d'abord."
}
