# OBJ-017 (12/12) : publie au nom du groupe RoundStone Studio (207192094), par l'API Open Cloud (Assets), le modèle de la boîte aux lettres
#   StealAShop-Art\Items\Env\ENV_Hub_Mailbox\ENV_Hub_Mailbox.glb  (type Model : 5 maillages Post, Body, Door, Accent, Flag).
# L'ID est noté dans ids_boite_aux_lettres.csv (à côté du GLB) et écrit dans tools\clement\obj017_boites_aux_lettres.luau (ligne MODEL_ID).
# Même façon de faire que publier_lampe_vigile.ps1 : la clé API (Assets API, lecture + écriture) est demandée au lancement, sans
# s'afficher ni s'enregistrer nulle part. C'est Clément qui lance, au nom du groupe, jamais sur un compte perso.
#
#   pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\publier_boite_aux_lettres.ps1" -VerifierSeulement
#   pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\publier_boite_aux_lettres.ps1" -Limite 1
#
# -VerifierSeulement : ne demande aucune clé et n'envoie rien. Contrôle le GLB (en-tête, 5 maillages aux bons noms, triangles sous le
#   budget de 1 500, tailles), le CSV et la ligne MODEL_ID du script de pose, puis dit ce que la vraie commande ferait.
# -Limite 1 : un seul fichier envoyé (il n'y en a qu'un ici ; l'option existe pour garder la même commande que les autres lots).
# Rejouable : un modèle déjà publié (ID dans le CSV) est sauté ; une opération restée en attente est seulement relue.
# Un asset publié est permanent : seul le Creator Dashboard peut l'archiver.
# Après : l'ID s'écrit seul dans le script de pose ; contrôler l'état de modération (« Approved ») dans la sortie, puis lancer
# le script de pose en DRY_RUN par l'exécutant Studio.
param(
    [string]$Dossier = "C:\Users\Charment\Documents\StealAShop-Art\Items\Env\ENV_Hub_Mailbox",
    [string]$Ranger = (Join-Path $PSScriptRoot "obj017_boites_aux_lettres.luau"),
    [string]$GroupId = "207192094",
    [int]$Limite = 0,
    [switch]$VerifierSeulement
)

$Nom = "ENV_Hub_Mailbox"
$Fichier = Join-Path $Dossier "$Nom.glb"
$Csv = Join-Path $Dossier "ids_boite_aux_lettres.csv"
$BudgetTriangles = 1500
$PiecesAttendues = @("Post", "Body", "Door", "Accent", "Flag")
if (-not (Test-Path $Fichier)) { Write-Host "GLB introuvable : $Fichier" -ForegroundColor Red; exit 1 }

function Controler-Glb([string]$chemin) {
    $ok = $true
    $octets = [System.IO.File]::ReadAllBytes($chemin)
    $magie = [System.Text.Encoding]::ASCII.GetString($octets, 0, 4)
    $version = [BitConverter]::ToUInt32($octets, 4)
    $longueur = [BitConverter]::ToUInt32($octets, 8)
    if ($magie -ne "glTF") { Write-Host "  KO en-tête : '$magie' au lieu de 'glTF'" -ForegroundColor Red; return $false }
    if ($longueur -ne $octets.Length) { Write-Host "  KO longueur annoncée $longueur, fichier $($octets.Length)" -ForegroundColor Red; $ok = $false }
    $tailleJson = [BitConverter]::ToUInt32($octets, 12)
    $json = [System.Text.Encoding]::UTF8.GetString($octets, 20, $tailleJson) | ConvertFrom-Json
    Write-Host "  GLB version $version, $($octets.Length) octets, $($json.meshes.Count) maillage(s)"
    $noms = @($json.meshes | ForEach-Object { $_.name })
    $total = 0
    foreach ($m in $json.meshes) {
        $tri = 0
        foreach ($p in $m.primitives) { $tri += [int]($json.accessors[$p.indices].count / 3) }
        $total += $tri
        Write-Host ("    {0,-8} {1,4} triangles" -f $m.name, $tri)
    }
    foreach ($attendu in $PiecesAttendues) {
        if ($noms -notcontains $attendu) { Write-Host "  KO pièce absente : $attendu" -ForegroundColor Red; $ok = $false }
    }
    if ($total -gt $BudgetTriangles) { Write-Host "  KO $total triangles (budget $BudgetTriangles)" -ForegroundColor Red; $ok = $false }
    else { Write-Host "  OK $total triangles (budget $BudgetTriangles)" -ForegroundColor Green }
    if ($json.images -or $json.textures) { Write-Host "  KO le GLB porte des images : ce modèle n'a pas de texture" -ForegroundColor Red; $ok = $false }
    return $ok
}

$ligne = $null
if (Test-Path $Csv) { $ligne = Import-Csv $Csv | Where-Object { $_.Nom -eq $Nom } | Select-Object -First 1 }
$ligneRanger = $null
if (Test-Path $Ranger) { $ligneRanger = Select-String -Path $Ranger -Pattern '^local MODEL_ID = (\d+)' | Select-Object -First 1 }

