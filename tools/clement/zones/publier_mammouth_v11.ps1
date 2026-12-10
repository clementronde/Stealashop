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
# A la fin, quand les 20 pieces ont un ID, le script ecrit le portage a partir de zone4_14_mammouth_v11.template.luau :
#   magasins_v1\zone4_14_mammouth_v11.luau et tools\clement\zones\zone4_14_mammouth_v11.luau (meme contenu).
# A lancer par l'executant Studio, en Edit dans le DEV (DRY_RUN d'abord), apres zone4_13 (Rex) ; jamais zone4_08 ni zone4_09.
param(
    [string]$Racine = "C:\Users\Charment\Documents\StealAShop-Art\References\Map\Zones\Zone4_prehistoire\magasins_v1",
    [string]$GroupId = "207192094",
    [string]$Modele = (Join-Path $PSScriptRoot "zone4_14_mammouth_v11.template.luau"),
    [string]$SortieRepo = (Join-Path $PSScriptRoot "zone4_14_mammouth_v11.luau"),
    [string]$Suffixe = "_v11",
    [int]$Limite = 0,
    [switch]$VerifierSeulement
)

$Csv = Join-Path $Racine "ids_mammoth_v11.csv"
$Liste = Join-Path $Racine "pieces_magasins_z4.csv"
if (-not (Test-Path $Liste)) { Write-Host "Liste absente : $Liste" -ForegroundColor Red; exit 1 }
if (-not (Test-Path $Modele)) { Write-Host "Modele du portage absent : $Modele" -ForegroundColor Red; exit 1 }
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

function Ecrire-Portage {
    $inv = [Globalization.CultureInfo]::InvariantCulture
    $lignes = @()
    $sansId = 0
    foreach ($p in $pieces) {
        if (-not ($etat[$p.Nom] -and $etat[$p.Nom].AssetId)) { $sansId++; continue }
        $cast = if ($p.CastShadow -eq "true") { "true" } else { "false" }
        $cx = [double]::Parse(($p.Centre_X -replace ",", "."), $inv); $cy = [double]::Parse(($p.Centre_Y -replace ",", "."), $inv); $cz = [double]::Parse(($p.Centre_Z -replace ",", "."), $inv)
        $sx = [double]::Parse(($p.Taille_X -replace ",", "."), $inv); $sy = [double]::Parse(($p.Taille_Y -replace ",", "."), $inv); $sz = [double]::Parse(($p.Taille_Z -replace ",", "."), $inv)
        $c = "Vector3.new({0}, {1}, {2})" -f $cx.ToString("0.###", $inv), $cy.ToString("0.###", $inv), $cz.ToString("0.###", $inv)
        $s = "Vector3.new({0}, {1}, {2})" -f $sx.ToString("0.###", $inv), $sy.ToString("0.###", $inv), $sz.ToString("0.###", $inv)
        $lignes += "`t{ n = `"$($p.Nom)`", id = $($etat[$p.Nom].AssetId), c = $c, s = $s, col = `"$($p.Couleur)`", role = `"$($p.Role)`", ombre = $cast, tri = $($p.Triangles) },"
    }
    if ($sansId -gt 0) {
        Write-Host "$sansId piece(s) sans ID : le portage n'est PAS ecrit. Publie d'abord ($sansId a envoyer)." -ForegroundColor Yellow
        return
    }
    $luau = [IO.File]::ReadAllText($Modele)
    if (-not $luau.Contains("__LIGNES__")) { Write-Host "Le modele n'a pas de ligne __LIGNES__ : $Modele" -ForegroundColor Red; return }
    $luau = $luau.Replace("__LIGNES__", ($lignes -join "`n"))
    $sorties = @((Join-Path $Racine "zone4_14_mammouth_v11.luau"), $SortieRepo)
    foreach ($sortie in $sorties) { [IO.File]::WriteAllText($sortie, $luau, [Text.UTF8Encoding]::new($false)) }
    Write-Host "$($lignes.Count) pieces avec un ID : portage ecrit dans $($sorties -join ' et ') (a lancer en Edit dans le DEV, DRY_RUN d'abord, apres zone4_13 ; jamais zone4_08 ni zone4_09)." -ForegroundColor Green
}

if ($VerifierSeulement) {
    Write-Host "Verification seule : rien n'est envoye, aucune cle demandee." -ForegroundColor Cyan
    foreach ($f in $reste) { Write-Host ("  a envoyer : {0}{1}  ({2} Ko)" -f $f.Nom, $Suffixe, [math]::Round((Get-Item $f.Fichier).Length / 1KB)) }
    Ecrire-Portage
    exit 0
}
if ($reste.Count -eq 0) { Write-Host "Tout est deja publie. IDs dans $Csv" -ForegroundColor Green; Ecrire-Portage; exit 0 }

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
Write-Host "IDs notes dans $Csv"
Ecrire-Portage
