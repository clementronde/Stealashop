#!/usr/bin/env bash
# Mutants du banc vault2512 : un défaut par règle, sur une copie de src ; chacun doit rendre le banc rouge. Un à la fois.
#   bash mutants.sh [racine du dépôt] [n° du mutant…]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"
shift || true
ONLY=" $* "
F=server/Services/FortuneTowerService.luau A=server/Services/Truck/SceneSafe.luau C=client/Controllers/FortuneTowerController.luau
T=client/Controllers/TruckSceneController.luau S=client/Controllers/Truck/Scene.luau P=client/Controllers/Truck/Shots.luau
M=client/Controllers/Truck/CoffreArrivee.luau V=shared/Config/FortuneTower.luau E=server/Services/EventTopService.luau X=shared/Config/Features.luau
# nom | scénario | fichier | texte exact | remplacement
MUTANTS=(
	"module retouché|empreinte|$M|HAUT = 90|HAUT = 91"
	"bloc ADAPT non déclaré|empreinte|$M|-- FIN ADAPT|-- FIN ADAPT L-1050"
	"durée de la Config|module|$V|Length = 2.95|Length = 2.5"
	"allumé en PROD|module|$X|VaultCutscene = false,|VaultCutscene = true,"
	"coup accepté pendant la chute|scene|$F|and os.clock() < vault.HitFrom)|and false)"
	"coup jamais accepté|scene|$F|and os.clock() < vault.HitFrom)|)"
	"coup refusé trop tôt fini|scene|$F|HitFrom = if arriving then os.clock() + FortuneTower.Cutscene.Length|HitFrom = if arriving then os.clock() + 2"
	"zone en dur|scene|$F|Zone = zoneOf(instance) or zone|Zone = zone"
	"zone du modèle en dur|scene|$F|model:SetAttribute(ZONE_ATTRIBUTE, zone)|model:SetAttribute(ZONE_ATTRIBUTE, FortuneTower.Zone)"
	"place pas annoncée|scene|$F|	Workspace:SetAttribute(\"VaultPosition\", position)|"
	"attributs oubliés à la casse|scene|$F|	vault.State = \"Open\"
	Arrival.Clear()|	vault.State = \"Open\""
	"attributs oubliés à la fermeture|scene|$F|	current = nil
	Arrival.Clear()
	WindowService|	current = nil
	WindowService"
	"attributs oubliés, coffre retiré par un autre|scene|$F|			Arrival.Clear()
			return
		end
		Arrival.Refresh(now)|			return
		end
		Arrival.Refresh(now)"
	"arrivée pas arrêtée à la casse|scene|$F|	model:SetAttribute(ARRIVE_ENDS_AT_ATTRIBUTE, nil)|	local _ = 0"
	"protection jamais donnée|scene|$F|		Arrival.Safe.Grant(FortuneTower.Cutscene)|		local _ = 0"
	"protection donnée après|scene|$F|		Arrival.Safe.Grant(FortuneTower.Cutscene) -- avant l'annonce : un client occupé rend la sienne aussitôt
		Workspace:SetAttribute(\"VaultSpawnedAt\", serverNow)|		Workspace:SetAttribute(\"VaultSpawnedAt\", serverNow)
		Arrival.Safe.Grant(FortuneTower.Cutscene)"
	"protection sans fin|scene|$F|		Arrival.Safe.Step(now)|		local _ = 0"
	"protection du camion pour le coffre|scene|$A|	shown = show|	shown = nil"
	"STOP pendant l'annonce ignoré|scene|$F|if vault == nil and Arrival.Waiting ~= nil then|if false then"
	"annonce sautée|horaire|$F|	callVault(due, false)|	spawnVault(nil)"
	"une seconde de retard|horaire|$F|now < due - FortuneTower.Cutscene.AnnounceTime - TICK or|now < due or"
	"camion pendant l'annonce|horaire|$F|if not waiting.Forced and spawnBlocker() ~= nil then|if false then"
	"due et scène coupée : attend|horaire|$F|if Arrival.On() then math.max(due, now + FortuneTower.Cutscene.AnnounceTime) else due|math.max(due, now + FortuneTower.Cutscene.AnnounceTime)"
	"coupé mais joué|coupe|$F|and Arrival.Live.On(\"VaultCutscene\") == true|and true"
	"coupé, zone effacée|coupe|$E|if name == \"Zone\" and Workspace:GetAttribute(\"VaultPosition\") ~= nil then|if false then"
	"coffre immobile|scene|$C|		view.Step(t)|		local _ = t"
	"or jamais effacé|scene|$C|pcall(arrival.View.Fermer)|true, nil"
	"travail sans fin|scene|$C|		if t >= finish and arrival.Step then|		if false and arrival.Step then"
	"son sans fin de retard|scene|$C|if t < impact + FortuneTower.Cutscene.ImpactLate then|if true then"
	"barre pendant la chute|scene|$C|if maxHp <= 0 or arriving or|if maxHp <= 0 or"
	"ULTRA PERFORMANCE ignoré|scene|$C|(ok and touch) or Settings.UltraPerf(player)|(ok and touch)"
	"toucher ignoré|scene|$C|(ok and touch) or|false or"
	"coffre au sol la première image|scene|$C|	guarded() -- dès|	-- dès"
	"coffre en l'air cru absent|scene|$S| * Vector3.new(1, 0, 1)).Magnitude|).Magnitude"
	"coffre absent attendu|scene|$S|and not arrived(current.Event.Tag, truck.Spawn.Position)|and false"
	"plans du camion pour le coffre|scene|$S|			Cut = event.Cut,|"
	"choc du camion pour le coffre|scene|$S|			Impact = event.Impact,|			Impact = TRUCK.Impact,"
	"côté lu sur le repère|scene|$S|Side = event.Side or|Side ="
	"textes du camion pour le coffre|scene|$S|	if current.Event ~= TRUCK then|	if false then"
	"camion privé de ses textes|trace|$S|	if current.Event ~= TRUCK then|	if true then"
	"caméra pas rendue|scene|$S|live.CameraType = if|live.CameraType = if true then Enum.CameraType.Scriptable elseif"
	"retour du camion pour le coffre|scene|$P|view.Plans[#view.Plans].T + view.Cut.ReturnTime|view.Plans[#view.Plans].T + TRUCK_CUT.ReturnTime"
	"secousse du camion pour le coffre|module|$P|	local shake = view.Cut.Shake|	local shake = TRUCK_CUT.Shake"
	"rue jamais demandée|scene|$T|	if loaded(position, \"VaultPosition\", VAULT.StreamTime) then|	if true then"
	"rue pas vérifiée|scene|$T|vaultReady ~= position or|false or"
	"sol pas vérifié|scene|$T|or not streetLoaded(position, event.Cut)|"
	"scène gardée sans coffre|scene|$T|	vaultAt = nil
	Scene.Stop(\"Gone\")|	vaultAt = nil"
	"camion : rue du coffre|trace|$T|		ready = position|		vaultReady = position"
)
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/r"
cp -r "$ROOT/src" "$TMP/r/src"
find "$TMP/r/src" -name '*.luau' -exec sed -i 's/\r$//' {} +
one() {
	local n="$1" name file from to rest scenario
	rest="${MUTANTS[$n]}"
	name="${rest%%|*}"; rest="${rest#*|}"
	scenario="${rest%%|*}"; rest="${rest#*|}"
	file="${rest%%|*}"; rest="${rest#*|}"
	from="${rest%%|*}"; to="${rest#*|}"
	cp "$TMP/r/src/$file" "$TMP/sain"
	if ! FROM="$from" TO="$to" perl -0777 -i -pe 'BEGIN { $f = $ENV{FROM}; $t = $ENV{TO}; } $n = () = /\Q$f\E/g; s/\Q$f\E/$t/ if $n; END { exit($n ? 0 : 3) }' "$TMP/r/src/$file"; then
		echo "INAPPLICABLE $n $name"
	elif VITE=1 bash "$H/run.sh" "$TMP/r" "$scenario" > "$TMP/log" 2>&1; then
		echo "SURVIVANT $n $name"
	else
		echo "rouge $n $name : $(grep -m1 -E 'ÉCHEC|ERREUR|rror|arrêté' "$TMP/log" | sed 's/arrêté avant la fin/interrompu/' | cut -c1-120)"
	fi
	cp "$TMP/sain" "$TMP/r/src/$file"
}
for n in "${!MUTANTS[@]}"; do
	[ "$ONLY" = "  " ] || case "$ONLY" in *" $n "*) ;; *) continue ;; esac
	one "$n"
done | tee "$TMP/tout"
total=$(grep -c . "$TMP/tout") red=$(grep -c '^rouge' "$TMP/tout")
echo "mutants vault2512 : $total vérification(s), $((total - red)) échec(s)"
[ "$total" -gt 0 ] && [ "$total" = "$red" ]
