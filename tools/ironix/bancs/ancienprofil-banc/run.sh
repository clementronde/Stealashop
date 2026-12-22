#!/usr/bin/env bash
# Banc ancienprofil (Cantin, 29/11 ; lot sauvegarde du 22/12) : un joueur de la PROD perd-il quelque chose en arrivant avec un vieux
# profil dans la version d'aujourd'hui ? VRAIS ProfileStore, DataService et une quarantaine de services, sur un faux Roblox à plusieurs
# serveurs (monde.luau) ; profils fabriqués à la main (profils.luau), aucune donnée réelle. Parties (tests.luau) : formats, deploiement
# (vrai code de la PROD du 20/12 puis celui d'aujourd'hui), contenus, types, pannes, recus. Deux passes, jeu PROD et jeu DEV, puis des
# mutants (copies temporaires, chacun DOIT rougir sur la vérification nommée).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok      MUTANTS=0 : sans les mutants
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$H/../../../..}"; ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
ROOT="$(cd "$ROOT" && pwd)" || exit 1
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc ancienprofil"
ANCIEN=47120c77 # version en PROD du 20/12
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
w() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
total=0; fails=0
rate() { echo "$1"; total=$((total + 1)); fails=$((fails + 1)); }
fin() { echo "$NAME : $total vérification(s), $fails échec(s)"; [ "$fails" -eq 0 ]; exit $?; }

sources() { # $1 = dossier src, $2 = version -> SOURCES[version][chemin sans « server/ »]
	( cd "$1" && find shared server -name '*.luau' | grep -v legacy | sort ) | awk -v root="$1" -v v="$2" 'BEGIN { printf "SOURCES[\"%s\"] = {}\n", v } { f = $0; k = f; sub(/^server\//, "", k); p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"][\"%s\"] = [==========[\n%s\n]==========]\n", v, k, c }'
}
mkdir -p "$T/p"
if ! git -C "$ROOT" archive "$ANCIEN" src 2>/dev/null | tar -x -C "$T/p"; then
	rate "ÉCHEC : version $ANCIEN absente de ce dépôt (git archive), banc INCOMPLET"; fin
fi
sources "$ROOT/src" actuel > "$T/actuel.luau"
sources "$T/p/src" 20-12 > "$T/ancien.luau"

