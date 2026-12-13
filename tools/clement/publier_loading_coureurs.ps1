# UI_Loading, nouvelle barre : publie les deux coureurs (voleur et policier, PNG 256 x 256 transparents) au nom du groupe
# RoundStone Studio, par l'API Open Cloud (Assets, type Decal), et note les ID dans un CSV. Ils vont dans
# UI_Loading.Root.Bar.Fill.Runner et .Chaser (constantes VOLEUR_ID et POLICIER_ID de tools\clement\ui_loading_barre.luau).
# Même façon de faire que tools\clement\publier_trefle_pluie.ps1 : la clé API est demandée au lancement, sans
# s'afficher ni s'enregistrer nulle part ; rien n'est envoyé sans elle. C'est Clément qui lance, au nom du groupe.
# Images faites en local (rendu Blender de blocs façon Roblox, outils\blender_coureurs.py et finir_coureurs.py), sans
# génération payante et sans image d'un autre jeu.
#
#   pwsh -File tools\clement\publier_loading_coureurs.ps1
#
# Rejouable : une image déjà dans le CSV n'est pas renvoyée ; une en attente est relue. Ensuite, coller les lignes OK
# au Chef de projet.
param(
    [string]$Dossier = "C:\Users\Charment\Documents\StealAShop-Art\References\UI\Loading_2026-12-12\barre",
    [string]$Csv = "C:\Users\Charment\Documents\StealAShop-Art\References\UI\Loading_2026-12-12\barre\coureurs_ids.csv",
    [string]$GroupId = "207192094"
)

Add-Type -AssemblyName System.Net.Http   # utile sous Windows PowerShell 5.1 ; sans effet sous pwsh

$images = @(
    @{ Nom = "UI_Loading_Voleur";   Fichier = (Join-Path $Dossier "Loading_Voleur.png");   Desc = "Steal a Shop, voleur qui court au bout de la barre de chargement (UI_Loading)" },
    @{ Nom = "UI_Loading_Policier"; Fichier = (Join-Path $Dossier "Loading_Policier.png"); Desc = "Steal a Shop, policier qui poursuit le voleur sur la barre de chargement (UI_Loading)" }
)
foreach ($i in $images) {
    if (-not (Test-Path $i.Fichier)) { Write-Host "Image introuvable : $($i.Fichier)" -ForegroundColor Red; exit 1 }
}

$lignes = @()
if (Test-Path $Csv) { $lignes = @(Import-Csv $Csv) }

$cle = $null
$client = $null
function Ouvrir-Client {
    if ($script:client) { return }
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

function Noter([string]$nom, [string]$assetId, [string]$opId) {
    $autres = @($script:lignes | Where-Object { $_.ItemId -ne $nom })
    $script:lignes = $autres + @([pscustomobject]@{ ItemId = $nom; AssetId = $assetId; Operation = $opId })
    $script:lignes | Export-Csv $Csv -NoTypeInformation -Encoding utf8
}

foreach ($img in $images) {
    $nom = $img.Nom
    $etat = $lignes | Where-Object { $_.ItemId -eq $nom } | Select-Object -First 1
    if ($etat -and $etat.AssetId) {
        Write-Host "déjà publiée : $nom -> $($etat.AssetId)"
        continue
    }
    Ouvrir-Client
    if ($etat -and $etat.Operation) {
        $assetId = Lire-Operation $etat.Operation
        if ($assetId) { Noter $nom $assetId $etat.Operation; Write-Host "OK $nom -> $assetId" -ForegroundColor Green }
        else { Write-Host "toujours en attente ($($etat.Operation)), relance plus tard" -ForegroundColor Yellow }
        continue
    }
    $requete = @{
        assetType = "Decal"
        displayName = $nom
        description = $img.Desc
        creationContext = @{ creator = @{ groupId = $GroupId } }
    } | ConvertTo-Json -Depth 5 -Compress
    $form = [System.Net.Http.MultipartFormDataContent]::new()
    $form.Add([System.Net.Http.StringContent]::new($requete), "request")
    $contenu = [System.Net.Http.ByteArrayContent]::new([System.IO.File]::ReadAllBytes($img.Fichier))
    $contenu.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::new("image/png")
    $form.Add($contenu, "fileContent", (Split-Path $img.Fichier -Leaf))
    $rep = $client.PostAsync("https://apis.roblox.com/assets/v1/assets", $form).Result
    $txt = $rep.Content.ReadAsStringAsync().Result
    if (-not $rep.IsSuccessStatusCode) {
        Write-Host "ERREUR $nom : $([int]$rep.StatusCode) $txt" -ForegroundColor Red
        continue
    }
    $opId = (($txt | ConvertFrom-Json).path -split '/')[-1]
    Noter $nom "" $opId
    $assetId = Lire-Operation $opId
    if ($assetId) { Noter $nom $assetId $opId; Write-Host "OK $nom -> $assetId" -ForegroundColor Green }
    else { Write-Host "en attente ($opId), relance le script plus tard" -ForegroundColor Yellow }
}
if ($client) { $client.Dispose() }
$cle = $null
