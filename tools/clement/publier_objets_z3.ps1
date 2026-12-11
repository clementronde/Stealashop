# Objets de la zone 3 (Noël) (OBJ-015, 10/12) : publie au nom du groupe RoundStone Studio (207192094), par l'API Open Cloud
# (Assets), le paquet StealAShop-Art\Items\Z3_Noel\Publication\ et les icônes de Z3_Noel\Icones\ICON\ :
#   - Modeles\ITM_Z3_<Objet>.fbx   type Model (squelette Base > Body > Top au repos, un FBX par objet, comme les pirates)
#                                  ou, avec -Format glb, ITM_Z3_<Objet>.glb (secours : chemin v5.2) ;
#   - Cartes\noel_Z3_<Objet>_color|metallic|roughness.png   type Decal (le « mélange » : couleur + métal + rugosité, sans normales) ;
#   - Animations\ITM_Z3_<Objet>_Boucle.rbxmx   type Animation, SEULEMENT pour SapinDecore, RenneDore, FloconDeCristal et
#                                  TraineauDuPereNoel (colonne Boucle du manifeste) ; les 8 autres n'ont pas de fichier d'animation ;
#   - Icones\ICON\ICON_Z3_<Objet>.png   type Decal, nom ICON_Z3_<Objet> (si le fichier n'existe pas, l'objet part sans icône :
#                                  une icône faite plus tard : relancer la commande).
# Chaque ID est noté dans Publication\ids_Z3.csv. La clé API (Assets API, lecture + écriture) est demandée au lancement,
# sans s'afficher ni s'enregistrer nulle part. Aucune clé n'est écrite dans ce fichier. Copie adaptée de publier_objets_pirates.ps1
# (non modifié) : même appel API, mêmes types, même CSV.
#
# QUELS OBJETS PARTENT
#   Par défaut : ceux dont la colonne Statut du manifeste vaut « pret » (les 12 objets de Noël).
#   -Seulement A,B   uniquement ces objets (même un « a_refaire »). -Sauf A,B   tout sauf ceux-là.
#   -Limite N        N OBJETS (chacun : modèle, cartes, boucle éventuelle, icône), pas N fichiers. À utiliser pour un nouveau lot.
#   -Simulation      liste ce qui partirait, ne demande pas la clé, n'envoie rien.
#   -SansIcones      ne publie que les modèles, cartes et boucles.
#   -Refaire A       l'objet A a été régénéré : ses anciennes lignes (modèle, cartes, boucle ; PAS l'icône) vont dans
#                    ids_Z3_archive.csv, puis ses fichiers neufs partent. Les assets déjà publiés restent sur Roblox (permanent,
#                    seul le Creator Dashboard peut les archiver) ; ils ne sont simplement plus référencés.
#
# COMMANDES (pwsh -File, depuis n'importe quel dossier)
#   0. Essai à blanc :
#        pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\publier_objets_z3.ps1" -Simulation
#   1. Un seul objet d'abord (modèle + 3 cartes + icône, et la boucle si l'objet en a une) :
#        pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\publier_objets_z3.ps1" -Seulement BouleDeNoel -Limite 1
#   2. Les 11 autres (le script saute ce qui est déjà publié) :
#        pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\publier_objets_z3.ps1"
#   3. Un objet refait plus tard (son dossier Final\<Objet> refait, puis preparer_paquet_Z3.py par Blender) :
#        pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\publier_objets_z3.ps1" -Seulement <Objet> -Refaire <Objet>
#   4. Un MODELE refait seul (cartes, boucle et icône déjà publiées, gardées telles quelles) : ajouter -ModeleSeul à la commande 3 :
#        pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\publier_objets_z3.ps1" -Seulement <Objet> -Refaire <Objet> -ModeleSeul
#      Seule la ligne ITM_Z3_<Objet> (et _glb) va dans l'archive ; seul le FBX repart ; le nouvel ID est écrit dans ids_Z3.csv
#      et dans assembler_z3_pret.luau (les autres ID sont relus du CSV, inchangés).
#   Secours si le FBX perd les os, le même objet par le GLB : ... -Seulement BouleDeNoel -Limite 1 -Format glb
# Rejouable : un fichier déjà publié (ID dans le CSV) est sauté ; une opération restée en attente est seulement relue, jamais
# renvoyée (pas de doublon).
# À la fin (et même sans rien à envoyer), le script écrit deux fichiers pour l'exécutant Studio :
#   Publication\assembler_z3_pret.luau     tools\clement\assembler_objets_z3.luau avec la table des ID collée entre ses marqueurs
#   Publication\icons_z3_decals_pret.luau  tools\clement\icons_z3_decals.luau avec la table des Decals d'icônes
# et contrôle que chaque ligne du CSV est « Approved » (sinon il le dit en rouge).
param(
    [string[]]$Seulement = @(),
    [string[]]$Sauf = @(),
    [string[]]$Refaire = @(),
    [ValidateSet("fbx", "glb")][string]$Format = "fbx",
    [string]$Racine = "C:\Users\Charment\Documents\StealAShop-Art\Items\Z3_Noel\Publication",
    [string]$DossierIcones = "C:\Users\Charment\Documents\StealAShop-Art\Items\Z3_Noel\Icones\ICON",
    [string]$GroupId = "207192094",
    [int]$Limite = 0,
    [switch]$SansIcones,
    [switch]$ModeleSeul,
    [switch]$Simulation
)

