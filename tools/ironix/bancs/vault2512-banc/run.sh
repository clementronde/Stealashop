#!/usr/bin/env bash
# Banc vault2512 (L-1050 point 16, Clément et Cantin 25/12 ; Features.VaultCutscene) : l'arrivée du coffre de la Fortune Tower.
# Vrais FortuneTowerService, EventTopService, WindowService, TruckEventService, Truck/SceneSafe, FortuneTowerController,
# TruckSceneController, Controllers/Truck, UI/HudMask, Net, Contract et Config, sur le faux Roblox et la rue du banc camion2312 (lus à côté,
# pas modifiés). Attentes en littéraux (note du 25/12, module de Clément).
#   empreinte le module du jeu est celui de Clément, octet pour octet, hors du bloc ADAPT déclaré ici
#   module    instants du module et de la Config, caméra, interrupteur
#   scene     annonce, chute, caméra (proche, loin, dos, plus loin que lui), occupé, en retard, chaque arrêt, coups, protection, camion
#   coupe     interrupteur coupé : posé d'un coup, comme avant
#   horaire   vitrine automatique : même heure qu'avant (service du commit AVANT, même tirage), annonce 1 s avant, camion et nuit
#   releve    (à la demande) les attributs Vault* posés par les vrais services, rejoués par le banc annonces2512
#   trace     scène du camion image par image, code d'aujourd'hui contre celui du commit AVANT
# Ne démontre pas : le rendu, le chargement réel de la rue, le coût dans Roblox. Client et serveur partagent ici le même coffre.
#   bash run.sh [racine du dépôt] [scénarios…]      VERBOSE=1 : sortie complète ; mutants : mutants.sh
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"
shift || true
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
NAME="banc vault2512"
MODULE="$SRC/client/Controllers/Truck/CoffreArrivee.luau"
if [ ! -f "$MODULE" ]; then
	echo "$NAME : SAUTÉ (arbre d'avant L-1050 point 16), 0 vérification(s), 0 échec(s)"
	exit 0
