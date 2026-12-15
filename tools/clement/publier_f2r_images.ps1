# F1 de PLAN-001 (outil Figma vers Roblox) : UNE commande publie toutes les images sans ID de tous les écrans F2R,
# au nom du groupe RoundStone Studio, par l'API Open Cloud (Assets, type Decal).
# Les images viennent de tools\clement\figma2roblox\data\images\ (PNG nommés par la clé du calque Figma). Les images sans ID des écrans
# (Rewards, Admin, Events, Index, Améliorations, Unlocked, boutique...) sont lues dans data\images_sans_id.txt, que f2r_pret.py
# recalcule à chaque lancement de ce script. Chaque ID publié est noté dans figma2roblox\data\f2r_images_ids.csv.
#
# Ce script N'ÉCRIT AUCUN .luau. Les scripts « _pret » (avec tous les ID) sont faits par figma2roblox\f2r_pret.py, que ce script
# lance au début et à la fin. Il ne peut donc plus écraser un _pret (le 14/12 à 23:06 il avait réécrit f2r_ui015_rewards_pret.luau).
#
# ATTENTION, ID de Decal et ID d'Image : Open Cloud ne publie qu'un Decal (type Decal). Son ID NE CHARGE PAS dans un ImageLabel
# (PreloadAsync = Failure, constaté le 14/12) : l'image est la Texture du Decal. L'ID du CSV est donc un ID de Decal ; le script
# de Studio le convertit lui-même au lancement (InsertService:LoadAsset, lecture de la Texture) et imprime l'ID d'image obtenu.
# Les images d'argent propres (liasse, pile, coffre de billets) sont publiées par publier_images_manquantes_2026-12-14.ps1 ; f2r_pret.py lit les deux CSV.
# Même façon de faire que publier_icones_tuto.ps1 : la clé API est demandée au lancement, sans s'afficher ni
# s'enregistrer nulle part ; rien n'est envoyé sans elle. C'est Clément qui lance, au nom du groupe.
#
#   Toutes les images sans ID :  pwsh -File tools\clement\publier_f2r_images.ps1
#   Essai sur une seule image :  pwsh -File tools\clement\publier_f2r_images.ps1 -Limite 1
#
# Rejouable : une image déjà publiée (ID dans le CSV) est sautée ; une opération restée en attente est seulement relue ;
# une image dont le PNG manque dans data\images est signalée et sautée.
param(
    [string]$Dossier = "C:\Users\Charment\Documents\Stealashop\tools\clement\figma2roblox\data\images",
    [string]$Csv = "",
    [string]$GroupId = "207192094",
    [int]$Limite = 0,
    [string[]]$Seulement = @()
)
Add-Type -AssemblyName System.Net.Http

$NOMS = @("UI_F2R_Pattern", "UI_F2R_Rays", "UI_F2R_Quilt", "UI_F2R_Selected", "UI_F2R_Coffre", "UI_F2R_Marteau", "UI_F2R_Etoile", "UI_F2R_GiftIcon", "UI_F2R_HowToLike", "UI_F2R_HowToFav", "UI_F2R_GroupIcon", "UI_F2R_ChevronPrev", "UI_F2R_ChevronNext", "UI_F2R_ThiefArrow", "UI_F2R_ShopArrow", "UI_F2R_AdminTabPlayers", "UI_F2R_AdminTabAnnounce", "UI_F2R_AdminTabTitles", "UI_F2R_AdminTabTeleport", "UI_F2R_RobuxOutline", "UI_F2R_StarIcon", "UI_F2R_LockIcon", "UI_F2R_ZoneIcon", "UI_F2R_AdminTabPolls", "UI_F2R_StatSpeed", "UI_F2R_AdminTabMail", "UI_F2R_AdminTabLog", "UI_F2R_AdminTabAbuse", "UI_F2R_SkillDoorBreaker", "UI_F2R_SkillQuickGrab", "UI_F2R_SkillDoorHP", "UI_F2R_SkillDoorRepair", "UI_F2R_OddIcon1", "UI_F2R_OddIcon2", "UI_F2R_OddIcon3", "UI_F2R_OddIcon4", "UI_F2R_OddIcon5", "UI_F2R_OddIcon6", "UI_F2R_IconOpenInstantly", "UI_F2R_IconServerLuck", "UI_F2R_IconAutoCollect", "UI_F2R_IconFourDisplays", "UI_F2R_IconCash300", "UI_F2R_IconQuickLock", "UI_F2R_IconCash10", "UI_F2R_IconCash30", "UI_F2R_IconStarterPack", "UI_F2R_RaysShop", "UI_F2R_SectionIcon", "UI_F2R_ShopTile", "UI_F2R_ShopHeaderIcon", "UI_F2R_LeanWiggle", "UI_F2R_VipCrown", "UI_F2R_CrateChest")
# Calque Figma (clé de la table IMG de f2r_ui015_rewards.luau) pour chaque image.
$CLES = @{ "UI_F2R_SkillDoorHP" = "15b89164"; "UI_F2R_SkillDoorRepair" = "677fb272"; "UI_F2R_Pattern" = "2ad3da3d"; "UI_F2R_Rays" = "799494ab"; "UI_F2R_Quilt" = "48d6dcc4"; "UI_F2R_Selected" = "ef60b00a";
           "UI_F2R_Coffre" = "0a8c80d1"; "UI_F2R_Marteau" = "e74d949c";
           "UI_F2R_Etoile" = "etoile4";
           "UI_F2R_GiftIcon" = "3cc833d5"; "UI_F2R_HowToLike" = "howtolik"; "UI_F2R_HowToFav" = "howtofav"; "UI_F2R_GroupIcon" = "3a0d557c"; "UI_F2R_ChevronPrev" = "chevprev"; "UI_F2R_ChevronNext" = "chevnext"; "UI_F2R_ThiefArrow" = "thfarrow";
           "UI_F2R_ShopArrow" = "gainarro"; "UI_F2R_AdminTabPlayers" = "97ce5297"; "UI_F2R_AdminTabAnnounce" = "41897504"; "UI_F2R_AdminTabTitles" = "cfa8b83e"; "UI_F2R_AdminTabTeleport" = "d9e63e42";
           "UI_F2R_RobuxOutline" = "db9e951b"; "UI_F2R_StarIcon" = "42d764a9"; "UI_F2R_LockIcon" = "cc407469"; "UI_F2R_ZoneIcon" = "7897f314"; "UI_F2R_AdminTabPolls" = "b22fe5a4"; "UI_F2R_StatSpeed" = "646697a2"; "UI_F2R_AdminTabMail" = "73ef0b2c"; "UI_F2R_AdminTabLog" = "d0bcf3a1"; "UI_F2R_AdminTabAbuse" = "a02ba686"; "UI_F2R_SkillDoorBreaker" = "91dd6f22"; "UI_F2R_SkillQuickGrab" = "026e03ab";
           "UI_F2R_OddIcon1" = "06f5578c"; "UI_F2R_OddIcon2" = "c8fd38a1"; "UI_F2R_OddIcon3" = "29a8e70a"; "UI_F2R_OddIcon4" = "82864bba"; "UI_F2R_OddIcon5" = "84eccef6"; "UI_F2R_OddIcon6" = "d52b0264"; "UI_F2R_IconOpenInstantly" = "1b4dc353"; "UI_F2R_IconServerLuck" = "b0ad0c67"; "UI_F2R_IconAutoCollect" = "23dedc7c"; "UI_F2R_IconFourDisplays" = "3df6bae1"; "UI_F2R_IconCash300" = "5ae5b0b9"; "UI_F2R_IconQuickLock" = "4d0612d0"; "UI_F2R_IconCash10" = "c5d2367c"; "UI_F2R_IconCash30" = "c89e9f7c"; "UI_F2R_IconStarterPack" = "8bc5a9c1"; "UI_F2R_RaysShop" = "7a1521f2"; "UI_F2R_SectionIcon" = "2ccfefa4"; "UI_F2R_ShopTile" = "f9318308"; "UI_F2R_ShopHeaderIcon" = "f55de05d"; "UI_F2R_LeanWiggle" = "caf49ce0"; "UI_F2R_VipCrown" = "5c177679"; "UI_F2R_CrateChest" = "e7a685e1" }
