# Zone 4 Préhistoire (MAP-011, 09/12) : publie au nom du groupe RoundStone Studio (207192094), par l'API Open Cloud (Assets, type Model),
# les 4 FBX de StealAShop-Art\Env\Zone4_Prehistoire (ENV_Z4_Volcan, ENV_Z4_Os, ENV_Z4_Fougeres, ENV_Z4_Falaises), à la place de
# l'Importateur 3D de Studio. Chaque ID est noté dans Env\Zone4_Prehistoire\ids_zone4.csv. Même façon de faire que publier_navire_z2.ps1 :
# la clé API (Assets API, lecture + écriture, groupe) est demandée au lancement, sans s'afficher ni s'enregistrer nulle part.
#
#   Voir ce qui serait envoyé, sans clé :  pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\zones\publier_zone4_fbx.ps1" -VerifierSeulement
#   Essai sur un seul fichier :           pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\zones\publier_zone4_fbx.ps1" -Limite 1
#   Tout publier :                        pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\zones\publier_zone4_fbx.ps1"
#
# Rejouable : un FBX déjà publié (ID dans le CSV) est sauté ; une opération restée en attente est seulement relue, jamais renvoyée.
# Un asset publié est permanent : seul le Creator Dashboard peut l'archiver.
# À la fin, quand les 4 FBX ont un ID, le script écrit Env\Zone4_Prehistoire\charger_zone4_maillages.luau : à lancer en Edit dans le DEV
# (exécutant Studio, sans Play). Il charge les 4 assets dans Workspace/ENV_Z4_Import_<Lot> (Model), vérifie que chaque racine attendue
# (ENV_Z4_Fougere_A, ENV_Z4_Squelette…) est un Model portant son nom, retire tout script éventuel, ancre tout. Les scripts zone4_02 à 06
# les retrouvent ensuite par nom et les rangent dans ServerStorage/Assets/Env/Zone4_Prehistoire.
param(
    [string]$Racine = "C:\Users\Charment\Documents\StealAShop-Art\Env\Zone4_Prehistoire",
    [string]$GroupId = "207192094",
    [int]$Limite = 0,
    [switch]$VerifierSeulement
)

$Lots = @(
    [pscustomobject]@{ Lot = "Volcan";   Racines = @("ENV_Z4_Volcan") },
    [pscustomobject]@{ Lot = "Os";       Racines = @("ENV_Z4_Squelette", "ENV_Z4_Defense_A", "ENV_Z4_Defense_B", "ENV_Z4_CraneMammouth", "ENV_Z4_Cote", "ENV_Z4_Oeuf", "ENV_Z4_Nid") },
    [pscustomobject]@{ Lot = "Fougeres"; Racines = @("ENV_Z4_Fougere_A", "ENV_Z4_Fougere_B", "ENV_Z4_Fougere_C") },
    [pscustomobject]@{ Lot = "Falaises"; Racines = @("ENV_Z4_Falaise_A", "ENV_Z4_Falaise_B", "ENV_Z4_Falaise_C", "ENV_Z4_Falaise_D", "ENV_Z4_Rocher_A", "ENV_Z4_Rocher_B", "ENV_Z4_Rocher_C", "ENV_Z4_Mare", "ENV_Z4_Geyser") }
)

$Csv = Join-Path $Racine "ids_zone4.csv"
$fichiers = @()
$manque = @()
foreach ($l in $Lots) {
    $nom = "ENV_Z4_" + $l.Lot
    $f = Join-Path $Racine ($nom + ".fbx")
    if (-not (Test-Path $f)) { $manque += ($nom + ".fbx"); continue }
    $fichiers += [pscustomobject]@{ Type = "Model"; Nom = $nom; Lot = $l.Lot; Racines = $l.Racines; Fichier = $f; Mime = "model/fbx" }
}
if ($manque.Count -gt 0) { Write-Host "FBX absents : $($manque -join ', ')" -ForegroundColor Red; exit 1 }

$etat = @{}
if (Test-Path $Csv) { Import-Csv $Csv | ForEach-Object { $etat[$_.Nom] = $_ } }
$reste = @($fichiers | Where-Object { -not ($etat[$_.Nom] -and $etat[$_.Nom].AssetId) })
$ko = [math]::Round((($fichiers | ForEach-Object { (Get-Item $_.Fichier).Length } | Measure-Object -Sum).Sum) / 1KB)
Write-Host "$($fichiers.Count) FBX ($ko Ko), $($reste.Count) à publier ou à relire ($($fichiers.Count - $reste.Count) déjà publiés : jamais renvoyés). Groupe $GroupId."