jouer() { # $1 = passe, $2 = partie ("" : toutes), $3 = remplacement de source (mutant) -> sortie luau
	local f="$T/run-$1-$2.luau"
	{
		echo "VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false); BAVARD = false; PASSE = \"$1\"; PARTIE = $([ -n "$2" ] && echo "\"$2\"" || echo nil); SOURCES = {}"
		cat "$T/actuel.luau" "$T/ancien.luau"
		if [ -n "${3:-}" ]; then cat "$3"; fi
		cat "$H/monde.luau" "$H/profils.luau" "$H/tests.luau" | tr -d '\r'
	} > "$f"
	timeout 300 "$LUAU" "$(w "$f")" 2>&1
}
compte() { printf '%s\n' "$1" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1 | sed -E 's/^([0-9]+) .*, ([0-9]+) .*/\1 \2/'; }
passe() { # $1 = passe, $2 = nombre minimal de vérifications (une partie sautée se voit)
	local out cf
	out=$(jouer "$1" ""); cf=$(compte "$out")
	if [ -z "$cf" ]; then printf '%s\n' "$out" | tail -25; rate "$NAME passe $1 : arrêté avant la fin (erreur ci-dessus)"; return; fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep "ÉCHEC" || true; fi
	echo "  passe $1 : ${cf% *} vérification(s), ${cf#* } échec(s)"
	total=$((total + ${cf% *})); fails=$((fails + ${cf#* }))
	if [ "${cf% *}" -lt "$2" ]; then rate "ÉCHEC passe $1 : ${cf% *} vérifications, au moins $2 attendues"; fi
}
passe prod 1210
passe dev 1185 # sans les reçus ni les gamepasses : les Ids du DEV sont autres

mutant() { # $1 = nom, $2 = partie, $3 = fichier (sans src/server/), $4 = programme perl, $5 = vérification qui doit rougir
	local out
	tr -d '\r' < "$ROOT/src/server/$3" > "$T/m0.luau"; perl -0pe "$4" < "$T/m0.luau" > "$T/m1.luau"
	total=$((total + 1))
	if cmp -s "$T/m0.luau" "$T/m1.luau"; then echo "  mutant $1 : NON APPLIQUÉ"; fails=$((fails + 1)); return; fi
	{ printf 'SOURCES["actuel"]["%s"] = [==========[\n' "$3"; cat "$T/m1.luau"; printf '\n]==========]\n'; } > "$T/m.luau"
	out=$(jouer prod "$2" "$T/m.luau")
	if printf '%s\n' "$out" | grep "^ÉCHEC" | grep -qF -- "$5"; then
		echo "  mutant $1 : rouge comme attendu ($5)"
	else
		echo "  mutant $1 : PAS ROUGE sur « $5 »"; printf '%s\n' "$out" | tail -4 | cut -c1-300; fails=$((fails + 1))
	fi
}
if [ "${MUTANTS:-1}" != 0 ]; then
	DS=Services/DataService.luau; MS=Services/MonetizationService.luau; PS=Packages/ProfileStore.luau
	mutant champ-perdu formats $DS 's/\n\tprofile:Reconcile\(\)/\n\tprofile:Reconcile()\n\tprofile.Data.HeldReceipts = nil/' "HeldReceipts"
	mutant objet-inconnu-efface contenus $DS 's/(\n\t\t\tcounts\[id\] = \(counts\[id\] or 0\) \+ 1)/$1\n\t\t\tentry.Id = nil/' "objet hors catalogue : gardé tel quel"
	mutant colis-perdu formats $DS 's/\n\t\tboxes\[uid\] = box\n/\n/' "Items"
	mutant colis-en-double formats $DS 's/\n\t\tlocal uid = boxUid\n/\n\t\tlocal uid = boxUid .. "-bis"\n\t\titems[boxUid] = { Id = def.Id, Source = "NPC", At = 1, Zone = 1 }\n/' "Items"
	mutant economie-convertie-deux-fois formats $DS 's/(local have: number = EconomyProfile\.ProfileVersion\(data\))/data.Economy, data.EconomyWeightV2 = nil, nil\n\t$1/' "Cash"
	mutant catalogue-converti-deux-fois formats $DS 's/\n\tdata\.ItemCatalog = want/\n\tdata.ItemCatalog = nil/' "ItemCatalog"
	mutant don-a-refaire-double recus $MS 's/(delivered = 0.*?pcall\(grant, player, data, sale\)\n\t\tif ok then\n)\t\t\tpending\[purchaseId\] = nil\n/$1/s' "don à refaire : pas redonné aux passages suivants"
	mutant recu-pas-note recus $MS 's/\n\t\tpurchases\[purchaseId\] = os\.time\(\)\n/\n/' "reçu neuf : 10 min de revenu, une seule fois"
	mutant recu-accepte-sans-ecriture recus $MS 's/local saved = DataService\.SaveAsync\(player, function\(last: any\): boolean\n\t\tlocal list/local saved = true or DataService.SaveAsync(player, function(last: any): boolean\n\t\tlocal list/' "magasin en panne : reçu jamais accepté sans être écrit"
	mutant vide-par-dessus pannes $PS 's/if type\(latest_data\.Data\) == "table" and type\(latest_data\.MetaData\) == "table" and/if false and/' "aucune écriture vide"
	mutant verrou-ignore pannes $PS 's/if active_session == nil then\n(\t+latest_data\.MetaData\.ActiveSession = \{PlaceId)/if true then\n$1/' "messagerie : le second serveur a l'achat du premier"
	mutant verrou-garde pannes $PS 's/(session_owns_profile == true.*?)latest_data\.MetaData\.ActiveSession = nil/$1local _ = nil/gs' "verrou rendu"
	mutant plaques-perdues-a-l-arret pannes $DS 's/if profiles\[player\] == profile and shutdownCashSafe\(\) then/if false then/' "arrêt : les 6 joueurs enregistrés"
fi
fin