$Csv = Join-Path $Racine "ids_Z3.csv"
$CsvArchive = Join-Path $Racine "ids_Z3_archive.csv"
$Manifeste = Join-Path $Racine "manifeste_Z3.csv"
if (-not (Test-Path $Manifeste)) { Write-Host "Pas de manifeste : lancer d'abord preparer_paquet_Z3.py (Blender). $Manifeste" -ForegroundColor Red; exit 1 }
$tousManif = @(Import-Csv $Manifeste)

# sélection : -Seulement (et -Refaire) > Statut « pret » ; -Sauf retire
$manif = $tousManif
if ($Seulement.Count -gt 0 -or $Refaire.Count -gt 0) {
    $voulus = @($Seulement) + @($Refaire)
    $manif = @($tousManif | Where-Object { $voulus -contains $_.Objet })
    $inconnus = @($voulus | Where-Object { $o = $_; -not ($tousManif | Where-Object { $_.Objet -eq $o }) })
    if ($inconnus.Count -gt 0) { Write-Host "Objets inconnus du manifeste : $($inconnus -join ', ')" -ForegroundColor Red; exit 1 }
} else {
    $manif = @($tousManif | Where-Object { $_.Statut -eq "pret" })
}
if ($Sauf.Count -gt 0) { $manif = @($manif | Where-Object { $Sauf -notcontains $_.Objet }) }
if ($manif.Count -eq 0) { Write-Host "Aucun objet retenu (manifeste : $($tousManif.Count), statuts a_refaire sautés sauf -Seulement)." -ForegroundColor Red; exit 1 }

$suffixe = if ($Format -eq "glb") { "_glb" } else { "" }
$mimeModele = if ($Format -eq "glb") { "model/gltf-binary" } else { "model/fbx" }

$script:avertis = @{}
# la liste des fichiers d'un objet : modèle, cartes, boucle (si l'objet en a une), icône (si le fichier existe)
function Fichiers-Objet($o) {
    $n = "ITM_Z3_$($o.Objet)"
    $l = @()
    $l += [pscustomobject]@{ Objet = $o.Objet; Type = "Model"; Nom = "$n$suffixe"; Fichier = (Join-Path $Racine "Modeles\$n.$Format"); Mime = $mimeModele; Facultatif = $false }
    if ($ModeleSeul) { return $l }
    foreach ($c in ($o.Cartes -split '\+')) {
        $l += [pscustomobject]@{ Objet = $o.Objet; Type = "Decal"; Nom = "noel_Z3_$($o.Objet)_$c"; Fichier = (Join-Path $Racine "Cartes\noel_Z3_$($o.Objet)_$c.png"); Mime = "image/png"; Facultatif = $false }
    }
    if ($o.Boucle -eq "oui") {
        $l += [pscustomobject]@{ Objet = $o.Objet; Type = "Animation"; Nom = "${n}_Boucle"; Fichier = (Join-Path $Racine "Animations\${n}_Boucle.rbxmx"); Mime = "model/x-rbxm"; Facultatif = $false }
    }
    if (-not $SansIcones) {
        $ic = Join-Path $DossierIcones "ICON_Z3_$($o.Objet).png"
        if (Test-Path $ic) {
            $l += [pscustomobject]@{ Objet = $o.Objet; Type = "Decal"; Nom = "ICON_Z3_$($o.Objet)"; Fichier = $ic; Mime = "image/png"; Facultatif = $true }
        } else {
            if (-not $script:avertis[$o.Objet]) { $script:avertis[$o.Objet] = $true; Write-Host "  (pas d'icône pour $($o.Objet) : $ic, il part sans)" -ForegroundColor DarkYellow }
        }
    }
    return $l
}

