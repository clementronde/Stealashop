# Colis par zone (BOX-001, 11/12) : publie les 20 GLB de StealAShop-Art/Boxes/Zones/3D/Meshy_lot1/GLB (BOX_Z<n>_<Rareté>.glb)
# au nom du groupe RoundStone Studio (207192094), par l'API Open Cloud (Assets), un asset de type Model par colis.
# La clé API (Assets API : lecture + écriture) est demandée au lancement, sans s'afficher ni s'enregistrer nulle part.
# C'est Clément qui lance la commande et tape la clé.
#
#   Essai à blanc (rien n'est envoyé)  : pwsh -File tools\clement\publier_caisses_zones.ps1 -Simulation
#   Premier envoi, un seul colis        : pwsh -File tools\clement\publier_caisses_zones.ps1 -Limite 1
#   Une zone                            : pwsh -File tools\clement\publier_caisses_zones.ps1 -Seulement BOX_Z3_Common,BOX_Z3_Uncommon,BOX_Z3_Rare
#   Tout le reste                       : pwsh -File tools\clement\publier_caisses_zones.ps1
#   Refaire un colis déjà publié        : pwsh -File tools\clement\publier_caisses_zones.ps1 -Seulement BOX_Z2_Uncommon -Refaire BOX_Z2_Uncommon
#                                         (nouvel asset, nouvel ID : remplace l'ancien dans le CSV et dans le bloc IDS du script de pose ;
#                                          -Refaire * pour tout refaire)
#
# Rejouable : un colis déjà « Approved » dans le CSV n'est pas renvoyé ; une opération restée en attente est seulement relue.
# Après : le CSV (ids_caisses_zones.csv, à côté des GLB) doit être « Approved » partout ; le script écrit aussi les ID dans
# tools/clement/assembler_caisses_zones.luau entre IDS_ZONES_DEBUT et IDS_ZONES_FIN. Un asset publié est permanent
# (seul le Creator Dashboard peut l'archiver).
param(
    [string]$Dossier = "C:\Users\Charment\Documents\StealAShop-Art\Boxes\Zones\3D\Meshy_lot1\GLB",
    [string]$GroupId = "207192094",
    [string[]]$Seulement = @(),
    [string[]]$Sauf = @(),
    [int]$Limite = 0,
    [string[]]$Refaire = @(),
    [switch]$Simulation
)

Add-Type -AssemblyName System.Net.Http
# pwsh -File passe « A,B » en une seule chaîne : on la découpe
$Seulement = @($Seulement | ForEach-Object { $_ -split "," } | Where-Object { $_ })
$Sauf = @($Sauf | ForEach-Object { $_ -split "," } | Where-Object { $_ })
$Refaire = @($Refaire | ForEach-Object { $_ -split "," } | Where-Object { $_ })
function A-Refaire([string]$n) { return ($Refaire -contains $n) -or ($Refaire -contains "*") }
$Csv = Join-Path $Dossier "ids_caisses_zones.csv"
$Pose = Join-Path $PSScriptRoot "assembler_caisses_zones.luau"
if (-not (Test-Path $Dossier)) { Write-Host "Dossier introuvable : $Dossier" -ForegroundColor Red; exit 1 }

# Manifeste : tous les GLB BOX_Z<n>_<Rareté>.glb
$fichiers = Get-ChildItem $Dossier -Filter "BOX_Z*.glb" | Sort-Object Name
$etat = @{}
if (Test-Path $Csv) {
    foreach ($l in (Import-Csv $Csv)) { $etat[$l.Nom] = $l }
}

$liste = @()
foreach ($f in $fichiers) {
    $nom = [IO.Path]::GetFileNameWithoutExtension($f.Name)
    if ($Seulement.Count -gt 0 -and ($Seulement -notcontains $nom)) { continue }
    if ($Sauf -contains $nom) { continue }
    $deja = $etat.ContainsKey($nom) -and $etat[$nom].AssetId -and ($etat[$nom].Moderation -eq "MODERATION_STATE_APPROVED" -or $etat[$nom].Moderation -eq "Approved")
    if ($deja -and -not (A-Refaire $nom)) { continue }
    $liste += [pscustomobject]@{ Nom = $nom; Fichier = $f.FullName; Taille = $f.Length }
}
if ($Limite -gt 0) { $liste = $liste | Select-Object -First $Limite }

Write-Host "Colis à envoyer : $($liste.Count)" -ForegroundColor Cyan
foreach ($c in $liste) { Write-Host ("  {0}  ({1:N0} Ko)" -f $c.Nom, ($c.Taille / 1KB)) }
if ($Simulation) { Write-Host "Simulation : rien n'est envoyé." -ForegroundColor Yellow; exit 0 }
if ($liste.Count -eq 0) { Write-Host "Rien à faire." -ForegroundColor Green }

