#!/usr/bin/env bash
# Banc fidelitemonde (audit copie conforme du 15/12, Cantin ; docs/claude/notes/2026-12-15_audit-copie-conforme.md, parties B
# et C ; Features.ProtoFidelityWorld / ProtoFidelityWorldDev) : trois effets du monde repris des prototypes validés de Clément.
#   antivol  vrai Unbox/AntiTheftChains (faux Roblox monde.luau) : badge collé à l'objet posé dont les pièces sont en
#            CanQuery = false (rayon qui touche ses pièces, CanQuery rendu après), serveur UnboxService.prepare inchangé ;
#   vitre    vrais WindowService, WindowController, ShatterController (monde du banc a16, copie a44, dans le dépôt) : les
#            10 valeurs des paillettes d'un coup du prototype vitre_creuse_prototype.luau (118 à 127), 24 paillettes ;
#   tapis    vrai TreadmillFxController (monde.luau) : RunOnly, RunRate, StepEmit du Gold, éclat et pièce à chaque apparition
#            du gain (6 par crédit, 12 au rythme ×2, plafond 20 au téléphone), rien sans gain, tout rendu à l'arrêt.
# Passe allumée (on : ProtoFidelityWorld = true) et passe coupée (off : ProtoFidelityWorld = false, hors DEV, comme avant).
# Attentes en littéraux. Arbre d'avant (06c0523e) : rouge (interrupteur absent, badge flottant, valeurs d'avant).
#   bash run.sh [racine du dépôt]     VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
A16="$H/../notes/a44-banc/autres-bancs/a16-banc"
LABEL="banc fidelitemonde (effets du monde, copie conforme 15/12)"
for f in "$A16/stubs.luau" "$A16/tests.luau" "$A16/../../ext-carve.luau" "$H/monde.luau" "$H/antivol.luau" "$H/vitre.luau" "$H/tapis.luau"; do
	[ -f "$f" ] || { echo "$LABEL : fichier absent $f : 0 vérification(s), 1 échec(s)"; exit 1; }
done
if ! grep -qE "^\sProtoFidelityWorld = (true|false)," "$SRC/shared/Config/Features.luau"; then
	echo "$LABEL : Features sans ProtoFidelityWorld (arbre d'avant l'audit) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
src() { # SOURCES["chemin"] = contenu (CR retirés), ProtoFidelityWorld allumé si $2 = on, coupé sinon
	local c
	c=$(tr -d '\r' < "$SRC/$1")
	if [ "$1" = "shared/Config/Features.luau" ]; then # 22/12 : vaut true partout depuis PROD = DEV (Cantin 17/12, f0cd3ef2) : posé dans les deux passes
		c=$(printf '%s' "$c" | sed -E "s/^\tProtoFidelityWorld = (true|false),$/\tProtoFidelityWorld = $([ "$2" = on ] && echo true || echo false),/")
	fi
	printf 'SOURCES["%s"] = [==========[\n%s\n]==========]\n' "$1" "$c"
}
sources_all() {
	(cd "$SRC" && find $2 -name '*.luau' 2>/dev/null | sort) | while read -r f; do src "$f" "$1"; done
}
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total_checks=0
total_fails=0
run_one() { # nom mode fichier
	local W="$3" out line c f
	command -v cygpath >/dev/null 2>&1 && W="$(cygpath -w "$3")"
	out=$("$LUAU" "$W" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "  $1 $2 : arrêté avant la fin (erreur ci-dessus)"
		total_fails=$((total_fails + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|WARN" || true; fi
	c=$(printf '%s' "$line" | grep -oE '[0-9]+ vérification' | grep -oE '[0-9]+')
	f=$(printf '%s' "$line" | grep -oE '[0-9]+ échec' | grep -oE '[0-9]+')
	echo "  $1 $2 : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
}
for MODE in on off; do
	OUT="$TMP/antivol-$MODE.luau"
	{
		[ "${VERBOSE:-}" = "1" ] && echo "VERBOSE = true"
		echo "MODE = \"$MODE\""
		echo "SOURCES = {}"
		for f in shared/Config/Features.luau shared/Config/DeepFreeze.luau client/Controllers/Unbox/AntiTheftChains.luau server/Services/UnboxService.luau; do src "$f" "$MODE"; done
		tr -d '\r' < "$H/monde.luau"
		tr -d '\r' < "$H/antivol.luau"
	} > "$OUT"
	run_one antivol "$MODE" "$OUT"

	OUT="$TMP/tapis-$MODE.luau"
	{
		[ "${VERBOSE:-}" = "1" ] && echo "VERBOSE = true"
		echo "MODE = \"$MODE\""
		echo "SOURCES = {}"
		for f in shared/Config/Features.luau shared/Config/DeepFreeze.luau shared/Config/Music.luau shared/Config/Settings.luau shared/Config/TreadmillFX.luau shared/TreadmillRhythm.luau shared/PerfLite.luau client/Controllers/TreadmillFxController.luau; do src "$f" "$MODE"; done
		tr -d '\r' < "$H/monde.luau"
		tr -d '\r' < "$H/tapis.luau"
	} > "$OUT"
	run_one tapis "$MODE" "$OUT"

	OUT="$TMP/vitre-$MODE.luau"
	{
		[ "${VERBOSE:-}" = "1" ] && echo "VERBOSE = true"
		echo "VITRE_MODE = \"$MODE\""
		# Le journal des Emit garde aussi l'émetteur (pour lire ses propriétés).
		tr -d '\r' < "$A16/stubs.luau" | sed 's/^\ttable.insert(EMIT_LOG, {$/\ttable.insert(EMIT_LOG, { emitter = self,/'
		tr -d '\r' < "$A16/../../ext-carve.luau"
		sources_all "$MODE" "shared server/Services/WindowService.luau client/Controllers/WindowController.luau client/Controllers/ShatterController.luau"
		tr -d '\r' < "$A16/tests.luau" | awk '/^-+ démarrage$/ { exit } { print }'
		tr -d '\r' < "$H/vitre.luau"
	} > "$OUT"
	run_one vitre "$MODE" "$OUT"
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
[ "$total_fails" -eq 0 ] && [ "$total_checks" -gt 0 ]
