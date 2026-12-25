#!/usr/bin/env bash
# Banc armes7a12 (L-1034, Clément et Cantin 24/12 ; Features.ZoneWeapons3) : trois armes par zone de 7 à 12, vendues seulement quand
# leur modèle et leurs animations sont dans la place, et Sail Axe remplacée par Bearded Axe dans la sauvegarde. Vrais ProfileStore, DataService, ToolService,
# ShopService et Config, sur le faux Roblox à plusieurs serveurs du banc ancienprofil (monde.luau). Trois passes : jeu DEV ; jeu PROD ;
# DEV avec l'interrupteur coupé (ces deux-là comparées à la révision d'avant, fc1cd8b5). Puis un mutant par règle, sur une copie.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok      MUTANTS=0 : sans les mutants      MUTANTS="nom …" : ceux-là seuls
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$H/../../../..}"; ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
ROOT="$(cd "$ROOT" && pwd)" || exit 1
LUAU="$HOME/.rokit/bin/luau.exe"; NAME="banc armes7a12"; AVANT=fc1cd8b5
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
total=0; fails=0
rate() { echo "$1"; total=$((total + 1)); fails=$((fails + 1)); }
fin() { echo "$NAME : $total vérification(s), $fails échec(s)"; [ "$fails" -eq 0 ]; exit $?; }
# Les services que rien ne charge ici (muets dans monde.luau) sont posés vides : dix fois moins à lire à chaque mutant.
LUS="Packages/|Services/(DataService|ToolService|ShopService|ContractChecker)[.]luau$"
sources() { # $1 = dossier src, $2 = version -> SOURCES[version][chemin sans « server/ »]
	( cd "$1" && find shared server -name '*.luau' | grep -v legacy | sort ) | awk -v root="$1" -v v="$2" -v lus="$LUS" 'BEGIN { printf "SOURCES[\"%s\"] = {}\n", v } { f = $0; k = f; sub(/^server\//, "", k); p = root "/" f; rs = RS; RS = "^$"; c = ""; if (f ~ /^shared\// || k ~ lus) { getline c < p; close(p) } RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"][\"%s\"] = [==========[\n%s\n]==========]\n", v, k, c }'
}
mkdir -p "$T/p"
if ! git -C "$ROOT" archive "$AVANT" src 2>/dev/null | tar -x -C "$T/p"; then rate "ÉCHEC : révision $AVANT absente de ce dépôt, banc INCOMPLET"; fin; fi
sources "$ROOT/src" actuel > "$T/actuel.luau"
sources "$T/p/src" avant > "$T/avant.luau"
remplace() { # $1 = fichier (depuis src/), $2 = programme perl -> remplacement de source, ou rien s'il ne change rien
	tr -d '\r' < "$ROOT/src/$1" > "$T/m0.luau"; perl -0pe "$2" < "$T/m0.luau" > "$T/m1.luau"
	if cmp -s "$T/m0.luau" "$T/m1.luau"; then return 1; fi
	printf 'SOURCES["actuel"]["%s"] = [==========[\n' "${1#server/}"; cat "$T/m1.luau"; printf '\n]==========]\n'
}
# 25/12 : achats du DEV publié rouverts (DevPublishedPurchases) : coupés ici comme dans la révision d'avant, pour comparer les Ids.
remplace shared/Config/Features.luau 's/\n\tZoneWeapons3Dev = true,/\n\tZoneWeapons3Dev = false,/; s/\n\tDevPublishedPurchases = true,/\n\tDevPublishedPurchases = false,/' > "$T/coupe.luau" || { rate "ÉCHEC : ZoneWeapons3Dev = true introuvable"; fin; }
jouer() { # $1 = passe, $2 = partie ("" : toutes), $3 = remplacement (mutant)
	local f="$T/run-$1-$2.luau"
	{
		echo "VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false); BAVARD = false; PASSE = \"$1\"; PARTIE = $([ -n "$2" ] && echo "\"$2\"" || echo nil); SOURCES = {}"
		cat "$T/actuel.luau"
		case "$2" in "" | avant | liste) cat "$T/avant.luau" ;; esac # les autres parties ne comparent pas à la révision d'avant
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
	passe dev 1370
	passe prod 50
	passe coupe 50
fi