function Chemin-Image([string]$nom) {
    return Join-Path $Dossier "$($CLES[$nom]).png"
}
if (-not $Csv) { $Csv = Join-Path (Split-Path $Dossier -Parent) "f2r_images_ids.csv" }
# Liste des images sans ID de tous les écrans : f2r_pret.py la recalcule (images_sans_id.txt) et fait les scripts _pret.
$racine = Split-Path $Dossier -Parent
$pretPy = Join-Path $PSScriptRoot "figma2roblox\f2r_pret.py"
function Lancer-Pret {
    if (Get-Command python -ErrorAction SilentlyContinue) {
        & python -I -X utf8 $pretPy | Where-Object { $_ -match "^images sans ID|^ERREUR|Traceback|^  \w{8} " } | ForEach-Object { Write-Host $_ -ForegroundColor Cyan }
    } else { Write-Host "python introuvable : images_sans_id.txt et les scripts _pret ne sont pas recalculés." -ForegroundColor Yellow }
}
Lancer-Pret
$liste = Join-Path $racine "images_sans_id.txt"
$dyn = @()
if (Test-Path $liste) {
    foreach ($k in (Get-Content $liste | ForEach-Object { $_.Trim() } | Where-Object { $_ })) {
        if ($CLES.Values -contains $k) { continue }
        $nom = "UI_F2R_Hash_$k"
        $CLES[$nom] = $k
        $dyn += $nom
    }
}
$NOMS = @($NOMS) + $dyn
foreach ($n in $Seulement) { if ($NOMS -notcontains $n) { Write-Host "Nom inconnu : $n" -ForegroundColor Red; exit 1 } }

$etat = @{}
if (Test-Path $Csv) { Import-Csv $Csv | ForEach-Object { $etat[$_.ItemId] = $_ } }
$aFaire = $NOMS | Where-Object { ($Seulement.Count -eq 0 -or $Seulement -contains $_) -and -not ($etat[$_] -and $etat[$_].AssetId) }
$manquants = @($aFaire | Where-Object { -not (Test-Path (Chemin-Image $_)) })
if ($manquants.Count -gt 0) {
    Write-Host "PNG absent de $Dossier (image sautée, à exporter de Figma) : $(($manquants | ForEach-Object { (Split-Path (Chemin-Image $_) -Leaf) }) -join ', ')" -ForegroundColor Yellow
    $aFaire = @($aFaire | Where-Object { $manquants -notcontains $_ })
}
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
        description = "Steal a Shop, image d'UI $itemId (outil Figma vers Roblox)"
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

# Scripts _pret : faits par f2r_pret.py (tous les écrans, tous les ID connus), jamais par ce script.
Lancer-Pret
Write-Host "Rappel : ce sont des ID de Decal ; le script de Studio lit leur Texture (image) au lancement." -ForegroundColor Cyan
Write-Host "Scripts _pret à jour dans tools\clement\ (f2r_*_pret.luau). À lancer en Edit (LAB ou DEV), DRY_RUN = true d'abord, par l'exécutant."
