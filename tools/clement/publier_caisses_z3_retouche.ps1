# Caisses creuses de la zone 3 (BOX-001, 08/12) : publie StealAShop-Art/Boxes/Zones/3D/Meshy_retouche/PROTO_Z3_Retouche.glb
# (les 4 caisses, textures incluses) au nom du groupe RoundStone Studio (207192094), par l'API Open Cloud (Assets), en un
# seul asset de type Model. L'ID est écrit dans Meshy_retouche/asset_id.txt ; Claude l'insère ensuite dans le LAB et lance
# tools/clement/box_z3_retouche_setup.luau. Même façon de faire que publier_objets_v52.ps1 : la clé API (Assets API,
# lecture + écriture) est demandée au lancement, sans s'afficher ni s'enregistrer nulle part.
#
#   pwsh -File tools\clement\publier_caisses_z3_retouche.ps1
#
# Rejouable : déjà publié (ID dans asset_id.txt) = rien n'est renvoyé ; une opération restée en attente est seulement
# relue (pas de doublon). Un asset publié est permanent : seul le Creator Dashboard peut l'archiver.
param(
    [string]$Fichier = "C:\Users\Charment\Documents\StealAShop-Art\Boxes\Zones\3D\Meshy_retouche\PROTO_Z3_Retouche.glb",
    [string]$GroupId = "207192094"
)

Add-Type -AssemblyName System.Net.Http
$Dossier = Split-Path $Fichier -Parent
$Etat = Join-Path $Dossier "asset_id.txt"
if (-not (Test-Path $Fichier)) { Write-Host "Fichier introuvable : $Fichier" -ForegroundColor Red; exit 1 }

$assetId = ""
$opId = ""
if (Test-Path $Etat) {
    foreach ($l in Get-Content $Etat) {
        if ($l -match '^AssetId=(\d+)') { $assetId = $Matches[1] }
        if ($l -match '^Operation=(.+)$') { $opId = $Matches[1].Trim() }
    }
}
if ($assetId) { Write-Host "Déjà publié : $assetId (dans $Etat)." -ForegroundColor Green; exit 0 }

$secure = Read-Host "Clé API Open Cloud du groupe (Assets API : lecture + écriture)" -AsSecureString
$cle = [System.Net.NetworkCredential]::new("", $secure).Password
if ([string]::IsNullOrWhiteSpace($cle)) { Write-Host "Pas de clé, rien n'est envoyé." -ForegroundColor Red; exit 1 }

$client = [System.Net.Http.HttpClient]::new()
$client.DefaultRequestHeaders.Add("x-api-key", $cle)

function Lire-Operation([string]$id) {
    for ($i = 0; $i -lt 60; $i++) {
        Start-Sleep -Seconds 3
        $rep = $client.GetAsync("https://apis.roblox.com/assets/v1/operations/$id").Result
        $txt = $rep.Content.ReadAsStringAsync().Result
        if (-not $rep.IsSuccessStatusCode) { Write-Host "  lecture $id : $([int]$rep.StatusCode) $txt" -ForegroundColor Yellow; continue }
        $r = $txt | ConvertFrom-Json
        if ($r.done) {
            $mod = $r.response.moderationResult.moderationState
            if ($mod) { Write-Host "  modération : $mod" }
            return $r.response.assetId
        }
    }
    return $null
}

if (-not $opId) {
    $requete = @{
        assetType = "Model"
        displayName = "PROTO_Z3_Retouche"
        description = "Steal a Shop - BOX-001, caisses de la zone 3 (LAB)"
        creationContext = @{ creator = @{ groupId = $GroupId } }
    } | ConvertTo-Json -Depth 5 -Compress
    $form = [System.Net.Http.MultipartFormDataContent]::new()
    $form.Add([System.Net.Http.StringContent]::new($requete), "request")
    $contenu = [System.Net.Http.ByteArrayContent]::new([System.IO.File]::ReadAllBytes($Fichier))
    $contenu.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::new("model/gltf-binary")
    $form.Add($contenu, "fileContent", (Split-Path $Fichier -Leaf))
    $rep = $client.PostAsync("https://apis.roblox.com/assets/v1/assets", $form).Result
    $txt = $rep.Content.ReadAsStringAsync().Result
    if (-not $rep.IsSuccessStatusCode) {
        Write-Host "ERREUR : $([int]$rep.StatusCode) $txt" -ForegroundColor Red
        $client.Dispose()
        exit 1
    }
    $opId = (($txt | ConvertFrom-Json).path -split '/')[-1]
    Set-Content $Etat "Operation=$opId" -Encoding utf8
}

$assetId = Lire-Operation $opId
$client.Dispose()
if ($assetId) {
    Set-Content $Etat @("Operation=$opId", "AssetId=$assetId") -Encoding utf8
    Write-Host "OK : PROTO_Z3_Retouche -> $assetId (écrit dans $Etat). Dis « fait » à Claude." -ForegroundColor Green
} else {
    Write-Host "En attente ($opId) : relance la même commande dans quelques minutes, rien ne sera renvoyé." -ForegroundColor Yellow
}
