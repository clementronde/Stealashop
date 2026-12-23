#!/usr/bin/env bash
# Banc prodreset (N9, Cantin 21/12 ; Features.ProdProfileReset / ProdProfileResetDev) : RESET sûr d'un profil et RESTORE.
# VRAIS AdminService, DataService, ProfileStore, src/shared, sur un faux Roblox (tests.luau). Quatre passes :
#   dev        le fichier tel quel dans le jeu DEV : refus, copie ratée, départ au milieu, double clic, achat pendant la copie,
#              copie avant effacement, achats gardés, restauration sans double, journal ;
#   prod       le même parcours dans le jeu PROD avec ProdProfileReset = true (copie de src) : permis, journal AdminLog_v1 ;
#   prodcoupe  le fichier tel quel dans le jeu PROD : refusé comme avant (ProdProfileReset = false) ;
#   coupe      jeu DEV, les deux interrupteurs à false : exactement le RESET d'avant, aucune copie.
# Mutants (copies temporaires, chacun DOIT rougir), puis lecture du branchement client.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc prodreset"
if ! grep -q "ProdProfileReset = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$NAME : SAUTÉ, pas d'interrupteur ProdProfileReset : 0 vérification(s), 0 échec(s)"; exit 0
fi
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
w() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
AS=server/Services/AdminService.luau; DS=server/Services/DataService.luau; FE=shared/Config/Features.luau
mkdir -p "$T/base"
( cd "$SRC" && find shared -name '*.luau' | sort; echo server/Packages/ProfileStore.luau; echo $AS; echo $DS ) > "$T/liste"
# commun : tout sauf les trois fichiers qu'une passe ou un mutant change
grep -v -x -e "$AS" -e "$DS" -e "$FE" "$T/liste" | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }' > "$T/commun.luau"
jouer() { # $1 = passe, $2 = AdminService, $3 = DataService, $4 = Features -> sortie luau
	{
		echo "realPrint = print; VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false); PASSE = \"$1\"; SOURCES = {}"
		cat "$T/commun.luau"
		for p in "$AS|$2" "$DS|$3" "$FE|$4"; do printf 'SOURCES["%s"] = [==========[\n' "${p%%|*}"; tr -d '\r' < "${p#*|}"; printf '\n]==========]\n'; done
		tr -d '\r' < "$H/tests.luau"
	} > "$T/run.luau"
	"$LUAU" "$(w "$T/run.luau")" 2>&1
}
compte() { printf '%s\n' "$1" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1 | sed -E 's/^([0-9]+) .*, ([0-9]+) .*/\1 \2/'; }
total=0; fails=0
tr -d '\r' < "$SRC/$FE" > "$T/f-tel.luau"
sed -E 's/^\tProdProfileReset = (true|false),/\tProdProfileReset = true,/' "$T/f-tel.luau" > "$T/f-prod.luau"
sed -E 's/^\tProdProfileReset(Dev)? = (true|false),/\tProdProfileReset\1 = false,/' "$T/f-tel.luau" > "$T/f-coupe.luau"
passe() { # $1 = passe, $2 = Features
	local out cf
	out=$(jouer "$1" "$SRC/$AS" "$SRC/$DS" "$2"); cf=$(compte "$out")
	if [ -z "$cf" ]; then printf '%s\n' "$out" | tail -25; echo "$NAME passe $1 : arrêté avant la fin (erreur ci-dessus)"; total=$((total + 1)); fails=$((fails + 1)); return; fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	echo "  passe $1 : ${cf% *} vérification(s), ${cf#* } échec(s)"
	total=$((total + ${cf% *})); fails=$((fails + ${cf#* }))
}
passe dev "$T/f-tel.luau"
passe prod "$T/f-prod.luau"
passe prodcoupe "$T/f-tel.luau"
passe coupe "$T/f-coupe.luau"

mutant() { # $1 = nom, $2 = passe, $3 = fichier visé (AS ou DS), $4 = programme perl, $5 = assertion qui doit rougir
	local a="$SRC/$AS" d="$SRC/$DS" m="$T/m.luau" out
	tr -d '\r' < "$SRC/${!3}" > "$T/m0.luau"; perl -0pe "$4" < "$T/m0.luau" > "$m"
	total=$((total + 1))
	if cmp -s "$T/m0.luau" "$m"; then echo "  mutant $1 : NON APPLIQUÉ"; fails=$((fails + 1)); return; fi
	if [ "$3" = AS ]; then a="$m"; else d="$m"; fi
	out=$(jouer "$2" "$a" "$d" "$T/f-$(case "$2" in prod | coupe) echo "$2" ;; *) echo tel ;; esac).luau")
	if printf '%s\n' "$out" | grep -E "^ÉCHEC" | grep -qF -- "$5"; then
		echo "  mutant $1 : rouge comme attendu ($5)"
	else
		echo "  mutant $1 : PAS ROUGE sur « $5 »"; printf '%s\n' "$out" | tail -4; fails=$((fails + 1))
	fi
}
mutant copie-ratee-ignoree dev AS 's/if backup == nil or copied == nil then\n\t\t\treturn false, string\.format\(texts\.CopyFailed.*?\n\t\tend/backup, copied = backup or "x", copied or DataService.Get(target)/s' "B copie ratée puis départ : sauvegarde entière"
mutant sans-dettes dev AS 's/"PendingGrants", "HeldReceipts"/"HeldReceipts"/' "D : dette d'achat gardée"
mutant sans-bouclier dev AS 's/"Wheel", "BaseShieldUntil", /"Wheel", /' "D : bouclier de base payé gardé"
mutant bouclier-de-la-copie dev AS 's/\t\tfresh\[field\] = live\[field\]/\t\tif field ~= "BaseShieldUntil" or fresh[field] == nil then fresh[field] = live[field] end/' "E bouclier de base : le temps d'aujourd'hui"
mutant sans-bouclier-ancien coupe AS 's/\told\.BaseShieldUntil, old\.BaseShieldTier, old\.BaseShieldTrial = shieldUntil, shieldTier, shieldTrial\n//' "coupé : bouclier de base payé gardé aussi"
mutant essai-redonne dev AS 's/"BaseShieldTier", "BaseShieldTrial"/"BaseShieldTier"/' "D : essai du bouclier déjà donné"
mutant essai-de-la-copie dev AS 's/\t\tfresh\[field\] = live\[field\]/\t\tif field ~= "BaseShieldTrial" or next(fresh.Items) == nil then fresh[field] = live[field] end/' "E copie d'avant l'essai du bouclier"
mutant essai-redonne-ancien coupe AS 's/shieldTier, shieldTrial\n\tlog/shieldTier, nil\n\tlog/' "coupé : essai du bouclier pas redonné"
mutant sans-palier dev AS 's/"BaseShieldTier", "BaseShieldTrial"/"BaseShieldTrial"/' "D : palier du bouclier gardé"
mutant sans-palier-ancien coupe AS 's/shieldUntil, shieldTier, shieldTrial\n\tlog/shieldUntil, nil, shieldTrial\n\tlog/' "coupé : palier du bouclier gardé"
mutant palier-de-la-copie dev AS 's/\t\tfresh\[field\] = live\[field\]/\t\tif field ~= "BaseShieldTier" or fresh[field] == nil then fresh[field] = live[field] end/' "E palier du bouclier"
mutant sans-cadeaux dev AS 's/"Purchases", "Monetization"/"Purchases"/' "D : gamepasses (achetés, offerts)"
mutant achats-de-la-copie dev AS 's/\t\tfresh\[field\] = live\[field\]/\t\tif next(fresh.Items) == nil or field ~= "PendingGrants" then fresh[field] = live[field] end/' "E dette déjà livrée"
mutant exclusifs-en-double dev AS 's/fresh\.Items\[uid\] = nil -- copie rendue/local _ = nil -- copie rendue/' "E objet exclusif parti depuis"
mutant copie-payee-effacee dev AS 's/item\.Paid == true then/false then/' "D objet ordinaire payé (Paid) gardé"
mutant copie-payee-restauree dev AS 's/item\.Paid == true then/false then/' "E objets payés : gardés"
mutant double-clic dev AS 's/if resetBusy\[target\] then/if false then/' "D double clic : le 2e refusé"
mutant tout-admin dev AS 's/if table\.find\(Admin\.UserIds, call\.admin\.UserId\) == nil then\n\t\treturn false, texts\.ListedOnly/if false then\n\t\treturn false, texts.ListedOnly/' "A admin par le seul rang : refusé"
mutant copie-orpheline-rendue dev DS 's/(\tlocal taken = false\n)/$1\t(data :: any).ResetBackup = key\n/' "C la copie qui n'a pas servi"
mutant copie-vide dev DS 's/Action = action, Data = deepCopy\(data\)/Action = action, Data = deepCopy(TEMPLATE)/' "D copie : l'ancien profil entier"
mutant sans-journal prod AS 's/logged = prodRules or/logged = false or/; s/logged = true -- N9/logged = false -- N9/' "G journal PROD : 7 commandes acceptées"
mutant objet-vole-en-double dev AS 's/table\.insert\(gone, uid\)/local _ = uid/' "E objets volés entre la copie et l'effacement"
mutant liste-pas-lue dev AS 's/\(copy :: any\)\.Items\[uid\] = nil/local _ = uid/' "E objets volés entre la copie et l'effacement"
mutant sans-delai dev DS 's/if os\.clock\(\) >= deadline then\n\t\t\treturn nil, nil/if false then\n\t\t\treturn nil, nil/' "T copie sans réponse : refus"
mutant reponse-tardive-ecrite dev DS 's/if taken or expired\(\) then/if taken then/' "T réponse tardive : aucune copie écrite"
mutant sans-rang-paye dev AS 's/\t\tboard\.Robux = spent\.Robux\n//' "D rang payé de la semaine gardé"
mutant recompenses-dues-effacees dev AS 's/\tkeepWeeklyDue\(live, fresh\)\n//' "D récompenses de semaine dues gardées"
mutant recompenses-dues-effacees-ancien coupe AS 's/\tkeepWeeklyDue\(old, fresh\)\n//' "RESET d'avant : récompenses de semaine dues gardées"
mutant semaine-reglee-redonnee dev AS 's/\t\tto\.Rewarded\[stat\] = math\.max.*?\n//' "E classement réglé depuis la copie : pas redonné"
mutant achat-pendant-copie dev AS 's/(\t)return added\(live\.Purchases/$1if true then return false end\n\t\treturn added(live.Purchases/' "P achat pendant la copie : refus"
mutant echec-dit-reussi prod AS 's/safeOutcome\(player, safe, false, string\.format\(texts\.NotDone, player\.Name, "error"\)\)/safeOutcome(player, safe, true, string.format(texts.Done, player.Name, safe.backup))/' "N error : dit à l'admin"

chk() { total=$((total + 1)); if grep -qF -- "$3" "$SRC/$2"; then :; else echo "ÉCHEC lu : $1"; fails=$((fails + 1)); fi; }
chk "PROD éteinte dans le fichier" $FE '	ProdProfileReset = false,'
chk "DEV allumé" $FE '	ProdProfileResetDev = true,'
chk "client : le mot tapé et le nom de la cible partent" client/Controllers/Admin/PanelV5.luau 'ctx.send("ResetProfile", nil, typed, name)'
chk "vol en cours au renvoi : dépôt refusé, l'objet n'est plus dans le profil" server/Services/PvPService.luau 'same = entry ~= nil and entry.Id == theft.ItemId'
chk "client : la confirmation dit ce qui part" shared/Config/Admin.luau 'Bought cash, speed and treadmill levels are lost too.'
chk "client : bouton RESET montré en PROD seulement avec l'interrupteur" client/Controllers/AdminController.luau 'v5Flag("ProdProfileReset")'
echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]
