# Tuto, flèche au sol B (choix de Clément du 10/12 : gros chevrons jaunes détourés, sans ruban).
# Publie la texture au nom du groupe RoundStone Studio par l'API Open Cloud (Assets, type Decal), note l'ID dans un CSV
# et l'écrit dans tools\clement\fx_tutorial_arrow_b.luau (ligne « local DECAL_ID = … »). Même chaîne que
# publier_empreintes_trail.ps1 et publier_icone_loupe.ps1 : la clé API est demandée au lancement, sans s'afficher ni
# s'enregistrer ; rien n'est envoyé sans elle. C'est Clément qui lance, au nom du groupe.
#
#   pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\publier_fleche_tuto_b.ps1"
#
# Image envoyée : FX_Tutorial_Arrow_B_vers_cible.png, le dessin B retourné haut-bas. Sur un Beam, le haut de l'image
# est du côté d'Attachment0 (vérifié le 07/11) ; le tuto met Attachment0 aux pieds du joueur et Attachment1 sur la
# cible, donc le chevron doit pointer vers le bas de l'image pour pointer vers la cible.
# Rejouable : un ID déjà dans le CSV n'est pas renvoyé ; une opération restée en attente est seulement relue.
param(
    [string]$Dossier = "C:\Users\Charment\Documents\StealAShop-Art\Publication\2026-12-10_Tuto_fleches",
    [string]$GroupId = "207192094",
    [string]$ScriptPose = "C:\Users\Charment\Documents\Stealashop\tools\clement\fx_tutorial_arrow_b.luau"
)

$images = @(
    @{ Nom = "FX_Tutorial_Arrow_B"; Fichier = Join-Path $Dossier "FX_Tutorial_Arrow_B_vers_cible.png" }
)
$Csv = Join-Path $Dossier "fleche_tuto_ids.csv"
foreach ($im in $images) { if (-not (Test-Path $im.Fichier)) { Write-Host "Image introuvable : $($im.Fichier)" -ForegroundColor Red; exit 1 } }
if (-not (Test-Path $ScriptPose)) { Write-Host "Script de pose introuvable : $ScriptPose" -ForegroundColor Red; exit 1 }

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
        description = "Steal a Shop, flèche au sol du tutoriel (chevrons B)"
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

$b = $etat["FX_Tutorial_Arrow_B"]
if (-not ($b -and $b.AssetId)) { Write-Host "Pas encore d'ID : fx_tutorial_arrow_b.luau n'est pas modifié." -ForegroundColor Yellow; exit 0 }

# recopie l'ID du Decal dans le script de pose (ligne « local DECAL_ID = … »), sans toucher au reste
$lignes = Get-Content -Path $ScriptPose -Encoding utf8
$n = 0
$lignes = $lignes | ForEach-Object {
    if ($_ -match '^local DECAL_ID = \d+') { $n++; "local DECAL_ID = $($b.AssetId) -- écrit par publier_fleche_tuto_b.ps1" } else { $_ }
}
if ($n -ne 1) { Write-Host "Ligne « local DECAL_ID = » introuvable dans $ScriptPose" -ForegroundColor Red; exit 1 }
Set-Content -Path $ScriptPose -Value $lignes -Encoding utf8
Write-Host "ID $($b.AssetId) écrit dans $ScriptPose" -ForegroundColor Green
