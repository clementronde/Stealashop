#!/usr/bin/env bash
# Banc fideliteb1 (16/12, chantier de fidélité, lot B1 : secousses, caméra et casse).
#   camera (F-026, Features.CameraShakeOwner) : vrais WindowService, WindowController, ShatterController, UI/LockpickSkin et
#          UI/CameraShake sur le faux Roblox et le monde du banc a16 (copie a44, dans le dépôt), avec une fausse caméra classique
#          de Roblox et une fausse cinématique : direction identique avant et après une casse, rien sur une caméra Scriptable,
#          secousse voulue du crochetage gardée, CAMERA SHAKE respecté ; appelants et priorité de CameraWall (texte).
#   eclats (F-028, Features.ShatterSubstep) : même casse à 60 puis à 20 images/s, même chemin des éclats en l'air.
#   gel    (F-027, Features.AnimFreezeFactor) : vrai AnimationController et vrai StrikeFeel sur un faux personnage : la vitesse
#          rendue après l'arrêt sur image est celle de son propriétaire (rythme du tapis), arrêts cumulés.
#   config (F-087 et les quatre interrupteurs) : ShopBuild.BuildClickSound, choix du son à chaque pièce (texte).
# Chaque partie à interrupteur : passe allumée (on) et passe coupée (off : X et XDev à false, comme avant).
# Attentes en littéraux. Arbre d'avant le lot B1 : rouge (dérive, secousse sur la cinématique, éclats ralentis, vitesse
# périmée, interrupteurs absents).
#   bash run.sh [racine du dépôt]     VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
A16="$H/../notes/a44-banc/autres-bancs/a16-banc"
LABEL="banc fideliteb1 (secousses, caméra et casse, lot B1)"
for f in "$A16/stubs.luau" "$A16/tests.luau" "$A16/../../ext-carve.luau"; do
	[ -f "$f" ] || { echo "$LABEL : fichier absent $f : 0 vérification(s), 1 échec(s)"; exit 1; }
done
sources() {
	(cd "$SRC" && find $1 -name '*.luau' 2>/dev/null | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
src() {
	printf 'local %s = [==========[\n' "$1"
	if [ -f "$SRC/$2" ]; then tr -d '\r' < "$SRC/$2"; else printf 'return nil -- ABSENT\n'; fi
	printf '\n]==========]\n'
}
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total_checks=0
total_fails=0
run_one() { # nom, fichier
	local name="$1" OUT="$2" out line c f
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "([0-9]+) vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "  $name : arrêté avant la fin (erreur ci-dessus)"
		total_fails=$((total_fails + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|dérive|écart|comparé" || true; fi
	c=$(printf '%s' "$line" | grep -oE '[0-9]+ vérification' | grep -oE '[0-9]+')
	f=$(printf '%s' "$line" | grep -oE '[0-9]+ échec' | grep -oE '[0-9]+')
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
}
# Features pour une passe : on = X à true ; off = X et XDev à false (coupé partout). Arbre sans X : tel quel (rouge).
features_patch() { # interrupteur, mode
	cat <<EOF
do
	local src = SOURCES["shared/Config/Features.luau"]
	if "$2" == "on" then
		src = string.gsub(src, "\t$1 = false,\n", "\t$1 = true,\n")
	else
		src = string.gsub(src, "\t$1Dev = true,\n", "\t$1Dev = false,\n")
	end
	SOURCES["shared/Config/Features.luau"] = src
end
EOF
}
WORLD="shared server/Services/WindowService.luau client/Controllers/WindowController.luau client/Controllers/ShatterController.luau client/Controllers/UI/CameraShake.luau"
for MODE in on off; do
	OUT="$TMP/camera-$MODE.luau"
	{
		echo "CAMERA_MODE = \"$MODE\""
		tr -d '\r' < "$A16/stubs.luau"
		tr -d '\r' < "$A16/../../ext-carve.luau"
		sources "$WORLD client/Controllers/UI/LockpickSkin.luau client/Controllers/GlassThrowController.luau client/Controllers/ShopBuildController.luau client/Controllers/CameraWallController.luau"
		features_patch CameraShakeOwner "$MODE"
		tr -d '\r' < "$A16/tests.luau" | awk '/^-+ démarrage$/ { exit } { print }'
		tr -d '\r' < "$H/camera.luau"
	} > "$OUT"
	run_one "camera $MODE" "$OUT"
done
for MODE in on off; do
	OUT="$TMP/eclats-$MODE.luau"
	{
		echo "ECLATS_MODE = \"$MODE\""
		tr -d '\r' < "$A16/stubs.luau"
		tr -d '\r' < "$A16/../../ext-carve.luau"
		sources "$WORLD"
		features_patch ShatterSubstep "$MODE"
		tr -d '\r' < "$A16/tests.luau" | awk '/^-+ démarrage$/ { exit } { print }'
		tr -d '\r' < "$H/eclats.luau"
	} > "$OUT"
	run_one "eclats $MODE" "$OUT"
done
for MODE in on off; do
	OUT="$TMP/gel-$MODE.luau"
	{
		echo "GEL_MODE = \"$MODE\""
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		src STRIKE_SOURCE shared/Anim/StrikeFeel.luau
		src ANIMFEEL_SOURCE shared/Config/AnimFeel.luau
		src FEAT_SOURCE shared/Config/Features.luau
		src FREEZE_SOURCE shared/Config/DeepFreeze.luau
		src ANIMS_SOURCE shared/Contract/Animations.luau
		src CTRL_SOURCE client/Controllers/AnimationController.luau
		tr -d '\r' < "$H/gel.luau"
	} > "$OUT"
	run_one "gel $MODE" "$OUT"
done
OUT="$TMP/config.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	src FEAT_SOURCE shared/Config/Features.luau
	src FREEZE_SOURCE shared/Config/DeepFreeze.luau
	src SHOPBUILD_SOURCE shared/Config/ShopBuild.luau
	src BUILD_SOURCE client/Controllers/ShopBuildController.luau
	tr -d '\r' < "$H/config.luau"
} > "$OUT"
run_one "config" "$OUT"
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
