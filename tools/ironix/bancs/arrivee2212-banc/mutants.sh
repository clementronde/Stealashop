#!/usr/bin/env bash
# Mutants du banc arrivee2212 : un défaut par règle, sur une copie de src ; chacun doit rendre le banc rouge.
#   bash mutants.sh [racine du dépôt] [n° du mutant…]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"
shift || true
ONLY=" $* "
B=first/LoadingBreak.luau C=first/LoadingConfig.luau S=first/LoadingScreen.local.luau A=server/Services/ArrivalService.luau
# nom | fichier | texte exact | remplacement
MUTANTS=(
	"casse trop tôt (70 %)|$C|At = 0.9,|At = 0.7,"
	"animation lancée trop tard|$C|AnimationDelay = 0.4,|AnimationDelay = 0.8,"
	"vitesse de l'animation|$C|AnimationSpeed = 1.25,|AnimationSpeed = 1,"
	"tous les morceaux au 1er coup|$B|shard.Drop == impacts and shard.Drop < 3|shard.Drop >= impacts"
	"fissures toutes au 1er coup|$B|shard.Crack <= impacts|shard.Crack <= 2"
	"illustration pas cachée|$B|for _, name in { \"Hero\", \"Cracks\" } do|for _, name in { \"Cracks\" } do"
	"fond pas transparent|$B|root.BackgroundTransparency = 1|root.BackgroundTransparency = 0"
	"mains inversées|$B|{ { \"LeftHand\" }, { \"RightHand\" },|{ { \"RightHand\" }, { \"LeftHand\" },"
	"rang des prises|$B|shard.Rank == grabs and|shard.Rank >= 1 and"
	"morceau jamais lâché|$B|if shard.Rank == releases then|if shard.Rank == 9 then"
	"derniers morceaux trop tôt|$C|DropAfter = 0.27,|DropAfter = 0,"
	"demi-tour trop tôt|$C|TurnAfter = 0.43,|TurnAfter = 0.1,"
	"demi-tour trop long|$C|TurnTime = 1.2,|TurnTime = 1.6,"
	"dernière pose perdue|$C|HoldBeforeEnd = 0.15,|HoldBeforeEnd = -1,"
	"départ de la caméra sans les 10 degrés|$C|FrontAngle = 10,|FrontAngle = 0,"
	"taille à l'écran pas suivie|$B|local h = h0 + (h1 - h0) * u|local h = h0 + (h1 - h0) * u * u"
	"visée pas décalée|$B|yaw * (1 - pose.Eased)|0 * yaw"
	"visée décalée à la fin aussi|$B|yaw * (1 - pose.Eased)|yaw"
	"caméra pas rendue|$B|camera.CameraType = Enum.CameraType.Custom|camera.CameraType = Enum.CameraType.Scriptable"
	"champ pas rendu|$B|camera.FieldOfView = cameraFov|camera.FieldOfView = 40"
	"HUD pas rendu|$B|hudMask.Pop(MASK_KEY)|hudMask = nil"
	"HUD pas caché|$B|hudMask.Push(MASK_KEY, { KeepScreens = {} })|hudMask = hudMask"
	"vrai personnage pas caché|$B|			hideCharacter()|"
	"vrai personnage pas rendu|$B|inst[before.Property] = before.Value|inst = inst"
	"copie avec ses scripts|$B|local REMOVED = { \"LuaSourceContainer\", |local REMOVED = { "
	"copie avec ce qu'il porte|$B|if not isAny(child, KEPT) then|if false then"
	"copie avec ses tags|$B|CollectionService:RemoveTag(copy, tag)|copy = copy"
	"copie qui gêne|$B|inst.CanCollide = false|inst.CanCollide = true"
	"Archivable pas remis|$B|character.Archivable = archivable|character.Archivable = true"
	"recule dans une caisse|$B|			if part.CanCollide then|			if false then"
	"recule dans le vide|$B|if here == nil or there == nil or math.abs(here - there) > B.GroundStep then|if false then"
	"ne recule pas|$B|character:PivotTo(character:GetPivot() - forward * back)|character = character"
	"mort ou déplacement ignorés|$B|		if displaced() then|		if false then"
	"erreur avalée|$B|warn(\`[LoadingBreak] séquence arrêtée : {err}\`)|do return end"
	"avatar pas chargé accepté|$B|if not player:HasAppearanceLoaded() and player:GetAttribute(B.AvatarAttribute) ~= true then|if false then"
	"avatar connu du serveur ignoré|$B| and player:GetAttribute(B.AvatarAttribute) ~= true|"
	"textures de l'avatar pas attendues|$B|if not avatarReady then|if false then"
	"zone pas attendue|$B|elseif streams < 2 then|elseif false then"
	"images en échec acceptées|$B|				if failed then|				if false then"
	"animation pas chargée acceptée|$B|elseif track.Length <= 0 then|elseif false then"
	"vue murée acceptée|$B|return if blocked then \"vue de face cachée\" else nil|return nil"
	"sans sol accepté|$B|or groundUnder(position) == nil|"
	"animations réduites ignorées|$B|if calm or type(seen)|if type(seen)"
	"attribut absent pris pour déjà vu|$B|or type(seen) ~= \"boolean\" |"
	"attend sans fin|$C|PrepareWait = 2.5,|PrepareWait = 60,"
	"murs traversés par la caméra|$B|		if open < distance then|		if false then"
	"marqueur manquant : jamais fini|$B|				if turnAt == nil then|				if false then"
	"garde-fou absent|$S|	guardArmed = true|	do return end"
	"garde-fou trop long|$C|Guard = 9,|Guard = 30,"
	"SKIP caché pendant la séquence|$S|						skip.Visible = true|						skip.Visible = skip.Visible"
	"SKIP en fondu long|$S|finish(Config.Break.LeaveFade, true)|close()"
	"SKIP pas compté comme vu|$B|(impacts > 0 or skipped)|(impacts > 0)"
	"SKIP effacé avec l'écran|$S|table.insert(keep, skip)|keep = keep"
	"LoadingDone avant la remise|$S|	if arrival ~= nil then
		pcall(arrival.Restore, skipped)|	markDone()
	if arrival ~= nil then
		pcall(arrival.Restore, skipped)"
	"écran fermé deux fois|$S|local function finish(fadeTime: number, skipped: boolean)
	if closed then
		return
	end|local function finish(fadeTime: number, skipped: boolean)"
	"protection jusqu'à la fin du film|$S|	armGuard()
	signalShield()|	armGuard()"
	"ferme sous la séquence à 100 %|$S|		if arrivalTakesOver() then|		if arrivalTakesOver() and false then"
	"vitre préchargée quand même|$S|	shards.Parent = nil|	shards.Parent = root"
	"interrupteur ignoré|$S|.On(\"LoadingBreak\") ~= true|.On(\"LoadingBreak\") == nil"
	"casse à la première visite seulement|$B|		return \"first\"|		return if seen then \"later\" else \"first\""
	"pas prêt : pas de demi-tour|$B|				kind = \"later\"|				kind = \"none\""
	"déjà vue renvoyée à chaque visite|$B| and player:GetAttribute(B.SeenAttribute) ~= true then| then"
	"serveur : avatar annoncé à la première visite seulement|$A|	watchAvatar(player)|	if data.LoadingBreakSeen ~= true then watchAvatar(player) end"
	"demi-tour seul jamais joué|$B|elseif kind == \"later\" then|elseif kind == \"jamais\" then"
	"serveur : jamais écrit|$A|	data.LoadingBreakSeen = true|	data.LoadingBreakSeen = false"
	"serveur : réécrit à chaque appel|$A|or data.LoadingBreakSeen == true or|or"
	"serveur : écrit interrupteur coupé|$A| or not LiveFeatures.On(FEATURE) then| then"
	"serveur : attribut interrupteur coupé|$A|if data == nil or not LiveFeatures.On(FEATURE) then|if data == nil then"
	"serveur : avatar annoncé trop tôt|$A|if player:HasAppearanceLoaded() then|if true then"
)
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/base/src"
for f in $B $C $S $A first/LoadingFlow.luau shared/CameraWall.luau shared/Config/Features.luau shared/Net/Definitions.luau shared/Contract/Animations.luau shared/Contract/UI.luau server/Services/DataService.luau server/Packages/ProfileStore.luau; do
	mkdir -p "$TMP/base/src/$(dirname "$f")"
	tr -d '\r' < "$ROOT/src/$f" > "$TMP/base/src/$f"
