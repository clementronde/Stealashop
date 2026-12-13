# ICO-001 (audit AUD-001, demande de Clément du 13/12) : publie les 18 icônes manquantes, les 2 images 3D des récompenses
# (OBJ3D_Z5_SoucoupeVolante, OBJ3D_Z3_RenneDore), les 7 offres déjà en vente refaites avec les billets v2 (UI_Icon_GP_x2Cash,
# UI_Icon_DP_Cash_1 à _6 : un nouveau Decal, le même nom en jeu) et les 3 dessins de la page du cadeau (UI_HowTo_Like,
# UI_HowTo_Favorite, UI_HowTo_JoinGroup, UI-015 v10), l'icône du cadeau UI_Icon_Gift (13/12 : onglet et CLAIM de Free Gift ; image validée
# de StealAShop-Art\UI\_A_importer_ecrans, passée à 512 px) et les 4 icônes des pastilles d'événements (L-866 point 6 :
# UI_Icon_Event_Speed, UI_Icon_Event_WeakGlass, UI_Icon_Event_Trucks, UI_Icon_Event_ItemRain), soit 35 images (PNG 512
# transparents de StealAShop-Art\Icons\Manquantes_2026-12-13 ; les 4 pastilles viennent de
# StealAShop-Art\Icons\Pastilles_2026-12-13) au nom du groupe RoundStone Studio, par l'API Open Cloud (Assets, type
# Decal), note chaque ID dans icones_manquantes_ids.csv (dans Manquantes_2026-12-13, pastilles comprises) et écrit
# poser_icones_manquantes.luau.
# Même façon de faire que tools\clement\publier_icone_loupe.ps1 : la clé API est demandée au lancement, sans s'afficher
# ni s'enregistrer nulle part ; rien n'est envoyé sans elle. C'est Clément qui lance, au nom du groupe, après avoir
# validé la planche (planche_icones_manquantes.png ; pour les pastilles : planche_pastilles.png).
#
#   Essai sur une seule image :  pwsh -File tools\clement\publier_icones_manquantes.ps1 -Limite 1
#   Toutes :                     pwsh -File tools\clement\publier_icones_manquantes.ps1
#   Une partie seulement :       pwsh -File tools\clement\publier_icones_manquantes.ps1 -Seulement UI_Icon_GP_x4Cash,UI_Icon_GP_x8Cash
#   (13/12 : les 30 premières ont leur ID dans le CSV ; un lancement sans option ne publie donc que les 4 pastilles et UI_Icon_Gift.)
#
# Rejouable : une image déjà publiée (ID dans le CSV) est sautée ; une opération restée en attente est seulement relue,
# jamais renvoyée (pas de doublon). Seuls les noms ci-dessous partent : aucun autre fichier du dossier n'est envoyé.
# À la fin, le script écrit poser_icones_manquantes.luau à côté des PNG : c'est le modèle
# tools\clement\poser_icones_manquantes.luau avec les ID remplis. À lancer en Edit dans Studio (DEV ou LAB), d'abord
# avec DRY_RUN = true (rien ne change, il dit ce qu'il ferait), puis DRY_RUN = false.
param(
    [string]$Dossier = "C:\Users\Charment\Documents\StealAShop-Art\Icons\Manquantes_2026-12-13",
    [string]$DossierPastilles = "C:\Users\Charment\Documents\StealAShop-Art\Icons\Pastilles_2026-12-13",
    [string]$Csv = "",
    [string]$GroupId = "207192094",
    [int]$Limite = 0,
    [string[]]$Seulement = @()
)

$NOMS = @(
    "UI_Icon_GP_x4Training", "UI_Icon_GP_x8Training", "UI_Icon_GP_x16Training", "UI_Icon_GP_x32Training", "UI_Icon_GP_x64Training",
    "UI_Icon_GP_x4Cash", "UI_Icon_GP_x8Cash", "UI_Icon_GP_x16Cash",
    "UI_Icon_DP_Speed_1", "UI_Icon_DP_Speed_2", "UI_Icon_DP_Speed_3", "UI_Icon_DP_Speed_4", "UI_Icon_DP_Speed_5",
    "UI_Icon_Reward_Box", "UI_Icon_Reward_Cash", "UI_Icon_Reward_Boost",
    "ICON_SKILL_BoxLuck", "ICON_SKILL_OfflineTime",
    "OBJ3D_Z5_SoucoupeVolante", "OBJ3D_Z3_RenneDore",
    "UI_Icon_GP_x2Cash", "UI_Icon_DP_Cash_1", "UI_Icon_DP_Cash_2", "UI_Icon_DP_Cash_3", "UI_Icon_DP_Cash_4", "UI_Icon_DP_Cash_5",
    "UI_Icon_DP_Cash_6",
    "UI_HowTo_Like", "UI_HowTo_Favorite", "UI_HowTo_JoinGroup",
    "UI_Icon_Gift",
    "UI_Icon_Event_Speed", "UI_Icon_Event_WeakGlass", "UI_Icon_Event_Trucks", "UI_Icon_Event_ItemRain"
)
# Pastilles d'événements (L-866 point 6) : leurs PNG sont dans $DossierPastilles ; tout le reste (CSV, Luau) reste dans $Dossier.
$PASTILLES = @("UI_Icon_Event_Speed", "UI_Icon_Event_WeakGlass", "UI_Icon_Event_Trucks", "UI_Icon_Event_ItemRain")
function Chemin-Image([string]$nom) {
    if ($PASTILLES -contains $nom) { return Join-Path $DossierPastilles "$nom.png" }
    return Join-Path $Dossier "$nom.png"
}
if (-not $Csv) { $Csv = Join-Path $Dossier "icones_manquantes_ids.csv" }
$modele = Join-Path $PSScriptRoot "poser_icones_manquantes.luau"
if (-not (Test-Path $modele)) { Write-Host "Modèle introuvable : $modele" -ForegroundColor Red; exit 1 }
foreach ($n in $Seulement) { if ($NOMS -notcontains $n) { Write-Host "Nom inconnu : $n" -ForegroundColor Red; exit 1 } }
$manquants = $NOMS | Where-Object { -not (Test-Path (Chemin-Image $_)) }
if ($manquants) { Write-Host "Images introuvables : $(($manquants | ForEach-Object { Chemin-Image $_ }) -join ', ')" -ForegroundColor Red; exit 1 }

