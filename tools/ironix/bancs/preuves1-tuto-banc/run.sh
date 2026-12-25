#!/usr/bin/env bash
# Banc preuves1-tuto (lot PREUVES-1, 17/12 : critères du suivi technique à prouver avant la version candidate du tuto v7 ;
# docs/claude/chantier-tests/suivi-technique.tsv). Deux passes, chacune sur une copie de src faite par
# tools/ironix/bancs/preuves1-commun/passe.sh (vue PROD : chaque XDev = X ; jamais de coupe.sh) :
#   coupee     src de l'arbre testé avec toute la chaîne du tuto v4 à v7 et ses voisins remis à false (COUPES plus bas) : la
#              fonction éteinte garde le comportement d'avant (23/12 : main les a tous à true depuis le 17/12, f0cd3ef2, Cantin :
#              « je ne veux plus aucune différence entre dev et prod ») ;
#   candidate  le jeu d'aujourd'hui, avec les 106 interrupteurs de la branche candidate/1712 à true (chaîne du tuto v7 et ensembles prêts) : le critère est prouvé.
# Trois parties par passe, attentes écrites à la main (littéraux), chaque vérification nomme son T- :
#   1. pure.luau : T-776 (1) relevé de tous les appels Prompt*Purchase et de leur déclencheur, gardes du tuto ; T-776 (2)
#      GainController._onTutorialStep extrait (« +X Speed! ») ; T-857 consignes (Shared/TutorialV4), HeistHint caché
#      (ChaseController), flèche BUY (pointBuy extrait, carte *_Plunger) ; T-778 (SMASH et grosse invite jamais sous v4) ;
#   2. sim.luau : vrai TutorialService sur la mise en place du banc tutov7 (a28, a121, a124, pre.luau de tutov5) : T-857 (1)
#      jamais SneakIn après la casse, T-776 (2) étape 6 → 7, T-813 (1) arrivée après le chrono, T-501 vieux profils ;
#   3. défense : harnais et tests du banc tutodefend (vrai BatService) sur la copie : T-813 (2) le propriétaire frappe
#      l'intrus en tuto (candidate : scénario « on » ; coupée : « off », seule différence : l'assertion de la coupe du
#      tutodefend, X et XDev étant déjà à false dans la copie).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète ; KEEP=1 : fichiers assemblés gardés
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc preuves1-tuto"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
A121="$NOTES/a121-banc"
A28="$NOTES/a169-banc/autres-bancs/a28"
A124="$NOTES/a124-banc"
PRE="$ROOT/tools/ironix/bancs/tutov5-banc/pre.luau"
DEF="$ROOT/tools/ironix/bancs/tutodefend-banc"
PASSE="$ROOT/tools/ironix/bancs/preuves1-commun/passe.sh"
for f in "$A28/stubs.luau" "$A28/ext.luau" "$A28/ext28.luau" "$A28/tests.luau" "$A121/bot.luau" "$A124/bot-extra.luau" "$PRE" "$DEF/stubs.luau" "$DEF/tests.tutodefend.luau" "$PASSE"; do
	[ -f "$f" ] || { echo "$NAME : mise en place introuvable ($f) : 0 vérification(s), 1 échec(s)"; exit 1; }