$etat = @{}
if (Test-Path $Csv) { Import-Csv $Csv | ForEach-Object { $etat[$_.Nom] = $_ } }
function Enregistrer-Etat { $etat.Values | Sort-Object Type, Nom | Export-Csv $Csv -NoTypeInformation -Encoding utf8 }

# -Refaire : les anciennes lignes (hors icône) partent dans l'archive, les fichiers neufs seront envoyés
foreach ($r in $Refaire) {
    $o = $tousManif | Where-Object { $_.Objet -eq $r }
    $n = "ITM_Z3_$r"
    $noms = if ($ModeleSeul) { @("$n", "${n}_glb") } else { @("$n", "${n}_glb", "${n}_Boucle") + @(($o.Cartes -split '\+') | ForEach-Object { "noel_Z3_${r}_$_" }) }
    $anciens = @($noms | Where-Object { $etat[$_] } | ForEach-Object { $etat[$_] })
    if ($anciens.Count -gt 0) {
        if ($Simulation) {
            Write-Host "-Refaire $r (simulation) : $($anciens.Count) anciennes lignes seraient archivées dans $CsvArchive" -ForegroundColor Yellow
        } else {
            $anciens | ForEach-Object { $_ | Add-Member -NotePropertyName Archive -NotePropertyValue (Get-Date -Format "yyyy-MM-dd HH:mm") -Force }
            $anciens | Export-Csv $CsvArchive -NoTypeInformation -Encoding utf8 -Append
            foreach ($a in $anciens) { $etat.Remove($a.Nom) }
            Enregistrer-Etat
            Write-Host "-Refaire $r : $($anciens.Count) anciennes lignes archivées dans $CsvArchive" -ForegroundColor Yellow
        }
    }
}

$tous = @()
foreach ($o in $manif) { $tous += Fichiers-Objet $o }
$absents = @($tous | Where-Object { -not $_.Facultatif -and -not (Test-Path $_.Fichier) })
if ($absents.Count -gt 0) {
    Write-Host "Fichiers absents (relancer preparer_paquet_Z3.py) :" -ForegroundColor Red
    $absents | ForEach-Object { Write-Host "  $($_.Fichier)" -ForegroundColor Red }
    exit 1
}
function Est-Fait($f) { return ($etat[$f.Nom] -and $etat[$f.Nom].AssetId) }
$aFaire = @($manif | Where-Object { $o = $_; @(Fichiers-Objet $o | Where-Object { -not (Est-Fait $_) }).Count -gt 0 })
$retenus = if ($Limite -gt 0) { @($aFaire | Select-Object -First $Limite) } else { $aFaire }
Write-Host "$($manif.Count) objets dans la sélection, $($aFaire.Count) pas complets, $($retenus.Count) retenus pour cet envoi (format $Format)."
foreach ($o in $retenus) {
    $reste = @(Fichiers-Objet $o | Where-Object { -not (Est-Fait $_) })
    Write-Host ("  {0,-18} {1} fichier(s) à envoyer : {2}" -f $o.Objet, $reste.Count, (($reste | ForEach-Object { $_.Type + ' ' + $_.Nom }) -join ", "))
}

