#!/usr/bin/env bash
# Comme l807 : la src testée est remise aux interrupteurs de main d'avant la sortie (sortie-lot1-banc/coupe.sh) ; chaque
# passe pose ensuite elle-même VIPPass.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc l804 (12/12, L-804 : offre VIP ; Features.VIPPass / VIPPassDev) : vrais MonetizationService, DataService,
# DisplayService, Config/Titles et VipChatTagController sur le faux Roblox d'a53 (comme l807) ; SkillTreeService et
# PlayerTitleService remplacés par des faux qui notent les appels (leurs vrais bancs : l1112lock et l741).
#   on    VIPPass allumé, gamepass VIP à l'Id de banc 9100 : +10 % de revenus (Premium compris), +10 s de verrou, titre VIP
#         possédé et mis à l'achat s'il n'en montre aucun, tag [VIP] du chat, carte prête ;
#   off   coupé, même Id : rien de tout ça, carte VIP cachée (Ready = false), comme avant.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc l804 (offre VIP)"
if ! grep -q "VIPPass = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.VIPPass : 0 vérification(s), 0 échec(s)"
	exit 0
fi
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
run() { # run <étiquette> <fichier assemblé>
	local label="$1" file="$2" out line c f
	out=$("$LUAU" "$(cygpath -w "$file")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$label] /"
		echo "  $label : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$label] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox client/Controllers/VipChatTagController.luau"
for PASS in on off; do
	COPY="$TMP/src-$PASS"
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	M="$COPY/shared/Config/Monetization.luau"
	F="$COPY/shared/Config/Features.luau"
	if [ "$PASS" = "off" ]; then V=false; else V=true; fi
	perl -pi -e "s/^(\\t)(VIPPass|VIPPassDev) = (true|false),/\${1}\${2} = $V,/" "$F"
	# Boutique Robux allumée dans les deux passes (coupe.sh la remet à false, l'état de main d'avant la sortie).
	perl -pi -e 's/^(\t)RobuxShop = false,/${1}RobuxShop = true,/' "$F"
	# Alignement du 17/12 tard (copie d'avant : run.sh.avant-alignement) : trois décisions postérieures à L-804 sont allumées
	# partout et changent ses attentes ; ce banc garde l'offre VIP de L-804 telle quelle, sur une copie où elles sont remises à
	# false (PROD et …Dev) : VipAndX2Boosts (L-886 : +15 %, plus de +10 s ; banc boutique1412), PaidEffectKept (décision n° 13 :
	# effet payé gardé offre coupée ; banc achatsdecisions), AdminTitlesTab (L-856 : titres de la semaine dans la liste).
	APRES="VipAndX2Boosts VipAndX2BoostsDev PaidEffectKept PaidEffectKeptDev AdminTitlesTab AdminTitlesTabDev"
	for x in $APRES; do perl -pi -e "s/^(\\t)$x = (true|false),/\${1}$x = false,/" "$F"; done
	if [ "$(grep -cE "^	(VipAndX2Boosts|PaidEffectKept|AdminTitlesTab)(Dev)? = false," "$F")" != "6" ]; then echo "  $PASS : décisions postérieures pas coupées"; failed=$((failed + 1)); continue; fi
	perl -pi -e 's/(\{ Key = "VIP", Id = )\d+,/${1}9100,/' "$M"
	if [ "$(grep -cE "^	(VIPPass|VIPPassDev) = $V," "$F")" != "2" ]; then echo "  $PASS : interrupteurs pas posés"; failed=$((failed + 1)); continue; fi
	if ! grep -q '{ Key = "VIP", Id = 9100,' "$M"; then echo "  $PASS : Id de banc pas posé"; failed=$((failed + 1)); continue; fi
	OUT="$TMP/l804.$PASS.luau"
	{
		printf -- '--!nocheck\nL804_PASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$P584/pre.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
		sources "$COPY" "$FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	run "$PASS" "$OUT"
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