function Ecrire-Chargeur {
    $lignes = @()
    $sansId = 0
    foreach ($f in $fichiers) {
        if (-not ($etat[$f.Nom] -and $etat[$f.Nom].AssetId)) { $sansId++; continue }
        $rac = ($f.Racines | ForEach-Object { "`"$_`"" }) -join ", "
        $lignes += "`t{ lot = `"$($f.Lot)`", id = $($etat[$f.Nom].AssetId), racines = { $rac } },"
    }
    if ($sansId -gt 0) {
        Write-Host "$sansId FBX sans ID : le chargeur n'est PAS écrit. Publie d'abord." -ForegroundColor Yellow
        return
    }
    $luau = @'
-- Zone 4 Préhistoire (MAP-011, 09/12), écrit par tools/clement/zones/publier_zone4_fbx.ps1 : à lancer en Edit dans le DEV (MCP ou barre de
-- commande), SANS Play. Charge les 4 FBX publiés au nom du groupe dans Workspace/ENV_Z4_Import_<Lot>, comme l'aurait fait l'Importateur 3D.
-- Chaque racine attendue doit être un Model portant son nom : une racine arrivée en MeshPart ou en Folder est mise dans un Model de ce nom.
-- Tout script trouvé est retiré (il ne devrait y en avoir aucun : FBX de notre Blender). Toutes les pièces sont ancrées. Aucun tag, aucun
-- Highlight. Rejouable : un ENV_Z4_Import_<Lot> déjà là est remplacé. Ne touche ni à la map, ni aux 4 dossiers d'Ironix.
local LOTS = {
__LIGNES__
}
local IS = game:GetService("InsertService")
local out = {}
local function note(s) table.insert(out, s) end
local okTotal = true
for _, L in LOTS do
	local nomC = "ENV_Z4_Import_" .. L.lot
	local ok, src = pcall(function() return IS:LoadAsset(L.id) end)
	if not ok or not src then
		note(("%s : asset %d introuvable (%s)"):format(L.lot, L.id, tostring(src)))
		okTotal = false
		continue
	end
	local old = workspace:FindFirstChild(nomC)
	if old then old:Destroy() end
	local c = Instance.new("Model")
	c.Name = nomC
	for _, ch in src:GetChildren() do ch.Parent = c end
	src:Destroy()
	local scripts = 0
	for _, d in c:GetDescendants() do
		if d:IsA("LuaSourceContainer") then scripts += 1; d:Destroy() end
	end
	local manquent, enveloppes, mp = {}, 0, 0
	for _, r in L.racines do
		local x = c:FindFirstChild(r, true)
		if not x then
			table.insert(manquent, r)
		elseif not x:IsA("Model") then
			local m = Instance.new("Model")
			m.Name = r
			m.Parent = x.Parent
			if x:IsA("BasePart") then
				x.Parent = m
			else
				for _, ch in x:GetChildren() do ch.Parent = m end
				x:Destroy()
			end
			enveloppes += 1
		end
	end
	for _, d in c:GetDescendants() do
		if d:IsA("BasePart") then d.Anchored = true; mp += 1 end
	end
	c.Parent = workspace
	local cf, size = c:GetBoundingBox()
	note(("%s : %d pièces, boîte %.1f x %.1f x %.1f, racines %d/%d%s%s%s"):format(nomC, mp, size.X, size.Y, size.Z,
		#L.racines - #manquent, #L.racines,
		(#manquent > 0) and (" ; MANQUENT : " .. table.concat(manquent, ", ")) or "",
		(enveloppes > 0) and (" ; " .. enveloppes .. " racine(s) mises dans un Model") or "",
		(scripts > 0) and (" ; " .. scripts .. " SCRIPT(S) RETIRÉ(S), à signaler au Chef") or ""))
	if #manquent > 0 then okTotal = false end
end
note(okTotal and "OK : les 4 lots sont dans Workspace, prêts pour zone4_02 à 06." or "ARRÊT : un lot ou des racines manquent, ne pas lancer zone4_02 à 06, prévenir le Chef.")
return table.concat(out, "\n")
'@
    $luau = $luau.Replace("__LIGNES__", ($lignes -join "`n"))
    $sortie = Join-Path $Racine "charger_zone4_maillages.luau"
    [IO.File]::WriteAllText($sortie, $luau, [Text.UTF8Encoding]::new($false))
    Write-Host "Chargeur écrit : $sortie (à lancer en Edit dans le DEV)." -ForegroundColor Green
}

if ($VerifierSeulement) {
    Write-Host "Vérification seule : rien n'est envoyé, aucune clé demandée." -ForegroundColor Cyan
    foreach ($f in $reste) { Write-Host ("  à envoyer : {0}  ({1} Ko)" -f $f.Nom, [math]::Round((Get-Item $f.Fichier).Length / 1KB)) }
    Ecrire-Chargeur
    exit 0
}
if ($reste.Count -eq 0) { Write-Host "Tout est déjà publié. IDs dans $Csv" -ForegroundColor Green; Ecrire-Chargeur; exit 0 }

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
            return $r.response.assetId
        }
    }
    return $null
}

function Noter($f, [string]$assetId, [string]$opId) {
    $etat[$f.Nom] = [pscustomobject]@{ Type = $f.Type; Nom = $f.Nom; Fichier = (Split-Path $f.Fichier -Leaf); AssetId = $assetId; Operation = $opId }
    $etat.Values | Sort-Object Nom | Export-Csv $Csv -NoTypeInformation -Encoding utf8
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
    $envoyes++
    if (-not $rep.IsSuccessStatusCode) {
        Write-Host "ERREUR $($f.Nom) : $([int]$rep.StatusCode) $txt" -ForegroundColor Red
        Write-Host "Arrêt : rien d'autre n'est envoyé. Le CSV garde ce qui est déjà publié." -ForegroundColor Red
        break
    }
    $opId = (($txt | ConvertFrom-Json).path -split '/')[-1]
    Noter $f "" $opId
    $assetId = Lire-Operation $opId
    if ($assetId) { Noter $f $assetId $opId; Write-Host "OK $($f.Type) $($f.Nom) -> $assetId" -ForegroundColor Green }
    else { Write-Host "en attente : $($f.Nom) ($opId), relance la même commande plus tard (rien ne sera renvoyé)" -ForegroundColor Yellow }
}
$client.Dispose()
$cle = $null
Write-Host "IDs notés dans $Csv"
Ecrire-Chargeur
