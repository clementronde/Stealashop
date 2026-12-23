#!/usr/bin/env bash
# Banc convoite (L-1007, 22/12 ; Features.CovetedItems / CovetedItemsDev) : nombre de vols réussis entre joueurs gardé sur l'objet.
# VRAIS CovetedService, PvPService, CarryService, DisplayService, HeldItemService, RevengeService, RebirthService, PawnShopService,
# AdminService, DataService et ProfileStore sur le faux Roblox à plusieurs serveurs de ../ancienprofil-banc/monde.luau. Passes : dev
# (dépôt tel quel, jeu DEV), coupe (interrupteurs à false), prod (dépôt tel quel, jeu PROD), puis un mutant par règle (copies
# temporaires, chacun DOIT rougir sur la vérification nommée). Passe feu (23/12, feu.luau) : place du feu, suivi du flottement
# (vrai ItemIdleController), texte, couleurs, 4 feux au plus, sur un monde à CFrame complètes.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok      MUTANTS=0 : sans les mutants      PARTIE=<nom>
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$H/../../../..}"; ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
ROOT="$(cd "$ROOT" && pwd)" || exit 1
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc convoite"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
w() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
total=0; fails=0
rate() { echo "$1"; total=$((total + 1)); fails=$((fails + 1)); }
fin() { echo "$NAME : $total vérification(s), $fails échec(s)"; [ "$fails" -eq 0 ]; exit $?; }
if [ ! -f "$ROOT/src/server/Services/CovetedService.luau" ]; then rate "ÉCHEC : CovetedService absent (arbre d'avant L-1007)"; fin; fi

( cd "$ROOT/src" && { find shared server -name '*.luau' | grep -v legacy | sort; printf 'client/Controllers/%s.luau\n' CovetedFxController ItemIdleController; } ) | awk -v root="$ROOT/src" 'BEGIN { print "SOURCES = { actuel = {} }" } { f = $0; k = f; sub(/^server\//, "", k); p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"actuel\"][\"%s\"] = [==========[\n%s\n]==========]\n", k, c }' > "$T/src.luau"
# Le faux Roblox, avec Instance.new rendu au banc (server.instance).
tr -d '\r' < "$H/../ancienprofil-banc/monde.luau" | perl -0pe 's/\n\tserver\.require = env\.require\n/\n\tserver.require = env.require\n\tserver.instance = env.Instance.new\n/' > "$T/monde.luau"
grep -q "server.instance" "$T/monde.luau" || { rate "ÉCHEC : monde.luau a changé (server.instance pas posé)"; fin; }