function Enregistrer-Csv {
    $lignes = $etat.Values | Sort-Object Nom | Select-Object Nom, Operation, AssetId, Moderation, Ancien
    $lignes | Export-Csv $Csv -NoTypeInformation -Encoding utf8
}

function Ecrire-Ids {
    if (-not (Test-Path $Pose)) { return }
    $ids = $etat.Values | Where-Object { $_.AssetId -or $_.Ancien } | Sort-Object Nom | ForEach-Object { $id = if ($_.AssetId) { $_.AssetId } else { $_.Ancien }; "`t$($_.Nom) = $id," }
    $txt = Get-Content $Pose -Raw
    $nouveau = "-- IDS_ZONES_DEBUT`r`nlocal IDS = {`r`n" + ($ids -join "`r`n") + "`r`n}`r`n-- IDS_ZONES_FIN"
    $txt = [regex]::Replace($txt, "-- IDS_ZONES_DEBUT.*?-- IDS_ZONES_FIN", { param($m) $nouveau }, [System.Text.RegularExpressions.RegexOptions]::Singleline)
    Set-Content $Pose $txt -Encoding utf8 -NoNewline
}

if ($liste.Count -gt 0) {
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
            if ($r.done) { return $r.response }
        }
        return $null
    }

    foreach ($c in $liste) {
        $op = ""
        if ($etat.ContainsKey($c.Nom) -and $etat[$c.Nom].Operation -and -not $etat[$c.Nom].AssetId) { $op = $etat[$c.Nom].Operation }
        if (-not $op) {
            $requete = @{
                assetType = "Model"
                displayName = $c.Nom
                description = "Steal a Shop - colis par zone ($($c.Nom))"
                creationContext = @{ creator = @{ groupId = $GroupId } }
            } | ConvertTo-Json -Depth 5 -Compress
            $form = [System.Net.Http.MultipartFormDataContent]::new()
            $form.Add([System.Net.Http.StringContent]::new($requete), "request")
            $contenu = [System.Net.Http.ByteArrayContent]::new([System.IO.File]::ReadAllBytes($c.Fichier))
            $contenu.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::new("model/gltf-binary")
            $form.Add($contenu, "fileContent", (Split-Path $c.Fichier -Leaf))
            $rep = $client.PostAsync("https://apis.roblox.com/assets/v1/assets", $form).Result
            $txt = $rep.Content.ReadAsStringAsync().Result
            if (-not $rep.IsSuccessStatusCode) {
                Write-Host "ERREUR $($c.Nom) : $([int]$rep.StatusCode) $txt" -ForegroundColor Red
                continue
            }
            $op = (($txt | ConvertFrom-Json).path -split '/')[-1]
            $ancien = if ($etat.ContainsKey($c.Nom)) { if ($etat[$c.Nom].AssetId) { "$($etat[$c.Nom].AssetId)" } else { "$($etat[$c.Nom].Ancien)" } } else { "" }
            $etat[$c.Nom] = [pscustomobject]@{ Nom = $c.Nom; Operation = $op; AssetId = ""; Moderation = ""; Ancien = $ancien }
            Enregistrer-Csv
        }
        $r = Lire-Operation $op
        if ($r -and $r.assetId) {
            $mod = $r.moderationResult.moderationState
            $etat[$c.Nom] = [pscustomobject]@{ Nom = $c.Nom; Operation = $op; AssetId = "$($r.assetId)"; Moderation = "$mod"; Ancien = "" }
            Enregistrer-Csv
            Write-Host "OK : $($c.Nom) -> $($r.assetId) ($mod)" -ForegroundColor Green
        } else {
            Write-Host "En attente : $($c.Nom) ($op), relance la même commande plus tard." -ForegroundColor Yellow
        }
    }
    $client.Dispose()
    Ecrire-Ids
}

$tous = $fichiers | ForEach-Object { [IO.Path]::GetFileNameWithoutExtension($_.Name) }
$ok = @($tous | Where-Object { $etat.ContainsKey($_) -and $etat[$_].AssetId -and ($etat[$_].Moderation -match "APPROVED|Approved") })
Write-Host "Approuvés : $($ok.Count) sur $($tous.Count). CSV : $Csv" -ForegroundColor Cyan
if ($ok.Count -lt $tous.Count) { Write-Host "Les autres : relancer plus tard, ou lire le CSV." -ForegroundColor Yellow }
