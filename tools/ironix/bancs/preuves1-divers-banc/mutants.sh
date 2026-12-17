#!/usr/bin/env bash
# Mutants du banc preuves1-divers (lot PREUVES-1) : chaque mutant change une ligne du code dans une copie temporaire de src
# (jamais le dépôt) et la partie du banc qui prouve le critère doit rougir. Sortie : mutants.out (à côté de ce script).
#   bash mutants.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
OUTF="$ME/mutants.out"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
: > "$OUTF"
echo "Mutants preuves1-divers, arbre src $(git -C "$ROOT" rev-parse HEAD:src 2>/dev/null) ($(date '+%d/%m %H:%M'))" | tee -a "$OUTF"
rouges=0
verts=0
# mutant <nom> <partie> <fichier sous src> <perl : substitution, doit changer exactement une fois>
mutant() {
	local name="$1" part="$2" file="$3" sub="$4" n out rc
	rm -rf "$TMP/m"; mkdir -p "$TMP/m"; cp -r "$ROOT/src" "$TMP/m/src"
	n=$(perl -0 -e 'my $s = shift; local $/; my $t = <STDIN>; my $n = eval "\$t =~ $s"; print $n || 0;' "$sub" < "$TMP/m/src/$file")
	if [ "$n" != "1" ]; then
		echo "$name : motif trouvé $n fois au lieu d'une : MUTANT INVALIDE" | tee -a "$OUTF"
		verts=$((verts + 1))
		return
	fi
	perl -0pi -e "$sub" "$TMP/m/src/$file"
	out=$(PARTS="$part" bash "$ME/run.sh" "$TMP/m" 2>&1); rc=$?
	if [ $rc -ne 0 ]; then
		echo "$name : ROUGE (attendu)" | tee -a "$OUTF"
		printf '%s\n' "$out" | grep -E "ÉCHEC|vérification" | sed 's/^/    /' | head -12 | tee -a "$OUTF"
		rouges=$((rouges + 1))
	else
		echo "$name : VERT, le banc ne voit pas ce mutant" | tee -a "$OUTF"
		printf '%s\n' "$out" | tail -3 | sed 's/^/    /' | tee -a "$OUTF"
		verts=$((verts + 1))
	fi
}
# T-474 : Skip du chargement.
mutant "T-474 m1 (Skip n'écrit plus LoadingDone)" chargement first/LoadingScreen.local.luau 's/closed = true(\r?\n)\tmarkDone\(\)\r?\n/closed = true${1}/'
mutant "T-474 m2 (contrôles pas rendus)" chargement first/LoadingScreen.local.luau 's/held:Enable\(\)/held:Disable()/'
mutant "T-474 m3 (Skip à 8 s)" chargement first/LoadingConfig.luau 's/SkipDelay = 5,/SkipDelay = 8,/'
# T-539 : armes.
mutant "T-539 m1 (WeaponsV2 ignoré : 9 armes)" armes shared/Config/Tools.luau 's/return features\.WeaponsV2 == true or \(features\.WeaponsV2Dev == true and env\.IsDevLike == true\)/return false/'
mutant "T-539 m2 (arme achetée jamais équipée)" armes server/Services/ShopService.luau 's/local stronger = equipped == nil or toolPower\(tool\) > toolPower\(equipped\)/local stronger = false/'
mutant "T-539 m3 (achat sans être au comptoir)" armes server/Services/ShopService.luau 's/if not isNearShop\(player, WEAPON_SHOP_TAG\) and not isBannerTool\(player, tool\) then/if false then/'
# T-797 : roue fermée à la sortie.
mutant "T-797 m1 (lot d'un écran fermé jamais annoncé)" roue client/Controllers/WheelController.luau 's/\(show :: any\)\(message, "Info"\)/local _ = show/'
mutant "T-797 m2 (sortie de zone sans fermeture)" roue client/Controllers/WheelController.luau 's/Hub\.ExitMargin\)\) then(\r?\n\t\t)close\(\)/Hub.ExitMargin)) then${1}return/'
# T-858 : cartes « Soon ».
mutant "T-858 m1 (Id 0 vendu comme un produit créé)" boutique client/Controllers/RobuxShopController.luau 's/if id == 0 or notReady\(offer\) then/if notReady(offer) then/'
mutant "T-858 m2 (carte ×2 Cash montrée interrupteur éteint)" boutique shared/Config/Monetization.luau 's/(\{ Key = "CashX2", Id = 0, [^\n]*?)Ready = VIP_X2,/${1}Ready = true,/'
echo "bilan : $rouges mutant(s) rouge(s), $verts vert(s) ou invalide(s)" | tee -a "$OUTF"
exit $((verts > 0))