mutant() { # $1 = nom, $2 = passe, $3 = partie, $4 = fichier (depuis src/), $5 = programme perl, $6 = vérification qui doit rougir
	case "${MUTANTS:-1}" in 1 | *"$1"*) ;; *) return ;; esac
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
	TO=shared/Config/Tools.luau; DS=server/Services/DataService.luau
	mutant vendue-sans-modele dev liste $TO 's/\(tool\.NeedsModel and not placed\[tool\.Id\]\)/false/' "aucun modèle : la liste d'avant"
	mutant sans-poignee dev liste $TO 's/if handle == nil or not handle:IsA\("BasePart"\) then/if model == nil then/' "modèle sans pièce Handle : pas vendu"
	mutant sans-animations dev liste $TO 's/\t\t\t\ttable\.insert\(missing, name\)\n//' "nigiri et hache sans animations : la liste d'avant"
	mutant sans-attente dev liste $TO 's/\t\ttable\.insert\(names, `ToolIdle_\{tool\.Idle\}`\)\n//' "hache, l'attente manque : pas vendue"
	mutant id-vide dev liste $TO 's/ or string\.match\(animation\.AnimationId, "%w\+\$"\) == nil then/ then/' "hache, un coup manque (AnimationId vide) : pas vendue"
	mutant ordre dev liste $TO 's/(\t\{ Id = "CatPaw"[^\n]*\n)(\t\{ Id = "RopeToy"[^\n]*\n)/$2$1/' "tous les modèles : les 39 armes dans l'ordre"
	mutant puissance dev valeurs $TO 's/Power = 5_100_000/Power = 5_900_000/' "BeerTankard : puissance"
	mutant prix dev valeurs $TO 's/Price = 9\.2e21/Price = 9.2e20/' "JackalSceptre : prix"
	mutant zone-visee dev valeurs $TO 's/(Id = "MochiMallet".*?TargetZones = )\{ 7, 7 \}/$1\{ 1, 1 \}/' "MochiMallet : dégâts d'un coup"
	mutant hache-voile-gardee dev liste $TO 's/ or Replaced\[tool\.Id\] ~= nil then/ then/' "BeardedAxe seule"
	mutant kit dev valeurs shared/Config/Zones.luau 's/then "BeardedAxe" else "SailAxe"/then "VikingShield" else "SailAxe"/' "zone 9 : PV de la vitrine"
	mutant dev-partout prod avant $TO 's/features\.ZoneWeapons3Dev == true and \(require :: any\)\(script\.Parent:FindFirstChild\("GameEnv"\)\)\.IsDevLike == true/features.ZoneWeapons3Dev == true/' "prod : aucun attribut écrit"
	mutant interrupteur-ignore coupe avant $TO 's/return ok and on == true\nend\)\(\)\nlocal placed/return true\nend)()\nlocal placed/' "coupe : Config/Tools comme avant"
	mutant client-seul dev client $TO 's/if type\(sent\) == "string" then/if false then/' "client, Assets pas encore arrivés : la liste du serveur"
	mutant edit-ecrit dev client $TO 's/if isServer and \(RunService:IsRunning\(\) or not RunService:IsStudio\(\)\) then/if isServer then/' "Edit : rien n'est écrit dans la place"
	mutant zone-fermee dev client $TO 's/placed\.BeardedAxe and ZONE_ODDS\[9\] ~= nil/placed.BeardedAxe/' "zone 9 fermée : rien n'est remplacé"
	mutant ancien-repli dev valeurs $TO 's/(Id = "LobsterClaw".*?)Before = \{\}/$1Before = { Idle = "TikiClub", HitAnimations = { "Hit_Tiki_Smash", "Hit_Tiki_Swing", "Hit_Tiki_Uppercut" } }/' "LobsterClaw : ses coups, jamais ceux d'une autre arme"
	mutant contrat dev valeurs shared/Contract/Animations.luau 's/Name = `\{hit\}_Full`/Name = `{hit}_Plein`/' "Hit_CatPaw_Scratch_Full au contrat"
	mutant muet dev valeurs shared/Anim/MarkerSounds.luau 's/Anim = `\{hit\}_Full`/Anim = `{hit}_Plein`/' "Hit_CatPaw_Scratch : son"
	mutant arret dev valeurs $TO 's/HitStop = 0\.07/HitStop = 0.1/' "Hit_BeardedAxe_Hook : arrêt sur image"
	mutant icone dev valeurs server/Services/ContractChecker.luau 's/table\.insert\(OTHER_ICON_IDS, "TOOL_" \.\. weapon\.Id\)/table.insert(OTHER_ICON_IDS, "TOOL_" .. weapon.Id) break/' "Hammerhead : icône"
	mutant jamais-appelee dev conversion $DS 's/pcall\(replaceWeapons :: any, profile\.Data, migrationLog\)/true, nil/' "dev, équipée : armes dans la sauvegarde"
	mutant sans-condition dev conversion $TO 's/if placed\.BeardedAxe and ZONE_ODDS\[9\] ~= nil then/if ZONE_ODDS[9] ~= nil then/' "dev, équipée : modèle absent, profil intact"
	mutant en-prod prod conversion $TO 's/if placed\.BeardedAxe and ZONE_ODDS\[9\] ~= nil then/if true then/' "prod, équipée : armes dans la sauvegarde"
	mutant en-double dev conversion $DS 's/local given = table\.find\(tools\.Owned, new\) == nil/local given = true/' "dev, déjà convertie : armes dans la sauvegarde"
	mutant pas-equipee dev conversion $DS 's/\n\t\t\ttools\.Equipped = new\n/\n/' "dev, équipée : armes dans la sauvegarde"
	mutant equipee-de-force dev conversion $DS 's/local equipped = tools\.Equipped == old/local equipped = true/' "dev, possédée, pas équipée : armes dans la sauvegarde"
	mutant ancienne-perdue dev conversion $DS 's/(\n\t\tif given then\n\t\t\ttable\.insert\(tools\.Owned, new\))/\n\t\ttable.remove(tools.Owned, table.find(tools.Owned, old))$1/' "retour arrière : Sail Axe encore possédée"
	mutant donnee-a-tous dev conversion $DS 's/if table\.find\(tools\.Owned, old\) == nil then\n\t\t\tcontinue/if false then\n\t\t\tcontinue/' "dev, jamais eue : armes dans la sauvegarde"
fi
fin
