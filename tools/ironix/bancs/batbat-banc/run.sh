#!/usr/bin/env bash
# Banc batbat (L-1043, palier 3 des quêtes de nuit ; Features.NightBatBat, avec NightQuests) : Bat Bat, l'arme de la 3e nuit gagnée.
# Vrais ProfileStore, DataService, ToolService, ShopService, NightQuestService et Config, sur le faux Roblox à plusieurs serveurs du banc
# ancienprofil (monde.luau). Parties : possession, puissance, achat, sauvegarde, nuits, contrat, ecrans (vraies fonctions de
# l'inventaire, de la barre et du bandeau), oeil ; puis « comme-avant » en PROD et au DEV interrupteur coupé. Un mutant par règle.
# Ne démontre pas : le rendu, ni que les marqueurs des coups d'un autre joueur arrivent chez les autres (Roblox).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok      MUTANTS=0 : sans les mutants      MUTANTS="nom …" : ceux-là seuls
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$H/../../../..}"; ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
ROOT="$(cd "$ROOT" && pwd)" || exit 1
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"; NAME="banc batbat"
if ! grep -q "	NightBatBat = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "$NAME : SAUTÉ, pas de Features.NightBatBat : 0 vérification(s), 0 échec(s)"; exit 0
fi
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
total=0; fails=0
rate() { echo "$1"; total=$((total + 1)); fails=$((fails + 1)); }
fin() { echo "$NAME : $total vérification(s), $fails échec(s)"; [ "$fails" -eq 0 ]; exit $?; }
# Les services que rien ne lit ici (muets dans monde.luau) sont posés vides : bien moins à lire à chaque mutant.
LUS="Packages/|Services/(DataService|ToolService|ShopService|ContractChecker|PlayerTitleService|NightCycleService|NightQuestService|PlotService|RewardService|MonetizationService)[.]luau$|Controllers/(InventoryController|HotbarController|UnlockBannerController|NightWeaponEyeController)[.]luau$"
( cd "$ROOT/src" && { find shared server -name '*.luau'; ls client/Controllers/{InventoryController,HotbarController,UnlockBannerController,NightWeaponEyeController}.luau; } | grep -v legacy | sort ) | awk -v root="$ROOT/src" -v lus="$LUS" 'BEGIN { print "SOURCES.actuel = {}" } { f = $0; k = f; sub(/^server\//, "", k); p = root "/" f; rs = RS; RS = "^$"; c = ""; if (f ~ /^shared\// || k ~ lus) { getline c < p; close(p) } RS = rs; gsub(/\r/, "", c); printf "SOURCES.actuel[\"%s\"] = [==========[\n%s\n]==========]\n", k, c }' > "$T/actuel.luau"
remplace() { # $1 = fichier (depuis src/), $2 = programme perl -> remplacement de source, ou rien s'il ne change rien
	tr -d '\r' < "$ROOT/src/$1" > "$T/m0.luau"; perl -0pe "$2" < "$T/m0.luau" > "$T/m1.luau"
	if cmp -s "$T/m0.luau" "$T/m1.luau"; then return 1; fi
	printf 'SOURCES.actuel["%s"] = [==========[\n' "${1#server/}"; cat "$T/m1.luau"; printf '\n]==========]\n'
}
remplace shared/Config/Features.luau 's/\n\tNightBatBatDev = true,/\n\tNightBatBatDev = false,/' > "$T/coupe.luau" || { rate "ÉCHEC : NightBatBatDev = true introuvable"; fin; }
jouer() { # $1 = passe, $2 = partie ("" : toutes), $3 = remplacement (mutant)
	local f="$T/run-$1-$2.luau"
	{
		echo "VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false); BAVARD = false; PASSE = \"$1\"; PARTIE = $([ -n "$2" ] && echo "\"$2\"" || echo nil); SOURCES = {}"
		cat "$T/actuel.luau"
		if [ "$1" = coupe ]; then cat "$T/coupe.luau"; fi
		if [ -n "${3:-}" ]; then cat "$3"; fi
		cat "$H/../ancienprofil-banc/monde.luau" "$H/tests.luau" | tr -d '\r'
	} > "$f"
	timeout 300 "$LUAU" "$(cygpath -w "$f")" 2>&1 | tr -d '\r'
}
passe() { # $1 = passe, $2 = nombre minimal de vérifications
	local out n
	out=$(jouer "$1" ""); n=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1 | sed -E 's/^([0-9]+) .*, ([0-9]+) .*/\1 \2/')
	if [ -z "$n" ]; then printf '%s\n' "$out" | tail -25 | cut -c1-400; rate "$NAME passe $1 : arrêté avant la fin (erreur ci-dessus)"; return; fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep "ÉCHEC" | cut -c1-400 || true; fi
	echo "  passe $1 : ${n% *} vérification(s), ${n#* } échec(s)"
	total=$((total + ${n% *})); fails=$((fails + ${n#* }))
	if [ "${n% *}" -lt "$2" ]; then rate "ÉCHEC passe $1 : ${n% *} vérifications, au moins $2 attendues"; fi
}
if [ "${MUTANTS:-1}" = 1 ] || [ "${MUTANTS:-1}" = 0 ]; then
	passe dev 200
	passe prod 10
	passe coupe 10
fi
mutant() { # $1 = nom, $2 = passe, $3 = partie, $4 = fichier (depuis src/), $5 = programme perl, $6 = vérification qui doit rougir
	case " ${MUTANTS:-1} " in " 1 " | *" $1 "*) ;; *) return ;; esac
	local out
	total=$((total + 1))
	if ! remplace "$4" "$5" > "$T/m.luau"; then echo "  mutant $1 : NON APPLIQUÉ"; fails=$((fails + 1)); return; fi
	out=$(jouer "$2" "$3" "$T/m.luau")
	if printf '%s\n' "$out" | grep "^ÉCHEC" | grep -qF -- "$6"; then
		echo "  mutant $1 : rouge comme attendu ($6)"
	else
		echo "  mutant $1 : PAS ROUGE sur « $6 »"; printf '%s\n' "$out" | tail -4 | cut -c1-300; fails=$((fails + 1))
	fi
}
if [ "${MUTANTS:-1}" != 0 ]; then
	TO=shared/Config/Tools.luau; TS=server/Services/ToolService.luau; SH=server/Services/ShopService.luau; EY=client/Controllers/NightWeaponEyeController.luau
	# Puissance
	mutant force-des-poings dev puissance $TS 's/powerSource\(data, equippedDef\(data\)\.Id\)\.Power/equippedDef(data).Power/' "avant achat : la force du pied-de-biche"
	mutant sans-compensation dev puissance $TS 's/if data then powerSource\(data, equippedDef\(data\)\.Id\)/if data then equippedDef(data)/' "avant achat : la force du pied-de-biche"
	mutant plus-forte-de-toutes dev puissance $TO 's/if owns\(List\[index\]\.Id\) then/if true then/' "avant achat : la force du pied-de-biche"
	mutant plus-faible dev puissance $TO 's/(return ById\[toolId\]\n\tend\n\tfor index = )#List, 1, -1 do/${1}1, #List do/' "avant achat : la force du pied-de-biche"
	mutant hud-en-retard dev puissance $TS 's/(\t\t\tensureBat\(player\)\n\t\tend\n)\t\tToolService\.RefreshDamage\(player\)\n/$1/' "après l'achat du marteau : sa force, tout de suite"
	mutant remplacee-a-l-achat dev puissance $SH 's/then Tools\.PowerSource\(equippedId, function\(id: string\): boolean\n\t\t\treturn ToolService\.Owns\(player, id\)\n\t\tend\)/then Tools.ById[equippedId]/' "Bat Bat reste en main après l'achat"
	mutant remplacee-par-un-cadeau dev puissance server/Services/RewardService.luau 's/then Tools\.PowerSource\(equippedId, function\(id: string\): boolean[^\n]*\n\t\t\treturn ToolService\.Owns\(player, id\)\n\t\tend\)/then Tools.ById[equippedId]/' "RewardService.luau : une arme plus faible"
	mutant remplacee-par-un-robux dev puissance server/Services/MonetizationService.luau 's/then Tools\.PowerSource\(equippedId, function\(id: string\): boolean[^\n]*\n\t\t\treturn ToolService\.Owns\(player, id\)\n\t\tend\)/then Tools.ById[equippedId]/' "MonetizationService.luau : une arme plus faible"
	mutant don-toujours-en-main dev puissance server/Services/RewardService.luau 's/if finite\(powerOf\(tool\)\) > equippedPower then/if true then/' "plus faible : l'arme en main reste"
	# Possession
	mutant deux-nuits dev possession shared/Config/NightQuests.luau 's/NightQuests\.Count\(value\) >= index/NightQuests.Count(value) >= index - 1/' "2 nuit(s) (number) : armes montrées"
	mutant a-tous dev possession $TS 's/return NightQuests ~= nil and NightQuests\.Has\(data\.NightsSurvived, "Weapon"\)/return true/' "0 nuit(s) (number) : armes montrées"
	mutant pas-montree dev possession $SH 's/if ToolService\.Owns\(player, Tools\.NightWeapon\.Id\) then/if false then/' "3 nuit(s) (number) : armes montrées"
	mutant vendue dev achat $TO 's/\t\tById\[NightWeapon\.Id\] = NightWeapon\n/\t\tById[NightWeapon.Id] = NightWeapon table.insert(List, NightWeapon)\n/' "hors de la liste vendue"
	mutant donnee dev achat $TS 's/ or toolId == Tools\.NightWeapon\.Id then\n\t\treturn false/ then\n\t\treturn false/' "ne se donne pas"
	mutant sans-reconnexion dev nuits server/Services/NightQuestService.luau 's/if tier and tier\.Kind == "Weapon" then/if false then/' "modèle pose, 3 nuit(s) : armes montrées, sans se reconnecter"
	mutant promise-sans-modele dev nuits shared/Config/NightQuests.luau 's/Live = Tools\.ById\[Tools\.NightWeapon\.Id\] ~= nil/Live = true/' "modèle absent : promise à l'écran de la 3e nuit"
	# Sauvegarde
	mutant ecrite-dans-la-liste dev possession $TS 's/(\t\tdata\.Tools\.Equipped = toolId\n)/$1\t\tif not table.find(data.Tools.Owned, toolId) then table.insert(data.Tools.Owned, toolId) end\n/' "jamais dans la liste sauvegardée"
	mutant liste-crue dev sauvegarde $TS 's/\tif toolId == Tools\.NightWeapon\.Id then\n\t\treturn NightQuests ~= nil and NightQuests\.Has\(data\.NightsSurvived, "Weapon"\)\n\tend\n/\tif toolId == Tools.NightWeapon.Id and NightQuests.Has(data.NightsSurvived, "Weapon") then\n\t\treturn true\n\tend\n/' "écrite à tort dans la liste d'armes : ne compte pas"
	mutant repli-poings dev sauvegarde $TS 's/return if id == Tools\.NightWeapon\.Id then powerSource\(data, id\) else/return/' "modèle absent : sa meilleure arme en main"
	mutant sans-modele dev sauvegarde $TO 's/here = handle ~= nil and handle:IsA\("BasePart"\)/here = true/' "modèle absent : pas montrée"
	mutant sans-poignee dev sauvegarde $TO 's/here = handle ~= nil and handle:IsA\("BasePart"\)/here = model ~= nil/' "modèle sans Handle : pas montrée"
	mutant achat-repli dev sauvegarde $TS 's/if equippedDef\(data\)\.Id ~= before then/if false then/' "modèle absent, puis un achat"
	# Interrupteur
	mutant interrupteur coupe comme-avant $TO 's/if not \(on\("NightBatBat"\) and on\("NightQuests"\)\) then/if not on("NightQuests") then/' "coupe : inconnue du jeu"
	mutant en-prod prod comme-avant $TO 's/\(dev and features\[name \.\. "Dev"\] == true\)/features[name .. "Dev"] == true/' "prod : inconnue du jeu"
	# Écrans, contrat, œil
	mutant carte-un dev ecrans client/Controllers/InventoryController.luau 's/Format\.short\(toolPower\(power\)\)/Format.short(toolPower(def))/' "3 nuits : sa carte"
	mutant bandeau dev ecrans client/Controllers/UnlockBannerController.luau 's/return Tools\.PowerSource\(if type\(equipped\)[^\n]*\n\t\treturn owned\[id\] == true\n\tend\)/return Tools.ById[equipped]/' "bandeau : Bat Bat en main compte comme le marteau"
	mutant icone dev contrat server/Services/ContractChecker.luau 's/\tnames\[Icons\.name\("TOOL_" \.\. Tools\.NightWeapon\.Id\)\] = true[^\n]*\n//' "ICON_TOOL_BatBat acceptée"
	mutant client-seul dev contrat $TO 's/local here: any = if isServer then nil else script:GetAttribute\(NIGHT_ATTRIBUTE\)/local here: any = nil/' "client : le serveur dit non"
	mutant relance dev oeil $EY 's/if hits == mine then/if true then/' "nouveau coup : 0,6 s après le premier, encore ouvert"
	mutant rangement dev oeil $EY 's/(ne compte plus\n)\t\tsetEye\(tool, 1\)\n/$1/' "arme rangée : œil caché tout de suite"
	mutant duree dev oeil shared/Config/NightQuests.luau 's/Seconds = 0\.4 \}/Seconds = 0.8 }/' "0,5 s après : fermé"
fi
fin
