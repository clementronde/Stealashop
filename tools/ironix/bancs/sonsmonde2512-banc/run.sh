#!/usr/bin/env bash
# Banc sonsmonde2512 (L-1057, Clément 25/12 ; Features.MomentSounds) : les sons des moments muets du braquage, du duel, de la nuit et
# du monde. Vrais contrôleurs et vrai Shared/MomentSounds, sur les faux Roblox des bancs voisins :
#   duel      (monde de duel2412) vrais LockTrapService, PvPService, LockDuelController ; vu par la voleuse, le propriétaire, un tiers ;
#   nuit      (l898, partie hud) vrai HudController ;            vigile   (vigiles2212) vrai GuardLifeController ;
#   alarme    (l796v3) vrais WindowController, ShatterController, TheftAlertController et ShopAlarmController (Clément 26/12 :
#             à la boutique du joueur braqué, plus dans la rue ; et la sonnerie cassée de la nuit) ;
#   mut-<nom>  une règle de l'alarme cassée : au moins un échec attendu ;
#   ouvriers  (ouvriers2212) vrai WindowRepairController, Cadence et Ouvriers de Clément ;
#   source    simples lignes d'appel : quêtes de nuit, Fortune Vault, pièges.
# Chaque partie : « pose » (sons posés, interrupteur allumé), « absent » (sons pas posés), « coupe » (posés, MomentSounds coupé).
# Ne démontre pas : le choix, le volume et la portée des sons (Clément).
#   bash run.sh [racine du dépôt] [parties…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
B="$H/.."
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; ROOT="${ROOT%/src}"; shift || true
SRC="$ROOT/src"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc sonsmonde2512 (sons du braquage, du duel, de la nuit et du monde)"
N="${NOTES_BANCS:-}"
if [ -z "$N" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && N="$d"; done
fi
A32="$N/a37-banc/autres-bancs/a32-banc"
[ -f "$A32/setup.luau" ] || { echo "$LABEL : mise en place d'a32 introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
total=0; fails=0
sources() { # <src> <fichiers…> ; gardé d'un mode à l'autre
	local s="$1" k p; shift
	k="$T/src.$(printf '%s ' "$s" "$@" | cksum | cut -d" " -f1)"
	p="$k.$BASHPID" # chaque passe écrit la sienne : elles tournent ensemble
	[ -f "$k" ] || (cd "$s" && find "$@" -name '*.luau' 2>/dev/null | grep -v SurfacesZ4 | sort) | awk -v root="$s" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }' > "$p"
	[ ! -f "$p" ] || mv "$p" "$k"
	cat "$k"
}
# Interrupteurs lus par le faux Roblox : set <Nom> <true|false>…
set_features() {
	echo 'do local k = "shared/Config/Features.luau"'
	while [ $# -gt 0 ]; do echo "do local s, c = string.gsub(SOURCES[k], '\\n\\t$1 = %a+,', '\\n\\t$1 = $2,') assert(c == 1, '$1') SOURCES[k] = s end"; shift 2; done
	echo 'end'
}
moments() { if [ "$1" = coupe ]; then set_features MomentSounds false MomentSoundsDev false; else set_features MomentSounds true MomentSoundsDev true; fi; }
# Interrupteurs d'avant la sortie, comme duel2412 et l898 (ces faux Roblox les supposent).
ancien() {
	[ -d "$T/ancien" ] && return
	mkdir -p "$T/avant/tools/ironix"; cp -r "$SRC" "$T/avant/src"
	cp "$ROOT"/tools/ironix/sortie-v1-candidate.changements.tsv "$T/avant/tools/ironix/" 2>/dev/null
	echo 'cp -r "$1/src" "$2"' > "$T/copie.sh"
	bash "$N/sortie-lot1-banc/coupe.sh" "$T/copie.sh" "$T/avant" "$T/ancien" > /dev/null
}
entete() { echo "MODE = \"$1\""; echo "VOIT = \"${2:-}\""; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"; }
duel() { # <mode> <qui regarde>
	ancien
	local s=server/Services c=client/Controllers
	entete "$1" "$2"; echo 'SCENARIO = "sons"'
	cat "$A32/stubs.luau" "$A32/ext29.luau" "$A32/ext32.luau" "$A32/../stub-anticheat.luau"
	sources "$T/ancien" shared $c/UI $s/{TheftAlert,PvP,Bat,Stats,Display,Plot,Window,Carry,SkillTree,GlassThrow,LockTrap}Service.luau $s/PvP/BatRewind.luau $c/{LockTrap,LockDuel,TheftAlert,Bat,ShelfBox}Controller.luau
	moments "$1"
	cat "$A32/setup.luau"
	tr -d '\r' < "$B/duel2412-banc/tests.luau" | awk '/^if PLAY == "voleur" or PLAY == "avant" then/ { exit } { print }' | sed 's/^local VIEWER = .*/local VIEWER = ({ voleuse = eve, proprio = ada, tiers = bob })[VOIT]/'
	cat "$H/commun.luau" "$H/duel.luau"
}
nuit() {
	ancien
	local n="$B/notes" h="$B/notes/a126-banc/autres-bancs/a21-hud"
	entete "$1"; echo 'SCENARIO = "sons"'
	sed 's/^\tInputEnded = true,/&\n\tEnded = true,/' "$h/stubs.luau" # Sound.Ended, absent de ce faux Roblox
	cat "$n/a62-banc/autres-bancs/ext-motion.luau"
	sources "$T/ancien" shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/SkyController.luau
	moments "$1"
	cat "$n/a165-banc/autres-bancs/a149/hud-stub.luau"
	# remote ReturnToBase retiré par a438 : plus rien à écouter (même correctif que l898)
	sed -n '16,120p' "$h/tests.luau" | perl -0 -pe 's/\nNetS\.Server\.ReturnToBase:Connect\(function\(player\)\n\tif player == P1 then\n\t\tpressed \+= 1\n\tend\nend\)\n/\n/'
	cat "$H/commun.luau" "$H/nuit.luau"
}
vigile() {
	local a="$N/a71-banc/autres-bancs/a42-banc" f="$N/a71-banc/autres-bancs/a68-banc" v="$B/vigiles2212-banc" c=client/Controllers
	entete "$1"
	cat "$f/stubs.luau"
	sources "$SRC" shared $c/UI $c/{ChaseFeel,Chase,Witness,GuardLife}Controller.luau
	moments "$1"
	echo "LIFE_ON, SON_ON, ACCESSOIRES = true, false, true"
	echo 'function fmt(v) return tostring(v) end'
	cat "$v/pre.client.luau" "$a/setup.luau" "$f/common.luau"
	awk '/^section\("A\. / { exit } { print }' "$v/tests.client.luau"
	cat "$H/commun.luau" "$H/vigile.luau"
}
# Une règle de ShopAlarmController cassée dans la copie du faux Roblox.
mutant() {
	local a b
	case "$1" in
	sansfin) a='now >= ring.StopAt or ' b='' ;;
	sansfrappe) a=' and player:GetAttribute(STUN) == nil' b='' ;;
	partout) a='if bounds == nil or not near(bounds) then' b='if bounds == nil then' ;;
	sansfondu) a='task.delay(FADE, function()' b='task.delay(0, function()' ;;
	double) a='if rings[plot] then' b='if false then' ;;
	esac
	echo "do local k, a, b = 'client/Controllers/ShopAlarmController.luau', [[$a]], [[$b]] local i, j = string.find(SOURCES[k], a, 1, true) assert(i, 'mutant pas posé') SOURCES[k] = string.sub(SOURCES[k], 1, i - 1) .. b .. string.sub(SOURCES[k], j + 1) end"
}
MUTANTS="sansfin sansfrappe partout sansfondu double"
alarme() {
	local a="$B/notes/a44-banc/autres-bancs/a16-banc"
	entete "$1"
	perl -0 -pe 's/(taskLib\.delay\(0\.5, function\(\)\r?\n\t\tif not rawget\(self, "_destroyed"\))/$1 and not self.Looped/ or die "Ended"; s/\n\t\tLayoutOrder = 0,/$&\n\t\tActive = false,/ or die "Active"; s/\n\tWeldConstraint = function\(\)/\n\tUITextSizeConstraint = function() return { MaxTextSize = 100, MinTextSize = 1 } end,$&/ or die "UITextSizeConstraint"; s/FieldOfView = 70 \}/FieldOfView = 70, CameraType = Enum.CameraType.Custom }/ or die "CameraType"; s/(\n\tHighlight = function\(\)\r?\n?\t*\s*return \{)/$1 DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,/' "$a/stubs.luau" # un son en boucle ne finit pas ; Active, lu par l'alerte de vol
	cat "$a/../../ext-carve.luau"
	sources "$SRC" shared server/Services/WindowService.luau client/Controllers/UI client/Controllers/{Window,Shatter,TheftAlert,ShopAlarm}Controller.luau
	moments "$1"
	[ -z "${2:-}" ] || mutant "$2"
	awk '/^-+ démarrage$/ { exit } { print }' "$a/tests.luau"
	cat "$H/commun.luau" "$H/alarme.luau"
}
ouvriers() {
	local c=client/Controllers
	entete "$1"; echo 'SMASH_PASS = "client"'
	cat "$N/a150-banc/autres-bancs/a53-banc/stubs.luau"
	sources "$SRC" shared $c/StoreSmash $c/ShelfOpen/V29 $c/StoreSmashController.luau $c/WindowRepairController.luau server/Services/StoreSmashService.luau
	moments "$1"
	set_features WindowRepairWorkers true WindowRepairWorkersDev true
	awk '/^-+ Volume : courbe et/ { exit } { print }' "$B/l953casse-banc/tests.luau"
	tr -d '\r' < "$B/ouvriers2212-banc/client.luau" | awk '/^if ON then$/ { exit } { print }'
	cat "$H/commun.luau" "$H/ouvriers.luau"
}
JOUES=""
jouer() { # <nom> <fonction> <mode> [qui] : quatre à la fois ; lu par `releve`
	case "$2" in duel | nuit) ancien ;; esac
	while [ "$(jobs -rp | wc -l)" -ge 4 ]; do wait -n; done
	{
		"$2" "$3" "${4:-}" | tr -d '\r' > "$T/$1.luau"
		timeout 120 "$LUAU" "$(cygpath -w "$T/$1.luau")" > "$T/$1.out" 2>&1
	} &
	JOUES="$JOUES $1"
}
releve() { # <nom>
	local out line c f
	out=$(cat "$T/$1.out")
	case "$1" in alarme-mut-*)
		total=$((total + 1))
		if printf '%s\n' "$out" | grep -q "ÉCHEC" && printf '%s\n' "$out" | grep -q "^SONS "; then echo "  $1 : rouge comme attendu"; else echo "  ÉCHEC $1 : resté vert ou arrêté"; fails=$((fails + 1)); fi
		return ;;
	esac
	line=$(printf '%s\n' "$out" | grep -oE "SONS [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | grep -v PRINT | tail -15; echo "  $1 : ÉCHEC, arrêté avant la fin"; fails=$((fails + 1)); return; fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC" || true; fi
	c=$(printf '%s' "$line" | cut -d' ' -f2); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $1 : $c contrôles, $f raté(s)"; total=$((total + c)); fails=$((fails + f))
}
contient() { # <fichier> <expression perl, sur tout le fichier> <texte>
	total=$((total + 1))
	if perl -0777 -ne 's/\r//g; exit(/'"$2"'/s ? 0 : 1)' "$SRC/client/Controllers/$1"; then [ "${VERBOSE:-}" = 1 ] && echo "  ok   $3"; else echo "  ÉCHEC $3"; fails=$((fails + 1)); fi
}
for part in ${*:-duel nuit vigile alarme ouvriers source}; do
	case "$part" in
	duel)
		for who in voleuse proprio tiers; do jouer "duel-pose-$who" duel pose $who; done
		jouer duel-absent duel absent voleuse; jouer duel-coupe duel coupe voleuse ;;
	source)
		contient NightQuestController.luau 'BAND_SOUNDS: \{ \[string\]: string \} = \{ DawnWon = "NightQuest_Win", DawnLost = "NightQuest_Lose" \}' "un son par bandeau de l'aube"
		contient NightQuestController.luau 'HudMask\.SetShown\(gui, true\)\n\t\tif moments and BAND_SOUNDS\[name\] then\n\t\t\tmoments\.Play\(BAND_SOUNDS\[name\]\)' "joué quand le bandeau se montre"
		contient FortuneTowerController.luau 'moments\.Has\("Vault_Land"\) then\n\t\tmoments\.Play\("Vault_Land", base\)\n\t\treturn\n\tend.{0,160}MarkerSounds\.play\(FortuneTower\.Cutscene\.ImpactSound, base\)' "Vault_Land remplace le son du camion, qui reste sans lui"
		contient StoreHazardController.luau 'sound:Play\(\)\n\telseif moments and name == "WarnSound" then\n\t\tmoments\.Play\("Hazard_Warn", piece\.Box\)' "Hazard_Warn à l'annonce, sauf WarnSound dans la pièce" ;;
	*) for m in pose absent coupe; do jouer "$part-$m" "$part" "$m"; done
		[ "$part" != alarme ] || for m in $MUTANTS; do jouer "alarme-mut-$m" alarme pose "$m"; done ;;
	esac
done
wait
for name in $JOUES; do releve "$name"; done
echo "$LABEL : $total vérification(s), $fails échec(s)"
exit $((fails > 0))
