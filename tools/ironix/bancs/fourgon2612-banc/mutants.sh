#!/usr/bin/env bash
# Mutants du banc fourgon2612 : un défaut par règle, sur une copie de src ; chacun doit rendre le banc rouge. Un à la fois.
#   bash mutants.sh [racine du dépôt] [n° du mutant…]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"
shift || true
ONLY=" $* "
A=server/Services/ArmoredVanService.luau T=client/Controllers/TruckSceneController.luau S=client/Controllers/Truck/Scene.luau P=client/Controllers/Truck/Shots.luau
# nom | scénario | fichier | texte exact | remplacement
MUTANTS=(
	"caméra immobile|scene|$S|		current.Carry = here - truck.Spawn.Position|		current.Carry = nil"
	"dernier plan immobile|scene|$P|carried(view.Plans[#view.Plans], carry)|carried(view.Plans[#view.Plans], nil)"
	"premier plan immobile|scene|$P|carried(view.Plans[1], carry)|carried(view.Plans[1], nil)"
	"fourgon absent attendu|scene|$S|(if event.Follow then here ~= nil else|(if event.Follow then true else"
	"écran du camion pas rendu|scene|$S|		table.insert(steps, undress)|		local _ = undress"
	"ombre du camion|scene|$S|	put(\"Scene.Banner.FaceIncoming.TitleShadow\", \"TextLabel\", \"Text\", words.Incoming)|"
	"rue pas vérifiée|scene|$T|show.Ready ~= position or not streetLoaded(position, event.Cut)|false"
	"le départ d'un autre coupe la scène|scene|$T|if here or owner == who then|if true then"
	"annonce sautée|scene|$A|	if #points < 2 then
		return spawnVan()|	if true then
		return spawnVan()"
	"scène du camion coupée par le fourgon|scene|$A|or Arrival.Safe.Active() then|then"
	"protection jamais donnée|scene|$A|	Arrival.Safe.Grant() -- avant|	-- avant"
	"protection sans fin|scene|$A|		Arrival.Step()
|"
	"protection du coffre retirée|scene|$A|	if os.clock() < Arrival.SafeUntil then|	if true then"
	"attributs oubliés|scene|$A|		setState(nil, nil)
		Arrival.Clear()
	end
	if not current.Done|		setState(nil, nil)
	end
	if not current.Done"
	"STOP pendant l'annonce ignoré|scene|$A|local waiting = Arrival.Waiting ~= nil|local waiting = false"
	"nuit pendant l'annonce ignorée|horaire|$A|if Arrival.Forced or streetOpen()|if true or streetOpen()"
	"coupé mais annoncé|coupe|$A|Arrival.Live.On(\"VanCutscene\") == true|true"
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
echo "mutants fourgon2612 : $total vérification(s), $((total - red)) échec(s)"
[ "$total" -gt 0 ] && [ "$total" = "$red" ]
