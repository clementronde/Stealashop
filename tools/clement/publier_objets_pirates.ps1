# Objets pirates de la zone 2 (OBJ-006, 07/12) : publie au nom du groupe RoundStone Studio (207192094), par l'API Open Cloud
# (Assets), le paquet StealAShop-Art\Items\Z2_Pirates\Publication\ :
#   - Modeles\ITM_Z2_<Objet>.fbx   type Model (squelette Base > Body > Top au repos, un FBX par objet, comme le chemin v3)
#                                  ou, avec -Format glb, ITM_Z2_<Objet>.glb (secours : chemin v5.2) ;
#   - Cartes\pir_Z2_<Objet>_color|metallic|roughness.png   type Decal (le « mélange » ; le Kraken n'a que la couleur) ;
#   - Animations\ITM_Z2_<Objet>_Boucle.rbxmx   type Animation (idle de 72 images à 30 i/s, pose du haut = nom du MeshPart).
# Chaque ID est noté dans Publication\ids_pirates.csv. La clé API (Assets API, lecture + écriture) est demandée au lancement,
# sans s'afficher ni s'enregistrer nulle part. Aucune clé n'est écrite dans ce fichier.
#
# -Limite N = N OBJETS (chacun : le modèle, ses cartes, son animation), pas N fichiers.
#   Essai (un seul objet) :   pwsh -File tools\clement\publier_objets_pirates.ps1 -Objets TonneauDeRhum -Limite 1
#   Les 11 objets :           pwsh -File tools\clement\publier_objets_pirates.ps1
#   Secours si le FBX perd les os, le même objet par le GLB :
#                             pwsh -File tools\clement\publier_objets_pirates.ps1 -Objets TonneauDeRhum -Limite 1 -Format glb
# Rejouable : un fichier déjà publié (ID dans le CSV) est sauté ; une opération restée en attente est seulement relue, jamais
# renvoyée (pas de doublon). Un asset publié est permanent : seul le Creator Dashboard peut l'archiver.
# À la fin (et même sans rien à envoyer), le script écrit Publication\assembler_pirates_pret.luau : le fichier
# tools\clement\objets_pirates_assembler.luau avec la table des ID collée entre ses deux marqueurs. C'est ce fichier-là que
# l'exécutant Studio lance en Edit dans le DEV. Le perroquet : quand Final\PerroquetPirate existe, relancer
# preparer_paquet.py (Blender), puis cette commande : seuls les fichiers neufs partent.
param(
    [string[]]$Objets = @(),
    [ValidateSet("fbx", "glb")][string]$Format = "fbx",
    [string]$Racine = "C:\Users\Charment\Documents\StealAShop-Art\Items\Z2_Pirates\Publication",
    [string]$GroupId = "207192094",
    [int]$Limite = 0
)

$Csv = Join-Path $Racine "ids_pirates.csv"
$Manifeste = Join-Path $Racine "manifeste_pirates.csv"
if (-not (Test-Path $Manifeste)) { Write-Host "Pas de manifeste : lancer d'abord preparer_paquet.py (Blender). $Manifeste" -ForegroundColor Red; exit 1 }
$manif = @(Import-Csv $Manifeste)
if ($Objets.Count -gt 0) { $manif = @($manif | Where-Object { $Objets -contains $_.Objet }) }
if ($manif.Count -eq 0) { Write-Host "Aucun objet trouvé dans le manifeste pour : $($Objets -join ', ')" -ForegroundColor Red; exit 1 }

$suffixe = if ($Format -eq "glb") { "_glb" } else { "" }
$mimeModele = if ($Format -eq "glb") { "model/gltf-binary" } else { "model/fbx" }

# la liste des fichiers d'un objet : modèle, cartes, animation
function Fichiers-Objet($o) {
    $n = "ITM_Z2_$($o.Objet)"
    $l = @()
    $l += [pscustomobject]@{ Objet = $o.Objet; Type = "Model"; Nom = "$n$suffixe"; Fichier = (Join-Path $Racine "Modeles\$n.$Format"); Mime = $mimeModele }
    foreach ($c in ($o.Cartes -split '\+')) {
        $l += [pscustomobject]@{ Objet = $o.Objet; Type = "Decal"; Nom = "pir_Z2_$($o.Objet)_$c"; Fichier = (Join-Path $Racine "Cartes\pir_Z2_$($o.Objet)_$c.png"); Mime = "image/png" }
    }
    $l += [pscustomobject]@{ Objet = $o.Objet; Type = "Animation"; Nom = "${n}_Boucle"; Fichier = (Join-Path $Racine "Animations\${n}_Boucle.rbxmx"); Mime = "model/x-rbxm" }
    return $l
}

$etat = @{}
if (Test-Path $Csv) { Import-Csv $Csv | ForEach-Object { $etat[$_.Nom] = $_ } }
$tous = @()
foreach ($o in $manif) { $tous += Fichiers-Objet $o }
$absents = @($tous | Where-Object { -not (Test-Path $_.Fichier) })
if ($absents.Count -gt 0) {
    Write-Host "Fichiers absents (relancer preparer_paquet.py) :" -ForegroundColor Red
    $absents | ForEach-Object { Write-Host "  $($_.Fichier)" -ForegroundColor Red }
    exit 1
}
function Est-Fait($f) { return ($etat[$f.Nom] -and $etat[$f.Nom].AssetId) }
$aFaire = @($manif | Where-Object { $o = $_; @(Fichiers-Objet $o | Where-Object { -not (Est-Fait $_) }).Count -gt 0 })
$retenus = if ($Limite -gt 0) { @($aFaire | Select-Object -First $Limite) } else { $aFaire }
Write-Host "$($manif.Count) objets, $($aFaire.Count) pas complets, $($retenus.Count) retenus pour cet envoi (format $Format)."