jouer() { # $1 = passe, $2 = partie ("" : toutes), $3 = remplacement de source (mutant)
	local f="$T/run-$1-$2.luau"
	{
		echo "VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false); BAVARD = false; PASSE = \"$1\"; PARTIE = $([ -n "$2" ] && echo "\"$2\"" || echo nil)"
		cat "$T/src.luau"
		if [ "$1" = coupe ]; then
			echo 'do local f, n = string.gsub(SOURCES.actuel["shared/Config/Features.luau"], "\n\tCovetedItemsDev = true,", "\n\tCovetedItemsDev = false,"); assert(n == 1, "interrupteur pas posé"); SOURCES.actuel["shared/Config/Features.luau"] = f end'
		fi
		if [ -n "${3:-}" ]; then cat "$3"; fi
		if [ "$1" = feu ]; then tr -d '\r' < "$H/feu.luau"; else cat "$T/monde.luau"; tr -d '\r' < "$H/tests.luau"; fi
	} > "$f"
	timeout 300 "$LUAU" "$(w "$f")" 2>&1
}
compte() { printf '%s\n' "$1" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1 | sed -E 's/^([0-9]+) .*, ([0-9]+) .*/\1 \2/'; }
passe() { # $1 = passe, $2 = nombre minimal de vérifications
	local out cf
	out=$(jouer "$1" "${PARTIE:-}"); cf=$(compte "$out")
	if [ -z "$cf" ]; then printf '%s\n' "$out" | tail -25 | cut -c1-400; rate "$NAME passe $1 : arrêté avant la fin (erreur ci-dessus)"; return; fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep "ÉCHEC" || true; fi
	echo "  passe $1 : ${cf% *} vérification(s), ${cf#* } échec(s)"
	total=$((total + ${cf% *})); fails=$((fails + ${cf#* }))
	if [ -z "${PARTIE:-}" ] && [ "${cf% *}" -lt "$2" ]; then rate "ÉCHEC passe $1 : ${cf% *} vérifications, au moins $2 attendues"; fi
}
passe dev 105
passe coupe 65
passe prod 60
passe feu 35

mutant() { # $1 = nom, $2 = passe, $3 = partie, $4 = fichier sous src, $5 = programme perl, $6 = vérification qui doit rougir
	local out key="${4#server/}"
	tr -d '\r' < "$ROOT/src/$4" > "$T/m0.luau"; perl -0pe "$5" < "$T/m0.luau" > "$T/m1.luau"
	total=$((total + 1))
	if cmp -s "$T/m0.luau" "$T/m1.luau"; then echo "  mutant $1 : NON APPLIQUÉ"; fails=$((fails + 1)); return; fi
	{ printf 'SOURCES["actuel"]["%s"] = [==========[\n' "$key"; cat "$T/m1.luau"; printf '\n]==========]\n'; } > "$T/m.luau"
	out=$(jouer "$2" "$3" "$T/m.luau")
	if printf '%s\n' "$out" | grep "^ÉCHEC" | grep -qF -- "$6"; then
		echo "  mutant $1 : rouge comme attendu ($6)"
	else
		echo "  mutant $1 : PAS ROUGE sur « $6 »"; printf '%s\n' "$out" | tail -4 | cut -c1-300; fails=$((fails + 1))
	fi
}
if [ "${MUTANTS:-1}" != 0 ]; then
	CS=server/Services/CovetedService.luau; CC=shared/Config/Coveted.luau; PS=server/Services/PvPService.luau; DS=server/Services/DisplayService.luau
	FX=client/Controllers/CovetedFxController.luau; RS=server/Services/RevengeService.luau; RB=server/Services/RebirthService.luau
	mutant meme-voleur dev vol $CS 's/if by\[key\] or known/if known/' "deux amis en boucle : 2 et pas 7"
	mutant autre-serveur dev serveurs $CS 's/\n\tby\[key\] = true\n/\n/' "autre serveur, même jour : pas recompté"
	mutant jour-suivant dev vol $CS 's/ or mark\.Day < today\(\)//' "jour suivant : le même voleur compte"
	mutant jour-garde dev serveurs $CS 's/\n\tDataService\.OnProfileLoaded\(forgetThieves\)//' "chargé le lendemain : voleurs effacés, nombre gardé"
	mutant nombre-efface dev serveurs $CS 's/\n\t\t\tmark\.By = nil\n/\n\t\t\tmark.By = nil\n\t\t\tmark.Count = 0\n/' "chargé le lendemain : voleurs effacés, nombre gardé"
	mutant horloge dev anciens $CS 's/mark\.Day < today\(\)/mark.Day ~= today()/' "horloge en avance : pas recompté"
	mutant borne dev anciens $CC 's/MaxThieves = 20/MaxThieves = 21/' "mémoire bornée à 20 voleurs"
	mutant champ-perdu dev vol $PS 's/\n\t\tCoveted = if entry then entry\.Coveted else nil,[^\n]*//' "deux amis en boucle : 2 et pas 7"
	mutant champ-perdu-coupe coupe anciens $PS 's/\n\t\tCoveted = if entry then entry\.Coveted else nil,[^\n]*//' "la marque suit l'objet"
	mutant bot-compte dev ailleurs $PS 's/if victim and afterSteal then/if afterSteal then/' "vol au bot : pas compté"
	mutant compte-a-la-prise dev vol $CS 's/(\tif visual then\n)/\tif item then onSteal(player, item) end\n$1/' "vol en cours : pas encore compté"
	mutant rendu-compte dev vol $CS 's/(\tif visual then\n)/\tif item then onSteal(player, item) end\n$1/' "objet rendu en route : pas compté"
	mutant coupe-ecrit coupe vol $CS 's/\n\tif not Coveted\.On\(\) then\n\t\treturn\n\tend//' "coupé : champs de l'objet comme avant"
	mutant coupe-nettoie coupe anciens $CS 's/ or not Coveted\.On\(\)//' "coupé : marque existante laissée telle quelle"
	mutant coupe-montre coupe anciens $CC 's/ and Coveted\.On\(\) then/ then/' "objet déjà marqué exposé"
	mutant prod-allume prod vol shared/Config/Features.luau 's/\n\tCovetedItems = false,/\n\tCovetedItems = true,/' "coupé : champs de l'objet comme avant"
	mutant paliers dev paliers $CC 's/\{ 3, 5, 10 \}/{ 3, 6, 10 }/' "palier de 5 vol(s)"
	mutant expose dev vol $DS 's/\n\tif entry\.Coveted ~= nil then [^\n]*//' "exposé : nombre 1, palier 0"
	mutant porte dev vol $CS 's/\n\tCarryService\.OnCarryStarted\(onCarryStarted\)//' "objet porté : 3 vols, palier 1"
	mutant revanche-oubliee dev revanche $CS 's/if previous then/if false then/' "RevengeService toujours appelé : fiche du vol écrite"
	mutant copie-marquee dev revanche $RS 's/\n\t\tOdds = kept\.Odds,/\n\t\tOdds = kept.Odds, Coveted = { Count = 9 },/' "copie rachetée : repart à 0"
	mutant vieux-reecrit dev anciens $CS 's/(\tfor _, item in data\.Items :: [^\n]*\n)/$1\t\titem.Coveted = item.Coveted or { Count = 0 }\n/' "ancien objet : champs inchangés au chargement"
	mutant client-secours dev client $FX 's/\t\tclear\(entry\)\n\tend\n\ttable\.sort/\t\tif effectOf(entry.tier) == nil then\n\t\t\tReplicatedStorage.Shared:Clone().Parent = model\n\t\tend\n\t\tclear(entry)\n\tend\n\ttable.sort/' "rien de livré : rien de montré"
	mutant client-cumul dev client $FX 's/(local function refresh\(model: Model, entry: Watch\)\n)\tclear\(entry\)\n/$1\tentry.copies = {}\n\tentry.lit = false\n/' "palier changé : un seul effet, le nouveau"
	mutant client-loin dev client $FX 's/if limit <= 0 or distance <= [^\n]* then/if true then/' "caméra à 60 studs"
	mutant client-reste dev client $FX 's/(connection:Disconnect\(\)\n\tend\n)\tclear\(entry\)\n/$1/' "objet parti : effet retiré"
	mutant client-texte-tot dev client $FX 's/label\.Visible = shown/label.Visible = true/' "2 vols : ni aura ni texte"
	mutant client-texte-faux dev client $FX 's/STOLEN x%d"/STOLEN %d"/' "palier 1 : « STOLEN x3 » montré"
	mutant feu-centre feu "" $FX 's/if child:GetAttribute\(ON_LABEL\) == true then/if false then/' "feu 2 studs au-dessus du point"
	mutant feu-suivi feu "" $FX 's/(GetPropertyChangedSignal\("CFrame"\):Connect\(function\(\)\n)\t\t\tplaceOnLabel\(model, entry\)\n/$1/' "pièce qui tourne : le feu reste"
	mutant feu-penche feu "" $FX 's/\n\t\t\tplaceOnLabel\(candidate[^\n]*//' "porté et penché"
	mutant feu-couche feu "" $FX 's/CFrame\.new\(base \+ /point.WorldCFrame.Rotation + (base + /' "feu droit, même sur une pièce couchée"
	mutant feu-etiquette-grande feu "" $FX 's/follow\.height \* factor/follow.height/' "étiquette deux fois plus grande"
	mutant feu-cinq feu "" $CC 's/MaxFires = 4/MaxFires = 5/' "7 objets : 4 feux"
	mutant feu-lointains feu "" $FX 's/a\.rank < b\.rank/a.rank > b.rank/' "7 objets : 4 feux"
	mutant feu-va-et-vient feu "" $CC 's/FireSwapMargin = 1/FireSwapMargin = 0/' "pas de va-et-vient"
	mutant feu-texte-devant feu "" $FX 's/\n\t\t\tfront\.Text = label\.Text//' "texte « x3 » dans StolenLabel et StolenFront"
	mutant feu-couleurs feu "" $FX 's/new\(0, top\)/new(0, bottom)/' "dégradé du palier 1"
	mutant feu-dossier feu "" $FX 's/child\.Visible = shown/child.Visible = true/' "dossier Convoite caché"
	mutant feu-etiquette-eteinte feu "" $FX 's/\(gui == nil or gui\.Enabled\)/true/' "étiquette éteinte : pas de feu"
	mutant feu-reduit feu "" $FX 's/not Settings\.VfxReduced\(Players\.LocalPlayer\)/true/' "VISUAL EFFECTS sur OFF"
	mutant feu-ecoute feu "" $FX 's/entry\.following:Disconnect\(\)/local _ = 0/' "plus rien d'écouté"
fi
fin
