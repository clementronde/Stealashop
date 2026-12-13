# VFX-010 : publie le PNG de reflets des vitres des magasins PNJ (FX_Window_Glints.png, fait par script Python, aucune image IA)
# au nom du groupe RoundStone Studio, par l'API Open Cloud (Assets, type Decal), et note l'ID dans un CSV.
# Même façon de faire que tools\clement\publier_trefle_pluie.ps1 : la clé API est demandée au lancement, sans
# s'afficher ni s'enregistrer nulle part ; rien n'est envoyé sans elle. C'est Clément qui lance, au nom du groupe.
#
#   pwsh -File tools\clement\publier_vitre_reflets.ps1
#
# Rejouable : si l'ID est déjà dans le CSV, rien n'est renvoyé. Ensuite, coller l'ID dans GLINT_TEXTURE de
# tools\clement\vfx010_vitres_reflets.luau (le script sait passer de l'ID du Decal à l'image) et la ligne OK au Chef de projet.
param(
    [string]$Fichier = "C:\Users\Charment\Documents\StealAShop-Art\VFX\Vitres\FX_Window_Glints.png",
    [string]$Csv = "C:\Users\Charment\Documents\StealAShop-Art\VFX\Vitres\vitre_reflets_ids.csv",
    [string]$GroupId = "207192094",
    [string]$Nom = "FX_Window_Glints"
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
            description = "Steal a Shop, reflets des vitrines PNJ (VFX-010)"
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