if ($VerifierSeulement) {
    Write-Host "Vérification seule : aucune clé demandée, rien n'est envoyé." -ForegroundColor Cyan
    Write-Host "Fichier : $Fichier"
    $glbOk = Controler-Glb $Fichier
    if ($ligne -and $ligne.AssetId) { Write-Host "CSV : déjà publié, ID $($ligne.AssetId)" -ForegroundColor Green }
    elseif ($ligne -and $ligne.Operation) { Write-Host "CSV : envoi fait, opération $($ligne.Operation) en attente (la vraie commande la relira)" -ForegroundColor Yellow }
    else { Write-Host "CSV : rien publié encore (la vraie commande enverra le GLB au groupe $GroupId)" }
    if ($ligneRanger) { Write-Host "Script de pose : $($ligneRanger.Line)  ($Ranger)" }
    else { Write-Host "Script de pose : ligne 'local MODEL_ID = ...' introuvable dans $Ranger" -ForegroundColor Red; $glbOk = $false }
    if ($glbOk) { Write-Host "Tout est prêt." -ForegroundColor Green; exit 0 } else { Write-Host "Un contrôle a échoué, ne pas publier." -ForegroundColor Red; exit 1 }
}

if (-not (Controler-Glb $Fichier)) { Write-Host "GLB non conforme, rien n'est envoyé." -ForegroundColor Red; exit 1 }
if ($ligne -and $ligne.AssetId) { Write-Host "Déjà publié : $($ligne.AssetId)" -ForegroundColor Green }

function Noter([string]$assetId, [string]$opId) {
    [pscustomobject]@{ Type = "Model"; Nom = $Nom; Fichier = (Split-Path $Fichier -Leaf); AssetId = $assetId; Operation = $opId } |
        Export-Csv $Csv -NoTypeInformation -Encoding utf8
    if ($assetId -and (Test-Path $Ranger)) {
        $txt = Get-Content $Ranger -Raw -Encoding utf8
        $txt = [regex]::Replace($txt, '(?m)^local MODEL_ID = \d+', "local MODEL_ID = $assetId")
        [IO.File]::WriteAllText($Ranger, $txt, [Text.UTF8Encoding]::new($false))
    }
}

if (-not ($ligne -and $ligne.AssetId)) {
    $secure = Read-Host "Clé API Open Cloud du groupe (Assets API : lecture + écriture)" -AsSecureString
    $cle = [System.Net.NetworkCredential]::new("", $secure).Password
    if ([string]::IsNullOrWhiteSpace($cle)) { Write-Host "Pas de clé, rien n'est envoyé." -ForegroundColor Red; exit 1 }
    $client = [System.Net.Http.HttpClient]::new()
    $client.DefaultRequestHeaders.Add("x-api-key", $cle)

    function Lire-Operation([string]$opId) {
        for ($i = 0; $i -lt 60; $i++) {
            Start-Sleep -Seconds 3
            $rep = $client.GetAsync("https://apis.roblox.com/assets/v1/operations/$opId").Result
            $txt = $rep.Content.ReadAsStringAsync().Result
            if (-not $rep.IsSuccessStatusCode) { Write-Host "  lecture $opId : $($rep.StatusCode) $txt" -ForegroundColor Yellow; continue }
            $r = $txt | ConvertFrom-Json
            if ($r.done) {
                $mod = $r.response.moderationResult.moderationState
                if ($mod) {
                    if ($mod -eq "Approved") { Write-Host "  modération : $mod" -ForegroundColor Green } else { Write-Host "  modération : $mod (attendu : Approved)" -ForegroundColor Red }
                }
                return $r.response.assetId
            }
        }
        return $null
    }

    if ($ligne -and $ligne.Operation) {
        $assetId = Lire-Operation $ligne.Operation
        if ($assetId) { Noter $assetId $ligne.Operation; Write-Host "OK $Nom -> $assetId" -ForegroundColor Green }
        else { Write-Host "toujours en attente ($($ligne.Operation)), relance plus tard" -ForegroundColor Yellow }
    } else {
        $requete = @{
            assetType = "Model"
            displayName = $Nom
            description = "Steal a Shop, boite aux lettres de feedback (OBJ-017)"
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
            Write-Host "ERREUR $Nom : $([int]$rep.StatusCode) $txt" -ForegroundColor Red
        } else {
            $opId = (($txt | ConvertFrom-Json).path -split '/')[-1]
            Noter "" $opId
            $assetId = Lire-Operation $opId
            if ($assetId) { Noter $assetId $opId; Write-Host "OK Model $Nom -> $assetId" -ForegroundColor Green }
            else { Write-Host "en attente ($opId), relance la même commande plus tard (rien ne sera renvoyé)" -ForegroundColor Yellow }
        }
    }
    $client.Dispose()
    $cle = $null
} elseif (Test-Path $Ranger) {
    Noter $ligne.AssetId $ligne.Operation
}
Write-Host "ID noté dans $Csv et dans $Ranger (MODEL_ID)"
