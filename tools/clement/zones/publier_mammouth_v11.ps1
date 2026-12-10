# Zone 4 prehistoire, MAMMOTH MART v11 (MAP-016, 10/12, valide par Clement : « seul le mammouth est bien ») : publie au nom du groupe RoundStone Studio (207192094),
# par l'API Open Cloud (Assets), les 20 maillages ENV_Z4_Mammoth_* : un GLB par couleur, type Model, geometrie seule (ni materiau ni texture), lus dans
# StealAShop-Art\References\Map\Zones\Zone4_prehistoire\magasins_v1\glb\ (liste : les lignes « Mammoth » de pieces_magasins_z4.csv ; les pieces Rex de ce
# dossier sont l'ancien Rex v11, remplace par le v17b : JAMAIS publiees ici, ni _CubeTemoin.glb, ni _Test_Defense.glb).
# Modele : publier_rex_v17b.ps1. Etat dans magasins_v1\ids_mammoth_v11.csv (JAMAIS ids_rex_v17b.csv ni ids_magasins_z4.csv : memes noms de pieces ou autre lot),
# nom d'asset ENV_Z4_Mammoth_<Partie>_v11 (le nom de la piece dans Studio reste ENV_Z4_Mammoth_<Partie>), pas de textures.
# La cle API (Assets API, lecture + ecriture) est demandee au lancement, sans s'afficher ni s'enregistrer nulle part.
#
#   Voir ce qui serait envoye, sans cle :  pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\zones\publier_mammouth_v11.ps1" -VerifierSeulement
#   Essai sur un seul fichier :           pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\zones\publier_mammouth_v11.ps1" -Limite 1
#   Tout publier :                        pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\zones\publier_mammouth_v11.ps1"
#
# Rejouable : une piece deja publiee (ID dans le CSV) est sautee ; une operation restee en attente est seulement relue, jamais renvoyee (pas de doublon).
# Le CSV garde l'empreinte SHA-256 de chaque GLB envoye : si un GLB change apres la publication, le script le signale (il ne renvoie rien tout seul).
# Un asset publie est permanent : seul le Creator Dashboard peut l'archiver.
# Le script s'arrete au CSV d'ID : le script de portage (zone4_14, etape 2) n'est pas ecrit ici.
param(
    [string]$Racine = "C:\Users\Charment\Documents\StealAShop-Art\References\Map\Zones\Zone4_prehistoire\magasins_v1",
    [string]$GroupId = "207192094",
    [string]$Suffixe = "_v11",
    [int]$Limite = 0,
    [switch]$VerifierSeulement
)

$Csv = Join-Path $Racine "ids_mammoth_v11.csv"
$Liste = Join-Path $Racine "pieces_magasins_z4.csv"
if (-not (Test-Path $Liste)) { Write-Host "Liste absente : $Liste" -ForegroundColor Red; exit 1 }
$pieces = @(Import-Csv $Liste -Delimiter ";" -Encoding utf8 | Where-Object { $_.Magasin -eq "Mammoth" })
$fichiers = @()
$manque = @()
foreach ($p in $pieces) {
    $f = Join-Path $Racine ("glb\" + $p.Fichier)
    if (-not (Test-Path $f)) { $manque += $p.Fichier; continue }
    $fichiers += [pscustomobject]@{ Type = "Model"; Nom = $p.Nom; Fichier = $f; Mime = "model/gltf-binary"; Sha = (Get-FileHash $f -Algorithm SHA256).Hash }
}
if ($manque.Count -gt 0) { Write-Host "GLB absents : $($manque -join ', ')" -ForegroundColor Red; exit 1 }
if ($fichiers.Count -ne 20) { Write-Host "20 pieces attendues pour le Mammouth v11, $($fichiers.Count) trouvees dans $Liste" -ForegroundColor Red; exit 1 }
if (-not ($fichiers | Where-Object { $_.Nom -eq "ENV_Z4_Mammoth_CoqueInterieur" })) { Write-Host "ENV_Z4_Mammoth_CoqueInterieur absente de la liste" -ForegroundColor Red; exit 1 }
if ($fichiers | Where-Object { $_.Nom -notlike "ENV_Z4_Mammoth_*" }) { Write-Host "Une piece n'est pas ENV_Z4_Mammoth_* : arret" -ForegroundColor Red; exit 1 }

$etat = @{}
if (Test-Path $Csv) { Import-Csv $Csv | ForEach-Object { $etat[$_.Nom] = $_ } }
$reste = @($fichiers | Where-Object { -not ($etat[$_.Nom] -and $etat[$_.Nom].AssetId) })
$ko = [math]::Round((($fichiers | ForEach-Object { (Get-Item $_.Fichier).Length } | Measure-Object -Sum).Sum) / 1KB)
Write-Host "$($fichiers.Count) maillages Mammouth v11 ($ko Ko), $($reste.Count) a publier ou a relire ($($fichiers.Count - $reste.Count) deja publies : jamais renvoyes). Groupe $GroupId. Etat : $Csv"
foreach ($f in $fichiers) {
    $l = $etat[$f.Nom]
    if ($l -and $l.AssetId -and $l.Sha256 -and $l.Sha256 -ne $f.Sha) {
        Write-Host "ATTENTION : $($f.Nom) a change depuis sa publication (empreinte differente) ; l'ID du CSV correspond a l'ancien fichier, rien n'est renvoye." -ForegroundColor Yellow
    }
}

if ($VerifierSeulement) {
    Write-Host "Verification seule : rien n'est envoye, aucune cle demandee." -ForegroundColor Cyan
    foreach ($f in $reste) { Write-Host ("  a envoyer : {0}{1}  ({2} Ko)" -f $f.Nom, $Suffixe, [math]::Round((Get-Item $f.Fichier).Length / 1KB)) }
    exit 0
}
if ($reste.Count -eq 0) { Write-Host "Tout est deja publie. IDs dans $Csv" -ForegroundColor Green; exit 0 }

$secure = Read-Host "Cle API Open Cloud du groupe (Assets API : lecture + ecriture)" -AsSecureString
$cle = [System.Net.NetworkCredential]::new("", $secure).Password
if ([string]::IsNullOrWhiteSpace($cle)) { Write-Host "Pas de cle, rien n'est envoye." -ForegroundColor Red; exit 1 }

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
            if ($mod) { Write-Host "  moderation : $mod" }
            return $r.response.assetId
        }
    }
    return $null
}