done
one() {
	local n="$1" name file from to rest
	rest="${MUTANTS[$n]}"
	name="${rest%%|*}"; rest="${rest#*|}"
	file="${rest%%|*}"; rest="${rest#*|}"
	from="${rest%%|*}"; to="${rest#*|}"
	cp -r "$TMP/base" "$TMP/$n"
	FROM="$from" TO="$to" perl -0777 -i -pe 'BEGIN { $f = $ENV{FROM}; $t = $ENV{TO}; } $n = () = /\Q$f\E/g; s/\Q$f\E/$t/ if $n; END { exit($n ? 0 : 3) }' "$TMP/$n/src/$file" || { echo "INAPPLICABLE $n $name"; return; }
	if bash "$H/run.sh" "$TMP/$n" > "$TMP/$n.log" 2>&1; then echo "SURVIVANT $n $name"; else echo "rouge $n $name : $(grep -m1 -E 'ÉCHEC|ERREUR|rror' "$TMP/$n.log" | cut -c1-110)"; fi
	rm -rf "${TMP:?}/$n"
}
total=0
for n in "${!MUTANTS[@]}"; do
	[ "$ONLY" = "  " ] || case "$ONLY" in *" $n "*) ;; *) continue ;; esac
	one "$n" &
	total=$((total + 1))
	[ $((total % 4)) -eq 0 ] && wait
done | tee "$TMP/tout"
wait
echo "mutants arrivee2212 : $(grep -c '^rouge' "$TMP/tout") rouge(s), $(grep -cv '^rouge' "$TMP/tout") survivant(s) ou inapplicable(s)"
! grep -qv '^rouge' "$TMP/tout"
