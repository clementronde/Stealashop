# PLAN-001 E1 (L-901) : Long Lock, ex-Quick Lock (clé FastOpen), décision de Clément du 13/12.
# 1. Publie l'icône choisie par Clément (variante A ou B, docs/claude/gamepasses/icones/longlock_2026-12-14) au nom du
#    groupe RoundStone Studio, par l'API Open Cloud (Assets, type Decal), note l'ID dans longlock_ids.csv et écrit, à côté
#    des PNG, poser_icone_longlock.luau (le modèle tools\clement\poser_icone_longlock.luau avec l'ID rempli : Decal
#    UI_Icon_GP_LongLock dans Assets/Icons, à lancer en Edit dans le DEV ou le LAB, DRY_RUN = true d'abord).
# 2. Sur demande (-CreatorHub DEV ou PROD) : pose sur le gamepass FastOpen du Creator Hub le nom « Long Lock », la description
#    « Your shop lock lasts twice as long. » et l'image, par l'API Open Cloud game-passes (PATCH, champs name, description,
#    imageFile ; scope game-pass:write ; doc relue le 13/12). Le prix et la mise en vente ne changent pas. Le gamepass n'est
#    jamais supprimé ni recréé (liaison 3.5, point 9).
# Même façon de faire que publier_icone_daily_z3box.ps1 : la clé API est demandée au lancement, sans s'afficher ni
# s'enregistrer nulle part ; rien n'est envoyé sans elle. C'est Clément qui lance, au nom du groupe.
#
#   Icône (Decal du groupe) :                 pwsh -File tools\clement\publier_icone_longlock.ps1 -Variante A
#   Creator Hub DEV, voir sans rien envoyer : pwsh -File tools\clement\publier_icone_longlock.ps1 -Variante A -CreatorHub DEV -Essai
#   Creator Hub DEV (quand Long Lock est codé dans le DEV) :
#                                             pwsh -File tools\clement\publier_icone_longlock.ps1 -Variante A -CreatorHub DEV
#   Creator Hub PROD, seulement le jour où Long Lock est allumé en PROD avec le verrou de la boutique (Features.ShopLock),
#   sinon la page promet un effet absent ; le script demande de taper OUI PROD :
#                                             pwsh -File tools\clement\publier_icone_longlock.ps1 -Variante A -CreatorHub PROD
#
# Rejouable : une icône déjà publiée (ID dans le CSV) n'est pas renvoyée ; une opération restée en attente est seulement
# relue, jamais renvoyée (pas de doublon).
param(
    [Parameter(Mandatory = $true)][ValidateSet("A", "B")][string]$Variante,
    [string]$CreatorHub = "",
    [switch]$Essai,
    [string]$Dossier = "C:\Users\Charment\Documents\Stealashop\docs\claude\gamepasses\icones\longlock_2026-12-14",
    [string]$GroupId = "207192094"
)

$Variante = $Variante.ToUpper()
$NOM = "UI_Icon_GP_LongLock"
$NOM_PASS = "Long Lock"
$DESCRIPTION = "Your shop lock lasts twice as long."
# Universe et Ids du gamepass FastOpen : tools\clement\poser_icones_creator_hub.ps1 (Config/Monetization pour PROD,
# Config/ProductIds pour DEV) ; tous deux lus « Quick Lock », 99 R$, 0 vente, par l'API publique le 13/12.
$JEUX = @{
    DEV  = @{ Universe = 10774974820; Pass = 2098265079 }
    PROD = @{ Universe = 10774998269; Pass = 2099039016 }
}

$fichier = Join-Path $Dossier "${NOM}_${Variante}.png"
if (-not (Test-Path $fichier)) { Write-Host "Image introuvable : $fichier" -ForegroundColor Red; exit 1 }
if ($CreatorHub -and @("DEV", "PROD") -notcontains $CreatorHub) { Write-Host "-CreatorHub : DEV ou PROD" -ForegroundColor Red; exit 1 }