function Ecrire-Assemblage {
    $etat2 = @{}
    if (Test-Path $Csv) { Import-Csv $Csv | ForEach-Object { $etat2[$_.Nom] = $_ } }
    $modele = Join-Path $PSScriptRoot "objets_pirates_assembler.luau"
    if (-not (Test-Path $modele)) { Write-Host "Modèle d'assemblage absent : $modele" -ForegroundColor Red; return }
    $lignes = @()
    foreach ($o in (Import-Csv $Manifeste)) {
        $n = "ITM_Z2_$($o.Objet)"
        $id = { param($nom) if ($etat2[$nom] -and $etat2[$nom].AssetId) { $etat2[$nom].AssetId } else { "0" } }
        $fbx = & $id $n
        $glb = & $id "${n}_glb"
        $anim = & $id "${n}_Boucle"
        $col = & $id "pir_Z2_$($o.Objet)_color"
        $met = & $id "pir_Z2_$($o.Objet)_metallic"
        $rug = & $id "pir_Z2_$($o.Objet)_roughness"
        if (($fbx -eq "0" -and $glb -eq "0") -or $anim -eq "0" -or $col -eq "0") { continue }
        $lignes += "`t[`"$($o.ItemId)`"] = { model = $fbx, modelGlb = $glb, color = $col, metal = $met, rough = $rug, anim = $anim, taille = $($o.Taille) },"
    }
    $texte = Get-Content $modele -Raw -Encoding utf8
    $d = $texte.IndexOf("-- IDS_PIRATES_DEBUT"); $f = $texte.IndexOf("-- IDS_PIRATES_FIN")
    if ($d -lt 0 -or $f -lt $d) { Write-Host "Marqueurs IDS_PIRATES absents de $modele" -ForegroundColor Red; return }
    $f2 = $texte.IndexOf("`n", $f); if ($f2 -lt 0) { $f2 = $texte.Length }
    $bloc = "-- IDS_PIRATES_DEBUT (écrit par publier_objets_pirates.ps1, $(Get-Date -Format 'yyyy-MM-dd HH:mm'))`n" + ($lignes -join "`n") + "`n-- IDS_PIRATES_FIN"
    $sortie = Join-Path $Racine "assembler_pirates_pret.luau"
    [IO.File]::WriteAllText($sortie, $texte.Substring(0, $d) + $bloc + $texte.Substring($f2), [Text.UTF8Encoding]::new($false))
    Write-Host "$($lignes.Count) objets complets dans $sortie (à lancer en Edit dans Studio DEV par l'exécutant)." -ForegroundColor Green
}

if ($retenus.Count -eq 0) { Write-Host "Rien à publier pour cette sélection. IDs dans $Csv" -ForegroundColor Green; Ecrire-Assemblage; exit 0 }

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
            if ($mod) { Write-Host "  modération : $mod" }
            return [pscustomobject]@{ AssetId = $r.response.assetId; Moderation = $mod }
        }
    }
    return $null
}

function Noter($f, [string]$assetId, [string]$opId, [string]$mod) {
    $etat[$f.Nom] = [pscustomobject]@{ Type = $f.Type; Nom = $f.Nom; Fichier = (Split-Path $f.Fichier -Leaf); AssetId = $assetId; Operation = $opId; Moderation = $mod }
    $etat.Values | Sort-Object Type, Nom | Export-Csv $Csv -NoTypeInformation -Encoding utf8
}

$stop = $false
foreach ($o in $retenus) {
    if ($stop) { break }
    foreach ($f in (Fichiers-Objet $o)) {
        if (Est-Fait $f) { continue }
        $ligne = $etat[$f.Nom]
        if ($ligne -and $ligne.Operation) {
            $r = Lire-Operation $ligne.Operation
            if ($r -and $r.AssetId) { Noter $f $r.AssetId $ligne.Operation $r.Moderation; Write-Host "OK $($f.Nom) -> $($r.AssetId)" -ForegroundColor Green }
            else { Write-Host "toujours en attente : $($f.Nom) ($($ligne.Operation)), relance la commande plus tard" -ForegroundColor Yellow }
            continue
        }
        $requete = @{
            assetType = $f.Type
            displayName = $f.Nom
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
        if (-not $rep.IsSuccessStatusCode) {
            Write-Host "ERREUR $($f.Nom) : $([int]$rep.StatusCode) $txt" -ForegroundColor Red
            Write-Host "Arrêt : rien d'autre n'est envoyé. Le CSV garde ce qui est déjà publié." -ForegroundColor Red
            $stop = $true
            break
        }
        $opId = (($txt | ConvertFrom-Json).path -split '/')[-1]
        Noter $f "" $opId ""
        $r = Lire-Operation $opId
        if ($r -and $r.AssetId) { Noter $f $r.AssetId $opId $r.Moderation; Write-Host "OK $($f.Type) $($f.Nom) -> $($r.AssetId)" -ForegroundColor Green }
        else { Write-Host "en attente : $($f.Nom) ($opId), relance la même commande plus tard (rien ne sera renvoyé)" -ForegroundColor Yellow }
    }
}
$client.Dispose()
$cle = $null
Write-Host "IDs notés dans $Csv"
Ecrire-Assemblage