function Ecrire-Assemblages {
    $etat2 = @{}
    if (Test-Path $Csv) { Import-Csv $Csv | ForEach-Object { $etat2[$_.Nom] = $_ } }
    $id = { param($nom) if ($etat2[$nom] -and $etat2[$nom].AssetId) { $etat2[$nom].AssetId } else { "0" } }
    $lignes = @(); $decals = @(); $incomplets = @()
    foreach ($o in (Import-Csv $Manifeste)) {
        $n = "ITM_Z3_$($o.Objet)"
        $fbx = & $id $n
        $glb = & $id "${n}_glb"
        $anim = & $id "${n}_Boucle"
        $col = & $id "noel_Z3_$($o.Objet)_color"
        $met = & $id "noel_Z3_$($o.Objet)_metallic"
        $rug = & $id "noel_Z3_$($o.Objet)_roughness"
        $ico = & $id "ICON_Z3_$($o.Objet)"
        if ($ico -ne "0") { $decals += "`t`t$($o.ItemId) = $ico," }
        if (($fbx -eq "0" -and $glb -eq "0") -or $col -eq "0" -or ($o.Boucle -eq "oui" -and $anim -eq "0")) { $incomplets += $o.Objet; continue }
        $lignes += "`t[`"$($o.ItemId)`"] = { model = $fbx, modelGlb = $glb, color = $col, metal = $met, rough = $rug, anim = $anim, taille = $($o.Taille) },"
    }
    $date = Get-Date -Format 'yyyy-MM-dd HH:mm'
    # assembleur
    $modele = Join-Path $PSScriptRoot "assembler_objets_z3.luau"
    if (Test-Path $modele) {
        $texte = Get-Content $modele -Raw -Encoding utf8
        $d = $texte.IndexOf("-- IDS_Z3_DEBUT"); $f = $texte.IndexOf("-- IDS_Z3_FIN")
        if ($d -lt 0 -or $f -lt $d) { Write-Host "Marqueurs IDS_Z3 absents de $modele" -ForegroundColor Red }
        else {
            $f2 = $texte.IndexOf("`n", $f); if ($f2 -lt 0) { $f2 = $texte.Length }
            $bloc = "-- IDS_Z3_DEBUT (écrit par publier_objets_z3.ps1, $date)`n" + ($lignes -join "`n") + "`n-- IDS_Z3_FIN"
            $sortie = Join-Path $Racine "assembler_z3_pret.luau"
            [IO.File]::WriteAllText($sortie, $texte.Substring(0, $d) + $bloc + $texte.Substring($f2), [Text.UTF8Encoding]::new($false))
            Write-Host "$($lignes.Count) objets complets dans $sortie (à lancer en Edit dans Studio DEV par l'exécutant, DRY_RUN d'abord)." -ForegroundColor Green
            if ($incomplets.Count -gt 0) { Write-Host "  pas encore complets (absents de la table) : $($incomplets -join ', ')" -ForegroundColor Yellow }
        }
    } else { Write-Host "Modèle d'assemblage absent : $modele" -ForegroundColor Red }
    # icônes
    $modeleI = Join-Path $PSScriptRoot "icons_z3_decals.luau"
    if (Test-Path $modeleI) {
        $texte = Get-Content $modeleI -Raw -Encoding utf8
        $d = $texte.IndexOf("`t-- DEBUT_IDS"); $f = $texte.IndexOf("`t-- FIN_IDS")
        if ($d -lt 0 -or $f -lt $d) { Write-Host "Marqueurs DEBUT_IDS absents de $modeleI" -ForegroundColor Red }
        elseif ($decals.Count -eq 0) { Write-Host "Aucune icône publiée : icons_z3_decals_pret.luau non écrit." -ForegroundColor Yellow }
        else {
            $bloc = "`t-- DEBUT_IDS (écrit par publier_objets_z3.ps1, $date)`n" + ($decals -join "`n") + "`n"
            $sortie = Join-Path $Racine "icons_z3_decals_pret.luau"
            [IO.File]::WriteAllText($sortie, $texte.Substring(0, $d) + $bloc + $texte.Substring($f), [Text.UTF8Encoding]::new($false))
            Write-Host "$($decals.Count) icônes dans $sortie (à lancer en Edit dans Studio DEV par l'exécutant, DRY_RUN d'abord)." -ForegroundColor Green
        }
    } else { Write-Host "Modèle d'icônes absent : $modeleI" -ForegroundColor Red }
    # modération
    if (Test-Path $Csv) {
        $pasOk = @(Import-Csv $Csv | Where-Object { $_.AssetId -and $_.Moderation -ne "Approved" })
        $attente = @(Import-Csv $Csv | Where-Object { -not $_.AssetId })
        if ($pasOk.Count -gt 0) { Write-Host "ATTENTION : $($pasOk.Count) ligne(s) du CSV sans « Approved » :" -ForegroundColor Red; $pasOk | ForEach-Object { Write-Host "  $($_.Nom) : $($_.Moderation)" -ForegroundColor Red } }
        if ($attente.Count -gt 0) { Write-Host "$($attente.Count) opération(s) en attente (relancer la même commande plus tard)." -ForegroundColor Yellow }
        if ($pasOk.Count -eq 0 -and $attente.Count -eq 0) { Write-Host "CSV : toutes les lignes sont Approved." -ForegroundColor Green }
    }
}

if ($Simulation) { Write-Host "Simulation : rien n'est envoyé, la clé n'est pas demandée." -ForegroundColor Cyan; exit 0 }
if ($retenus.Count -eq 0) { Write-Host "Rien à publier pour cette sélection. IDs dans $Csv" -ForegroundColor Green; Ecrire-Assemblages; exit 0 }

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
    Enregistrer-Etat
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
        $description = if ($f.Nom -like "ICON_*") { "Steal a Shop, icône de l'objet Z3_$($o.Objet)" } else { "Steal a Shop" }
        $requete = @{
            assetType = $f.Type
            displayName = $f.Nom
            description = $description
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
            if ([int]$rep.StatusCode -eq 429) { Write-Host "  trop de requêtes : relance la même commande dans une minute" -ForegroundColor Yellow }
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
Ecrire-Assemblages