$client = $null
$cle = $null
function Ouvrir-Client([string]$invite) {
    $secure = Read-Host $invite -AsSecureString
    $script:cle = [System.Net.NetworkCredential]::new("", $secure).Password
    if ([string]::IsNullOrWhiteSpace($script:cle)) { Write-Host "Pas de clé, rien n'est envoyé." -ForegroundColor Red; exit 1 }
    $script:client = [System.Net.Http.HttpClient]::new()
    $script:client.DefaultRequestHeaders.Add("x-api-key", $script:cle)
}
function Fermer-Client {
    if ($script:client) { $script:client.Dispose() }
    $script:client = $null
    $script:cle = $null
}

# ---------------------------------------------------------------- 2. Creator Hub (gamepass FastOpen)
if ($CreatorHub) {
    $jeu = $JEUX[$CreatorHub.ToUpper()]
    $url = "https://apis.roblox.com/game-passes/v1/universes/$($jeu.Universe)/game-passes/$($jeu.Pass)"
    Write-Host "Creator Hub $CreatorHub : gamepass $($jeu.Pass) (universe $($jeu.Universe))"
    Write-Host "  nom         : $NOM_PASS"
    Write-Host "  description : $DESCRIPTION"
    Write-Host "  image       : $fichier"
    Write-Host "  prix et mise en vente : inchangés"
    if ($Essai) { Write-Host "Essai : rien n'est envoyé." -ForegroundColor Yellow; exit 0 }
    if ($CreatorHub.ToUpper() -eq "PROD") {
        Write-Host "PROD : seulement si Long Lock est allumé en PROD et le verrou de la boutique aussi (sinon : effet absent du jeu)." -ForegroundColor Yellow
        $ok = Read-Host "Tape exactement OUI PROD si Clément a donné son accord pour ce jeu"
        if ($ok -ne "OUI PROD") { Write-Host "Pas d'accord tapé, rien n'est envoyé." -ForegroundColor Red; exit 1 }
    } else {
        $ok = Read-Host "DEV : tape OUI pour poser nom, description et image"
        if ($ok -ne "OUI") { Write-Host "Rien n'est envoyé." -ForegroundColor Red; exit 1 }
    }
    Ouvrir-Client "Clé API Open Cloud du groupe (game-pass:write sur ce jeu)"
    $form = [System.Net.Http.MultipartFormDataContent]::new()
    $form.Add([System.Net.Http.StringContent]::new($NOM_PASS), "name")
    $form.Add([System.Net.Http.StringContent]::new($DESCRIPTION), "description")
    $contenu = [System.Net.Http.ByteArrayContent]::new([System.IO.File]::ReadAllBytes($fichier))
    $contenu.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::new("image/png")
    $form.Add($contenu, "imageFile", (Split-Path $fichier -Leaf))
    $req = [System.Net.Http.HttpRequestMessage]::new([System.Net.Http.HttpMethod]::Patch, $url)
    $req.Content = $form
    $rep = $client.SendAsync($req).Result
    $txt = $rep.Content.ReadAsStringAsync().Result
    $code = [int]$rep.StatusCode
    Fermer-Client
    $statut = if ($rep.IsSuccessStatusCode) { "OK" } else { "ERREUR $code" }
    $journal = Join-Path $Dossier "creator_hub_longlock.csv"
    $lignes = @()
    if (Test-Path $journal) { $lignes = @(Import-Csv $journal) }
    $lignes += [pscustomobject]@{ Jeu = $CreatorHub.ToUpper(); Pass = $jeu.Pass; Variante = $Variante; Statut = $statut; Date = (Get-Date -Format "yyyy-MM-dd HH:mm") }
    $lignes | Export-Csv $journal -NoTypeInformation -Encoding utf8
    if (-not $rep.IsSuccessStatusCode) {
        Write-Host "ERREUR $code : $txt" -ForegroundColor Red
        if ($code -eq 401 -or $code -eq 403) { Write-Host "Clé refusée ou scope game-pass:write manquant pour ce jeu." -ForegroundColor Red }
        exit 1
    }
    Write-Host "OK : gamepass $($jeu.Pass) -> $NOM_PASS (journal : $journal)" -ForegroundColor Green
    # Contrôle par l'API publique (sans clé ; peut garder l'ancien nom quelques minutes)
    try {
        $info = Invoke-RestMethod "https://apis.roblox.com/game-passes/v1/game-passes/$($jeu.Pass)/product-info"
        Write-Host "  lu sur Roblox : « $($info.Name) » / « $($info.Description) » / $($info.PriceInRobux) R$ / en vente : $($info.IsForSale)"
    } catch { Write-Host "  lecture publique impossible pour l'instant : $($_.Exception.Message)" -ForegroundColor Yellow }
    exit 0
}

