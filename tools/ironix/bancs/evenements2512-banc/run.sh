#!/usr/bin/env bash
# Banc evenements2512 (L-1050, Clément 25/12) : les points des événements et des tapis, chacun allumé, coupé et avec ses mutants.
#   zones      11 et 12 (Features.EventZones) : la boule de DISCO d'une rue à l'autre, un météore par rue aux PV de sa zone (zones.sh)
#   pastilles  10 (Features.EventDisplay) : eventtop-banc, scénario 12
#   entree     14 (Features.EventDisplay) : hautecran-banc, parties « partage »
#   musique    15 (Features.EventDisplay) : MusicController et EventThemeController (musique.sh)
#   (17, Features.TreadmillNewLast : tapisneufs-banc, passe « last », lancé à part)
# Entrées du lanceur :
#   "evenements2512:$REPO/tools/ironix/bancs/evenements2512-banc/run.sh:$REPO"
#   "evenements2512mut:$REPO/tools/ironix/bancs/evenements2512-banc/mutants.sh:$REPO"
#   bash run.sh [racine du dépôt] [mutants]     VERBOSE=1 : lignes ok ; MESURE=1 : revenus, PV et rues tirées
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"
LABEL="banc evenements2512"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && { NOTES="$d"; break; }; done
fi
if ! grep -q "EventZones = " "$ROOT/src/shared/Config/Features.luau"; then echo "$LABEL : SAUTÉ (arbre d'avant EventZones), 0 vérification(s), 0 échec(s)"; exit 0; fi
total=0; failed=0
compte() { # <sortie d'un script> ; ligne « PARTIE » ou « N vérification(s), M échec(s) »
	printf '%s\n' "$1" | grep -v "^PARTIE"
	local line c f
	line=$(printf '%s\n' "$1" | grep -E "^PARTIE " | tail -1)
	if [ -n "$line" ]; then c=$(echo "$line" | cut -d' ' -f3); f=$(echo "$line" | cut -d' ' -f4)
	else
		line=$(printf '%s\n' "$1" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
		[ -z "$line" ] && { echo "  arrêté avant la fin"; line="1 vérification(s), 1 échec(s)"; }
		c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	fi
	total=$((total + c)); failed=$((failed + f))
}
if [ "${2:-}" = mutants ]; then
	LABEL="$LABEL (mutants)"
	compte "$(bash "$ME/zones.sh" "$ROOT/src" "$NOTES" mut-poids mut-repete mut-portee mut-tous mut-coffre mut-vide mut-force mut-plafond mut-faible mut-rues mut-suit mut-reflets mut-ballons)"
	compte "$(bash "$ME/musique.sh" "$ROOT/src" "$NOTES" mut-rang mut-doublon mut-retour mut-attente)"
	compte "$(bash "$ME/../hautecran-banc/mutants.sh" "$ROOT" partagecache partageplace partageretour partagedessous)"
else
	compte "$(bash "$ME/zones.sh" "$ROOT/src" "$NOTES" on sans off)"
	compte "$(bash "$ME/musique.sh" "$ROOT/src" "$NOTES" on off)"
	compte "$(bash "$ME/../hautecran-banc/run.sh" "$ROOT" partage-pc partage-tel)"
	compte "$(bash "$ME/../eventtop-banc/run.sh" "$ROOT")"
fi
echo "$LABEL : $total vérification(s), $failed échec(s)"
[ "$failed" -eq 0 ]
