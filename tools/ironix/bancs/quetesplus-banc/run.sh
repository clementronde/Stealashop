#!/usr/bin/env bash
# Banc quetesplus (23/12, idée 2 ; Features.QuestsPlus / QuestsPlusDev) : quêtes du jour élargies et bonus. Vrais QuestService,
# Config/Quests, Prize/Grant, DataService, QuestController… sur le faux Roblox d'a53 et le harnais des quêtes (a266).
#   main      allumé : tirage par conditions, un genre par jour, progression, une fois par joueur, bonus, minuit, ancien profil, écran ;
#   cinq      main avec un bonus de 5 min (Config/Quests, BONUS_MINUTES) ;
#   off       coupé ;
#   trace     coupé = comme avant : même scénario avec le code de la base (BASE) et celui-ci, sorties identiques ;
#   cohabite  un profil passe du nouveau code à celui de la base, puis revient ;
#   services  chaque méthode demandée par QuestService existe dans le vrai service.
#   bash run.sh [racine du dépôt]   PARTS="…" ; VERBOSE=1 ; MESURE=1 : tableau des gains par jour ; QUETESPLUS_MUTANT=<nom> (mutants.sh)
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
BASE="${QUETESPLUS_BASE:-b65b9b72f849760cddb9634757a4becf0d9ea2c1}" # integration-2212 avant les quêtes élargies
A="$ME/../notes/a266-banc"
B="$ME/../notes/a150-banc/autres-bancs/a53-banc"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc quetesplus (Features.QuestsPlus)"
if ! grep -q "QuestsPlus = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, QuestsPlus pas encore fusionné : 0 vérification(s), 0 échec(s)"
	exit 0
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
total=0; failed=0
subst() { # subst <fichier> <n> <motif perl> <remplacement> : échoue si le motif n'y est pas exactement n fois
	local file="$1" n="$2" got
	got=$(FROM="$3" perl -0ne 'my $f = $ENV{FROM}; my $c = () = /$f/mg; print $c' "$file")
	if [ "$got" != "$n" ]; then echo "  mutant : motif « $3 » trouvé $got fois (attendu $n) dans $(basename "$file")"; return 1; fi
	FROM="$3" TO="$4" perl -0pi -e 'my ($f, $t) = ($ENV{FROM}, $ENV{TO}); s/$f/$t/mg' "$file"
}
copy() { # copy <dossier> <true|false> : src avec QuestsPlus à cette valeur (et ShelfOpen coupé, comme le banc a266)
	rm -rf "$1"; cp -r "$ROOT/src" "$1"
	local F="$1/shared/Config/Features.luau"
	perl -pi -e "s/^(\\t)(QuestsPlus|QuestsPlusDev) = (true|false),/\${1}\${2} = $2,/; s/^(\\t)(Quests|Wheel) = (true|false),/\${1}\${2} = true,/; s/ShelfOpen = true,/ShelfOpen = false,/" "$F"
	[ "$2" = false ] || perl -pi -e 's/^(\t)MoneyFixes2212 = false,/${1}MoneyFixes2212 = true,/' "$F"
	[ "$(grep -cE "^	(QuestsPlus|QuestsPlusDev) = $2,.?$" "$F")" = 2 ] || { echo "  interrupteur QuestsPlus pas posé"; return 1; }
}
build() { # build <src> <partie> <en-tête Luau> : assemble $TMP/<partie>.luau
	{
		printf -- '--!nocheck\n%s\n' "$3"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$B/stubs.luau" "$B/ext29.luau" "$B/ext38.luau" "$B/ext46.luau" "$B/stub-anticheat.luau" "$B/ext51.luau" "$B/ext53.luau"
		(cd "$1" && find $FILES -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		cat "$B/features.luau" "$B/setup51.luau" "$B/setup53.luau" "$A/setup266.luau"
		tr -d '\r' < "$ME/pre.luau"
		tr -d '\r' < "$ME/$2.luau"
	} > "$TMP/$2.luau"
}
run() { # run <étiquette> <partie> : lance, compte, garde la sortie dans $TMP/out
	local line c f
	"$LUAU" "$(cygpath -w "$TMP/$2.luau")" > "$TMP/out" 2>&1
	if [ "${VERBOSE:-}" = "1" ]; then cat "$TMP/out"; else grep -E "ÉCHEC|ERREUR|attempt to|MESURE" "$TMP/out" | sed "s/^/[$1] /" | head -40; fi
	line=$(grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$TMP/out" | tail -1)
	if [ -z "$line" ]; then tail -20 "$TMP/out" | sed "s/^/[$1] /"; echo "  $1 : arrêté avant la fin (erreur ci-dessus)"; failed=$((failed + 1)); return; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $1 : $c vérification(s), $f échec(s)"
	total=$((total + c)); failed=$((failed + f))
}
ok() { # ok <0|1> <texte>
	total=$((total + 1)); if [ "$1" != 0 ]; then failed=$((failed + 1)); echo "  ÉCHEC $2"; fi
}
copy "$TMP/on" true && copy "$TMP/off" false || { echo "$LABEL : 0 vérification(s), 1 échec(s)"; exit 1; }
if [ -n "${QUETESPLUS_MUTANT:-}" ]; then
	for COPY in "$TMP/on" "$TMP/off"; do . "$ME/mutant.sh" || { echo "$LABEL : 0 vérification(s), 1 échec(s)"; exit 1; }; done
fi
base() { # base <dossier> : la copie coupée avec QuestService et Config/Quests de la base
	cp -r "$TMP/off" "$1"
	for f in server/Services/QuestService.luau shared/Config/Quests.luau; do git -C "$ROOT" show "$BASE:src/$f" > "$1/$f" || return 1; done
}
[ "${MESURE:-}" = "1" ] && PARTS=mesure
# 23/12 : le message « réclame ta récompense » ne part que si l'écran UI_Quests est dans la place (fonction du vrai QuestService).
{
	echo 'local ECRAN, PANNE = nil, false; local game = { GetService = function(_, n) if PANNE then error("absent") end; assert(n == "StarterGui"); return { FindFirstChild = function(_, k) return if k == "UI_Quests" then ECRAN else nil end } end }'
	tr -d '\r' < "$ROOT/src/server/Services/QuestService.luau" | sed -n '/^local function screenDelivered()/,/^end/p' | sed 's/: Instance?//'
	echo 'local a = screenDelivered(); ECRAN = {}; local b = screenDelivered(); PANNE = true; print(a, b, screenDelivered())'
} > "$TMP/ecran.luau"
[ "$("$LUAU" "$(cygpath -w "$TMP/ecran.luau")" 2>&1 | tr -d '\r' | tr '\t' ' ')" = "false true true" ]; ok $? "écran absent : pas de message ; présent : message"
tr -d '\r' < "$ROOT/src/server/Services/QuestService.luau" | grep -A1 "if screenDelivered() then" | grep -q "MESSAGES.Complete"; ok $? "le message passe par ce contrôle"
for PART in ${PARTS:-services main cinq off trace cohabite}; do
	case "$PART" in
		services)
			n=0
			while read -r s m; do
				n=$((n + 1)); grep -qE "^function $s\.$m\(" "$ROOT/src/server/Services/$s.luau"; ok $? "services : $s.$m n'existe pas dans le vrai service"
			done < <(grep -oE 'ask\("[A-Za-z]+", "[A-Za-z]+"' "$ROOT/src/server/Services/QuestService.luau" | sed -E 's/ask\("([A-Za-z]+)", "([A-Za-z]+)"/\1 \2/' | sort -u)
			[ "$n" = 13 ]; ok $? "services : $n méthodes demandées (13 attendues)"
			! grep "^local PURCHASE_FIELDS" "$ROOT/src/server/Services/AdminService.luau" | grep -q '"Quests"'; ok $? "RESET : Quests n'est plus effacé avec la progression (main le suppose)"
			echo "  services : $n méthode(s) contrôlée(s)" ;;
		main) build "$TMP/on" main 'QP_PASS = "on"'; run main main ;;
		cinq)
			perl -pi -e 's/^local BONUS_MINUTES = \d+/local BONUS_MINUTES = 5/' "$TMP/on/shared/Config/Quests.luau"
			grep -q '^local BONUS_MINUTES = 5' "$TMP/on/shared/Config/Quests.luau"; ok $? "cinq : BONUS_MINUTES introuvable"
			build "$TMP/on" main 'QP_PASS = "on"'; run "cinq (bonus de 5 min)" main
			cp "$ROOT/src/shared/Config/Quests.luau" "$TMP/on/shared/Config/Quests.luau" ;;
		off) build "$TMP/off" off 'QP_PASS = "off"'; run off off ;;
		trace)
			[ -d "$TMP/base" ] || base "$TMP/base" || { ok 1 "trace : code de la base $BASE introuvable"; continue; }
			for v in base off; do
				build "$TMP/$v" trace 'QP_PASS = "off"'; "$LUAU" "$(cygpath -w "$TMP/trace.luau")" 2>&1 | grep -E "^TRACE|ERREUR|attempt to" > "$TMP/trace.$v"
			done
			n=$(wc -l < "$TMP/trace.base")
			grep -q "^TRACE fin" "$TMP/trace.base" && grep -q "^TRACE fin" "$TMP/trace.off" && [ "$n" -gt 120 ]; ok $? "trace : scénario arrêté avant la fin"
			cmp -s "$TMP/trace.base" "$TMP/trace.off"; r=$?; ok $r "trace : coupé, la sortie diffère du code d'avant"
			[ "$r" = 0 ] || diff "$TMP/trace.base" "$TMP/trace.off" | head -6
			echo "  trace : $n lignes comparées" ;;
		cohabite)
			[ -d "$TMP/base" ] || base "$TMP/base" || { ok 1 "cohabite : code de la base $BASE introuvable"; continue; }
			P=nil
			for step in 1:on 2:base 3:on; do
				build "$TMP/${step#*:}" cohabite "QP_STEP = ${step%%:*} QP_PROFILE = $P"; run "cohabite ${step%%:*} (${step#*:})" cohabite
				P=$(sed -n 's/^PROFIL //p' "$TMP/out" | tail -1); [ -n "$P" ] || P=nil
			done ;;
		mesure) for v in off on; do build "$TMP/$v" mesure "QP_PASS = \"$v\""; run "mesure $v" mesure; done ;;
	esac
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