$etat = @{}
if (Test-Path $Csv) { Import-Csv $Csv | ForEach-Object { $etat[$_.ItemId] = $_ } }
$aFaire = $NOMS | Where-Object { ($Seulement.Count -eq 0 -or $Seulement -contains $_) -and -not ($etat[$_] -and $etat[$_].AssetId) }
Write-Host "$($aFaire.Count) image(s) à publier sur $($NOMS.Count)"

$client = $null
$cle = $null
if ($aFaire.Count -gt 0) {
    $secure = Read-Host "Clé API Open Cloud du groupe (Assets API : lecture + écriture)" -AsSecureString
    $cle = [System.Net.NetworkCredential]::new("", $secure).Password
    if ([string]::IsNullOrWhiteSpace($cle)) { Write-Host "Pas de clé, rien n'est envoyé." -ForegroundColor Red; exit 1 }
    $client = [System.Net.Http.HttpClient]::new()
    $client.DefaultRequestHeaders.Add("x-api-key", $cle)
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

function Noter([string]$itemId, [string]$assetId, [string]$opId) {
    $etat[$itemId] = [pscustomobject]@{ ItemId = $itemId; AssetId = $assetId; Operation = $opId }
    $NOMS | ForEach-Object {
        if ($etat[$_]) { $etat[$_] } else { [pscustomobject]@{ ItemId = $_; AssetId = ""; Operation = "" } }
    } | Export-Csv $Csv -NoTypeInformation -Encoding utf8
}

$faits = 0
foreach ($itemId in $aFaire) {
    if ($Limite -gt 0 -and $faits -ge $Limite) { break }
    $ligne = $etat[$itemId]
    if ($ligne -and $ligne.Operation) {
        $assetId = Lire-Operation $ligne.Operation
        if ($assetId) { Noter $itemId $assetId $ligne.Operation; Write-Host "OK $itemId -> $assetId" -ForegroundColor Green }
        else { Write-Host "toujours en attente : $itemId ($($ligne.Operation))" -ForegroundColor Yellow }
        $faits++
        continue
    }
    $chemin = Chemin-Image $itemId
    $requete = @{
        assetType = "Decal"
        displayName = $itemId
        description = "Steal a Shop, icône $itemId (ICO-001)"
        creationContext = @{ creator = @{ groupId = $GroupId } }
    } | ConvertTo-Json -Depth 5 -Compress
    $form = [System.Net.Http.MultipartFormDataContent]::new()
    $form.Add([System.Net.Http.StringContent]::new($requete), "request")
    $contenu = [System.Net.Http.ByteArrayContent]::new([System.IO.File]::ReadAllBytes($chemin))
    $contenu.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::new("image/png")
    $form.Add($contenu, "fileContent", "$itemId.png")
    $rep = $client.PostAsync("https://apis.roblox.com/assets/v1/assets", $form).Result
    $txt = $rep.Content.ReadAsStringAsync().Result
    $faits++
    if (-not $rep.IsSuccessStatusCode) {
        Write-Host "ERREUR $itemId : $([int]$rep.StatusCode) $txt" -ForegroundColor Red
        if ([int]$rep.StatusCode -eq 401 -or [int]$rep.StatusCode -eq 403) { break }
        if ([int]$rep.StatusCode -eq 429) { Write-Host "  trop de requêtes, pause de 30 s" -ForegroundColor Yellow; Start-Sleep -Seconds 30 }
        continue
    }
    $opId = (($txt | ConvertFrom-Json).path -split '/')[-1]
    Noter $itemId "" $opId
    $assetId = Lire-Operation $opId
    if ($assetId) { Noter $itemId $assetId $opId; Write-Host "OK $itemId -> $assetId" -ForegroundColor Green }
    else { Write-Host "en attente : $itemId ($opId), relance le script plus tard" -ForegroundColor Yellow }
    Start-Sleep -Milliseconds 500
}
if ($client) { $client.Dispose() }
$cle = $null
Write-Host "IDs notés dans $Csv"

# Script de Studio : le modèle avec les ID publiés (une ligne « Nom = 0, » par icône ; 0 = pas encore publié, sauté).
$texte = Get-Content $modele -Raw -Encoding utf8
$poses = 0
foreach ($nom in $NOMS) {
    $l = $etat[$nom]
    if ($l -and $l.AssetId) { $texte = $texte.Replace("`t$nom = 0,", "`t$nom = $($l.AssetId),"); $poses++ }
}
$sortie = Join-Path $Dossier "poser_icones_manquantes.luau"
Set-Content -Path $sortie -Value $texte -Encoding utf8 -NoNewline
Write-Host "Script de Studio écrit : $sortie ($poses ID sur $($NOMS.Count)). À lancer en Edit (DEV ou LAB), DRY_RUN = true d'abord."