done
T="$(mktemp -d)"
trap '[ -n "${KEEP:-}" ] || rm -rf "$T"' EXIT
[ -n "${KEEP:-}" ] && echo "dossier gardé : $T"
total_c=0
total_f=0
run_one() { # $1 = étiquette, $2 = fichier assemblé, $3 = motif de la ligne de résumé
	local out line c f
	out=$(timeout 300 "$LUAU" "$(cygpath -w "$2")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "$3" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s|^|[$1] |"
		echo "$NAME : $1 arrêté avant la fin (erreur ci-dessus), 0 vérification(s), 1 échec(s)"
		total_f=$((total_f + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | sed "s|^|[$1] |" || true; fi
	c=$(printf '%s' "$line" | sed -E 's/.* ([0-9]+) vérification.*/\1/; s/^([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $1 : $c vérification(s), $f échec(s)"
	total_c=$((total_c + c))
	total_f=$((total_f + f))
}
sources() { # sources <racine src> <chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

PURE_FILES="shared client/Controllers/CashShortController.luau client/Controllers/UI/PackShop.luau client/Controllers/ExclusiveShowcaseController.luau client/Controllers/HudMenuController.luau client/Controllers/OfflineController.luau client/Controllers/RobuxShopController.luau client/Controllers/TreadmillTierButtonController.luau client/Controllers/StarterPackOfferController.luau client/Controllers/BubbleController.luau client/Controllers/UpgradeController.luau client/Controllers/WeaponShopController.luau client/Controllers/AuraShopController.luau client/Controllers/GainController.luau client/Controllers/ChaseController.luau client/Controllers/TutorialController.luau client/Controllers/TutorialV4Controller.luau client/Controllers/TutorialGuideController.luau client/Controllers/HelpInviteController.luau client/Controllers/GiftController.luau client/Controllers/UI/OfferGate.luau server/Services/GiftService.luau server/Services/RevengeService.luau server/Services/BubbleService.luau server/Services/MonetizationService.luau server/Services/UnboxService.luau"
COUPES="TutorialV4 TutorialTrain5 TutorialBatLater TutorialSpawnSafe TutorialBatOutro TutorialNoSkip TutorialSecondBoxLuck TutorialV5 TutorialV5Fix TutorialV7 TutorialGiftMessage TutorialGiftEarly TutorialDirectRoll TutorialSpawnCamera TutorialStep7Guide TutorialStoreClosedSkip TutorialNoPaidOffers TutorialTrainCheer TutorialSafe TutorialDefendAllowed TutorialPlaceGuide TutorialSmashHint"
for pass in coupee candidate; do
	COPY="$T/src-$pass"
	if ! bash "$PASSE" "$SRC" "$COPY" "$pass"; then
		echo "$NAME : passe $pass, copie de src impossible : 0 vérification(s), 1 échec(s)"; total_f=$((total_f + 1)); continue
	fi
	if [ "$pass" = "coupee" ]; then
		F="$COPY/shared/Config/Features.luau"
		for f in $COUPES; do
			perl -0pi -e "s/^(\\t$f(?:Dev)?) = (?:true|false),/\$1 = false,/mg" "$F"
			[ "$(grep -cE "^	$f(Dev)? = false," "$F")" = 2 ] || { echo "$NAME : passe coupee, $f pas coupé : 0 vérification(s), 1 échec(s)"; total_f=$((total_f + 1)); }
		done
	fi
	# 1. Partie pure (relevé des appels Prompt*Purchase de toute la copie, hors lignes de commentaire).
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "P1_PASS = \"$pass\""
		echo "SOURCES = {}"
		echo "PROMPT_SITES = {}"
		(cd "$COPY" && grep -rnE "Prompt[A-Za-z]*Purchase\(" --include='*.luau' . | grep -v "Finished" | grep -vE "^[^:]*:[0-9]+:[[:space:]]*--" | cut -d: -f1 | sed 's#^\./##' | sort | uniq -c) | awk '{ printf "PROMPT_SITES[\"%s\"] = %d\n", $2, $1 }'
		sources "$COPY" "$PURE_FILES"
		tr -d '\r' < "$H/pure.luau"
	} > "$T/pure.$pass.luau"
	run_one "$pass/pur" "$T/pure.$pass.luau" "^banc preuves1-tuto \(pur\) : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"

	# 2. Simulation du vrai TutorialService.
	OUT="$T/sim.$pass.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$A28/stubs.luau" "$A28/ext.luau" "$A28/ext28.luau"
		sources "$COPY" "shared server/Services/TutorialService.luau client/Controllers/TutorialController.luau"
		awk -v bot="$A121/bot.luau" -v extra="$A124/bot-extra.luau" -v pre="$PRE" '/^print\("== A\. Config\/Tutorial"\)/ { exit } /^-+ démarrage/ { while ((getline line < bot) > 0) print line; while ((getline line < extra) > 0) print line; while ((getline line < pre) > 0) print line } { print }' "$A28/tests.luau"
		echo "P1_PASS = \"$pass\""
		tr -d '\r' < "$H/sim.luau"
	} > "$OUT"
	# Aucune valeur d'interrupteur n'est réécrite ici (passe.sh seulement) ; le tuto se lance sur un profil neuf : main a
	# déjà TutorialSkipInStudio = false (sinon la mise en place, vue comme Studio, sauterait le tuto).
	if ! grep -qE "^\sTutorialSkipInStudio = false," "$OUT"; then
		echo "$NAME : passe $pass, TutorialSkipInStudio n'est pas false : 0 vérification(s), 1 échec(s)"; total_f=$((total_f + 1))
	else
		run_one "$pass/sim" "$OUT" "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
	fi

	# 3. Défense (T-813 (2)) : harnais du banc tutodefend sur la copie.
	F="$COPY/shared/Config/Features.luau"
	if [ "$pass" = "candidate" ]; then
		scen=on
		grep -qE "^\sTutorialDefendAllowed = true," "$F" || { echo "$NAME : candidate sans TutorialDefendAllowed : 1 échec"; total_f=$((total_f + 1)); continue; }
	else
		scen=off
		grep -qE "^\sTutorialDefendAllowed(Dev)? = true," "$F" && { echo "$NAME : coupée avec TutorialDefendAllowed allumé : 1 échec"; total_f=$((total_f + 1)); continue; }
	fi
	{
		cat "$DEF/stubs.luau"
		echo "SCENARIO = \"$scen\""
		sources "$COPY" "shared server/Services/BatService.luau"
		if [ "$scen" = "off" ]; then
			tr -d '\r' < "$DEF/tests.tutodefend.luau" | sed 's/assert(n == 2, "TutorialDefendAllowed et TutorialDefendAllowedDev/assert(n == 0, "déjà coupés par la passe : TutorialDefendAllowed et TutorialDefendAllowedDev/'
		else
			tr -d '\r' < "$DEF/tests.tutodefend.luau"
		fi
	} > "$T/defense.$pass.luau"
	run_one "$pass/défense" "$T/defense.$pass.luau" "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
done
echo "$NAME : $total_c vérification(s), $total_f échec(s)"
exit $((total_f > 0))