function Noter($f, [string]$assetId, [string]$opId) {
    $etat[$f.Nom] = [pscustomobject]@{ Type = $f.Type; Nom = $f.Nom; Fichier = (Split-Path $f.Fichier -Leaf); AssetId = $assetId; Operation = $opId; Sha256 = $f.Sha }
    $etat.Values | Sort-Object Type, Nom | Export-Csv $Csv -NoTypeInformation -Encoding utf8
}

$envoyes = 0
foreach ($f in $reste) {
    if ($Limite -gt 0 -and $envoyes -ge $Limite) { break }
    $ligne = $etat[$f.Nom]
    if ($ligne -and $ligne.Operation) {
        $assetId = Lire-Operation $ligne.Operation
        if ($assetId) { Noter $f $assetId $ligne.Operation; Write-Host "OK $($f.Nom) -> $assetId" -ForegroundColor Green }
        else { Write-Host "toujours en attente : $($f.Nom) ($($ligne.Operation)), relance le script plus tard" -ForegroundColor Yellow }
        continue
    }
    $requete = @{
        assetType = $f.Type
        displayName = ($f.Nom + $Suffixe)
        description = "Steal a Shop"
        creationContext = @{ creator = @{ groupId = $GroupId } }
    } | ConvertTo-Json -Depth 5 -Compress
    $form = [System.Net.Http.MultipartFormDataContent]::new()
    $form.Add([System.Net.Http.StringContent]::new($requete), "request")
    $contenu = [System.Net.Http.ByteArrayContent]::new([System.IO.File]::ReadAllBytes($f.Fichier))
    $contenu.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::new($f.Mime)
    $form.Add($contenu, "fileContent", (Split-Path $f.Fichier -Leaf))
    $rep = $client.PostAsync("https://apis.roblox.com/assets/v1/assets", $form).Result
    $txt = $rep.Content.ReadAsStringAsync().Result
    $envoyes++
    if (-not $rep.IsSuccessStatusCode) {
        Write-Host "ERREUR $($f.Nom) : $([int]$rep.StatusCode) $txt" -ForegroundColor Red
        Write-Host "Arret : rien d'autre n'est envoye. Le CSV garde ce qui est deja publie." -ForegroundColor Red
        break
    }
    $opId = (($txt | ConvertFrom-Json).path -split '/')[-1]
    Noter $f "" $opId
    $assetId = Lire-Operation $opId
    if ($assetId) { Noter $f $assetId $opId; Write-Host "OK $($f.Type) $($f.Nom) -> $assetId" -ForegroundColor Green }
    else { Write-Host "en attente : $($f.Nom) ($opId), relance la meme commande plus tard (rien ne sera renvoye)" -ForegroundColor Yellow }
}
$client.Dispose()
$cle = $null
$sans = @($fichiers | Where-Object { -not ($etat[$_.Nom] -and $etat[$_.Nom].AssetId) }).Count
Write-Host "IDs notes dans $Csv ($($fichiers.Count - $sans) sur $($fichiers.Count) avec un ID)."
if ($sans -eq 0) { Write-Host "Les 20 pieces ont un ID : le script de portage du Mammouth (etape 2) peut etre ecrit." -ForegroundColor Green }