fi
C="$H/../camion2312-banc"
AVANT=c0f0f2d6d                                                              # dernier commit sans l'arrivée du coffre
SHA=17b651d16103195ea3b9dd02ef8aa16634f2cd49eada5d540a4f0cfcd8ef3e80         # tools/clement/video/CoffreArrivee.luau, commit 1d57e2c5f (LF)
SCENARIOS="${*:-empreinte module scene coupe horaire trace}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
SV=server/Services CL=client/Controllers
sources() { # <src> <fichiers…>
	local root="$1"; shift
	(cd "$root" && find "$@" -name '*.luau' | sort) | awk -v root="$root" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
sources "$SRC" shared $SV/WindowService.luau $SV/CarryService.luau $SV/TruckEventService.luau $SV/UnboxService.luau $SV/ContractChecker.luau $SV/Truck \
	$SV/BatService.luau $SV/GuardService.luau $SV/FortuneTowerService.luau $SV/EventTopService.luau \
	$CL/HitController.luau $CL/TruckController.luau $CL/TruckSceneController.luau $CL/FortuneTowerController.luau $CL/Truck $CL/UI/HudMask.luau > "$TMP/sources.luau"
avant() { # <fichiers…> : leur version du commit AVANT
	local f
	for f in "$@"; do
		mkdir -p "$TMP/avant/$(dirname "$f")"
		git -C "$H" show "$AVANT:src/$f" > "$TMP/avant/$f" || return 1
	done
	sources "$TMP/avant" .  | sed 's/^SOURCES\["\.\//SOURCES["/' > "$TMP/avant.luau"
	rm -rf "$TMP/avant"
}
play() { # <nom> <réglages> <tests> [sources en plus]
	local out="$TMP/run.$1.luau"
	{
		[ "${VERBOSE:-}" = "1" ] && echo "VERBOSE = true"
		[ "${VITE:-}" = "1" ] && echo "VITE = true"
		tr -d '\r' < "$C/stubs.luau"
		tr -d '\r' < "$C/stub-anticheat.luau"
		cat "$TMP/sources.luau" ${4:+"$4"}
		echo "$2"
		tr -d '\r' < "$C/monde.luau"
		tr -d '\r' < "$H/avant.luau"
		tr -d '\r' < "$C/setup.luau"
		tr -d '\r' < "$H/coffre.luau"
		tr -d '\r' < "$C/rue.luau"
		tr -d '\r' < "$H/outils.luau"
		echo "do"
		tr -d '\r' < "$H/tests.$3.luau"
		echo "end"
		echo "summary(\"scénario $1\")"
	} > "$out"
	"$LUAU" "$(cygpath -w "$out")" 2>&1
}
checks=0 fails=0
one() { # <nom> <vérifications> <échecs>
	echo "  $1 : $2 contrôles, $3 raté(s)"
	checks=$((checks + $2)) fails=$((fails + $3))
}
report() { # <nom> <sortie>
	local line c f
	line=$(printf '%s\n' "$2" | grep -E "^scénario $1 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$2" | grep -vE "^    \[|^  ok |^T " | tail -25
		echo "scénario $1 : arrêté avant la fin (erreur ci-dessus)"
		fails=$((fails + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$2"; else printf '%s\n' "$2" | grep -E "ÉCHEC|ERREUR" || true; fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérif.*/\1/') f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	one "$1" "$c" "$f"
}
for name in $SCENARIOS; do
	[ "${VITE:-}" = "1" ] && [ $fails -gt 0 ] && break # mutants : le premier rouge suffit
	case $name in
		empreinte)
			tr -d '\r' < "$MODULE" > "$TMP/module"
			block=$(sed -n '1,/^-- FIN ADAPT$/p' "$TMP/module" | sed 1d)
			f=0
			[ "$(grep -c 'ADAPT L-1050' "$TMP/module")" = 1 ] && [ "$block" = "$(printf -- '--!nocheck\n-- FIN ADAPT')" ] || { echo "  ÉCHEC bloc ADAPT absent, changé ou de trop"; f=1; }
			got=$({ echo '--!strict'; sed '1,/^-- FIN ADAPT$/d' "$TMP/module"; } | sha256sum | cut -d' ' -f1)
			[ "$got" = "$SHA" ] || { echo "  ÉCHEC le module n'est plus celui de Clément (empreinte $got)"; f=$((f + 1)); }
			tools="$H/../../../clement/video/CoffreArrivee.luau"
			[ -f "$tools" ] && [ "$(tr -d '\r' < "$tools" | sha256sum | cut -d' ' -f1)" != "$SHA" ] && echo "  (Clément a une version plus récente dans tools/clement/video : à reprendre)"
			one empreinte 2 "$f" ;;
		module) report module "$(play module "" module)" ;;
		scene) report scene "$(play scene "" scene)" ;;
		releve) # pas dans la liste par défaut : lu par annonces2512
			play releve "" releve | sed -n 's/^R /R allume /p'; play releve "VAULT = false" releve | sed -n 's/^R /R coupe /p' ;;
		coupe) report coupe "$(play coupe "VAULT = false EVENT_TOP = false" coupe)" ;;
		horaire)
			f=0
			avant $SV/FortuneTowerService.luau || f=1
			old=$(play horaire "AVANT = true" horaire "$TMP/avant.luau" | sed -n 's/^HEURE //p')
			for etat in "" "VAULT = false"; do
				out=$(play horaire "$etat" horaire)
				report horaire "$out"
				new=$(printf '%s\n' "$out" | sed -n 's/^HEURE //p')
				awk -v a="$old" -v b="$new" 'BEGIN { exit !(a != "" && b != "" && a != "nil" && b - a < 0.11 && a - b < 0.11) }' || { echo "  ÉCHEC pas à la même heure qu'avant : $old puis $new ($etat)"; f=$((f + 1)); }
			done
			one "horaire, même heure qu'avant ($old s)" 2 "$f" ;;
		trace)
			f=0
			avant $SV/Truck/SceneSafe.luau $CL/TruckSceneController.luau $CL/Truck/Scene.luau $CL/Truck/Shots.luau || f=1
			play trace "" trace > "$TMP/apres.txt"
			play trace "" trace "$TMP/avant.luau" > "$TMP/avant.txt"
			n=$(grep -c '^T ' "$TMP/apres.txt")
			[ "$n" -ge 2000 ] && [ "$(grep -c '^FIN ' "$TMP/apres.txt")" = 9 ] || { echo "  ÉCHEC traces incomplètes ($n images)"; tail -5 "$TMP/apres.txt"; f=$((f + 1)); }
			if ! diff <(grep -E '^(T|CAS|FIN) ' "$TMP/avant.txt") <(grep -E '^(T|CAS|FIN) ' "$TMP/apres.txt") > "$TMP/diff.txt"; then
				echo "  ÉCHEC la scène du camion a changé depuis $AVANT :"; head -6 "$TMP/diff.txt" | cut -c1-300; f=$((f + 1))
			fi
			one "trace du camion ($n images)" "$n" "$f" ;;
	esac
done
echo "$NAME : $checks vérification(s), $fails échec(s)"
exit $((fails > 0))