# ---------------------------------------------------------------- 1. icône (Decal du groupe)
$Csv = Join-Path $Dossier "longlock_ids.csv"
$item = "${NOM}_${Variante}"
$lignes = @()
if (Test-Path $Csv) { $lignes = @(Import-Csv $Csv) }
$etat = $lignes | Where-Object { $_.ItemId -eq $item } | Select-Object -First 1

function Noter([string]$assetId, [string]$opId) {
    $autres = @($script:lignes | Where-Object { $_.ItemId -ne $item })
    $script:lignes = $autres + [pscustomobject]@{ ItemId = $item; Variante = $Variante; AssetId = $assetId; Operation = $opId }
    $script:lignes | Export-Csv $Csv -NoTypeInformation -Encoding utf8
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

$assetId = $null
if ($etat -and $etat.AssetId) {
    $assetId = $etat.AssetId
    Write-Host "déjà publiée : $item -> $assetId"
} elseif ($Essai) {
    Write-Host "Essai : publierait $fichier en Decal « $NOM » du groupe $GroupId. Rien n'est envoyé." -ForegroundColor Yellow
    exit 0
} else {
    Ouvrir-Client "Clé API Open Cloud du groupe (Assets API : lecture + écriture)"
    if ($etat -and $etat.Operation) {
        $assetId = Lire-Operation $etat.Operation
        if ($assetId) { Noter $assetId $etat.Operation; Write-Host "OK $item -> $assetId" -ForegroundColor Green }
        else { Write-Host "toujours en attente ($($etat.Operation)), relance plus tard" -ForegroundColor Yellow }
    } else {
        $requete = @{
            assetType = "Decal"
            displayName = $NOM
            description = "Steal a Shop, icône du gamepass Long Lock (ex-Quick Lock, clé FastOpen), variante $Variante (PLAN-001 E1)"
            creationContext = @{ creator = @{ groupId = $GroupId } }
        } | ConvertTo-Json -Depth 5 -Compress
        $form = [System.Net.Http.MultipartFormDataContent]::new()
        $form.Add([System.Net.Http.StringContent]::new($requete), "request")
        $contenu = [System.Net.Http.ByteArrayContent]::new([System.IO.File]::ReadAllBytes($fichier))
        $contenu.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::new("image/png")
        $form.Add($contenu, "fileContent", (Split-Path $fichier -Leaf))
        $rep = $client.PostAsync("https://apis.roblox.com/assets/v1/assets", $form).Result
        $txt = $rep.Content.ReadAsStringAsync().Result
        if (-not $rep.IsSuccessStatusCode) {
            Write-Host "ERREUR $item : $([int]$rep.StatusCode) $txt" -ForegroundColor Red
        } else {
            $opId = (($txt | ConvertFrom-Json).path -split '/')[-1]
            Noter "" $opId
            $assetId = Lire-Operation $opId
            if ($assetId) { Noter $assetId $opId; Write-Host "OK $item -> $assetId" -ForegroundColor Green }
            else { Write-Host "en attente ($opId), relance le script plus tard" -ForegroundColor Yellow }
        }
    }
    Fermer-Client
}

# Script de Studio : le modèle avec l'ID publié.
if ($assetId) {
    $modele = Join-Path $PSScriptRoot "poser_icone_longlock.luau"
    if (-not (Test-Path $modele)) { Write-Host "Modèle introuvable : $modele" -ForegroundColor Red; exit 1 }
    $texte = (Get-Content $modele -Raw -Encoding utf8).Replace("local DECAL_ID = 0 ", "local DECAL_ID = $assetId ")
    $sortie = Join-Path $Dossier "poser_icone_longlock.luau"
    Set-Content -Path $sortie -Value $texte -Encoding utf8 -NoNewline
    Write-Host "Script de Studio écrit : $sortie. À lancer en Edit (DEV ou LAB), DRY_RUN = true d'abord."
}
