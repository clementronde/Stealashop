#!/usr/bin/env bash
# Banc l796v3 (13/12, L-796 v3 de Clément, OBJ-019 : la Fortune Vault se casse en entier ; Features.FortuneVaultBreak).
#   coffre : vrais FortuneTowerService et WindowService (serveur), WindowController et ShatterController (client) sur le faux
#            Roblox et le monde du banc a16 (copie a44, dans le dépôt), comme vitres889. Serveur : BreaksAway caché à
#            l'ouverture (pièces, image, écran, lumière). Client : 9 éclats du WindowFractured à UseDir posés à leur place,
#            BrokenTransparency lue, départ par Wave (0 / 0,3 / 0,55 / 0,8 s), direction Dir tournée par le coffre (posé à 90°),
#            Dir fausse retournée (jamais vers le centre), Lift, couchés, fondu, détruits à 3,3 s, un son Vault_Break, poussière
#            à chaque temps, version légère (un sur deux), ouverture apprise trop tard, repli sans UseDir ni BreaksAway.
# Passe allumée (on : FortuneVaultBreak = true) et passe coupée (off : fichiers tels quels, hors DEV, comme avant).
# Attentes en littéraux. Arbre d'avant L-796 v3 : rouge (interrupteur absent).
# Trois ajouts au faux Roblox du banc a16, à la volée (le fichier n'est pas modifié) : service ServerStorage (lu par
# FortuneTowerService), propriété Model.ModelStreamingMode (écrite à l'apparition du coffre) et CollectionService:RemoveTag
# (WindowService.RemoveTarget).
#   bash run.sh [racine du dépôt]     VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
A16="$H/../notes/a44-banc/autres-bancs/a16-banc"
LABEL="banc l796v3 (Fortune Vault qui se casse en entier, L-796 v3)"
for f in "$A16/stubs.luau" "$A16/tests.luau" "$A16/../../ext-carve.luau" "$H/coffre.luau"; do
	[ -f "$f" ] || { echo "$LABEL : fichier absent $f : 0 vérification(s), 1 échec(s)"; exit 1; }
done
sources() {
	(cd "$SRC" && find $1 -name '*.luau' 2>/dev/null | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total_checks=0
total_fails=0
for MODE in on off; do
	OUT="$TMP/coffre-$MODE.luau"
	{
		echo "COFFRE_MODE = \"$MODE\""
		tr -d '\r' < "$A16/stubs.luau" \
			| sed -e 's/^\t\tSoundService = SoundServiceStub,$/\t\tSoundService = SoundServiceStub,\n\t\tServerStorage = service("Folder"),/' \
				-e 's/return { PrimaryPart = NONE, WorldPivot = CFrame.identity }/return { PrimaryPart = NONE, WorldPivot = CFrame.identity, ModelStreamingMode = NONE }/'
		cat "$A16/../../ext-carve.luau"
		sources "shared server/Services/WindowService.luau server/Services/FortuneTowerService.luau client/Controllers/WindowController.luau client/Controllers/ShatterController.luau"
		cat <<'EOF'
do
	local src = SOURCES["shared/Config/Features.luau"]
	assert(src and string.find(src, "\tFortuneVaultBreak = false,\n", 1, true), "Features sans FortuneVaultBreak (avant L-796 v3)")
	if COFFRE_MODE == "on" then
		SOURCES["shared/Config/Features.luau"] = string.gsub(src, "\tFortuneVaultBreak = false,\n", "\tFortuneVaultBreak = true,\n")
	end
end
-- RemoveTag (WindowService.RemoveTarget, absent du faux Roblox du banc a16) : retiré de la liste des tags.
CollectionServiceStub.RemoveTag = function(_, inst, tag)
	CollectionServiceRemoved(inst, tag)
end
SOURCES["server/Services/NightCycleService.luau"] = [[
local N = {}
function N.OnPhaseChanged(_fn) end
function N.GetPhase() return "Day" end
function N.GetPhaseEndsAt() return 1e9 end
return N
]]
EOF
		tr -d '\r' < "$A16/tests.luau" | awk '/^-+ démarrage$/ { exit } { print }'
		tr -d '\r' < "$H/coffre.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "([0-9]+) vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "  coffre $MODE : arrêté avant la fin (erreur ci-dessus)"
		total_fails=$((total_fails + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	c=$(printf '%s' "$line" | grep -oE '[0-9]+ vérification' | grep -oE '[0-9]+')
	f=$(printf '%s' "$line" | grep -oE '[0-9]+ échec' | grep -oE '[0-9]+')
	echo "  coffre $MODE : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
