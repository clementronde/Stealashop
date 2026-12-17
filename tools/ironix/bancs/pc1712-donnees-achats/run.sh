#!/usr/bin/env bash
# Banc pc1712-donnees-achats (T-792, Cantin 17/12 tard : parcours vérifié par Claude ; PaidEffectKept, décision n° 13) :
# compte acheteur (×2 et ×16 Cash, VIP, ×2 et ×64 Speed) avec les ventes coupées (CashTiers, VIPPass, TrainingTiers à false) :
# les effets payés restent actifs dans la vraie chaîne. Les vrais tests du banc achatsdecisions (lus sur place, jamais
# modifiés), passes « on » (boutique allumée) et « coupee-on » (boutique coupée), sur l'arbre tel quel, avec dans une copie
# temporaire les trois attentes devenues périmées par L-886 (Clément 14/12, Features.VipAndX2Boosts, allumé partout :
# VIP +15 % de revenus ET +15 % de gains du tapis, au lieu de +10 % de revenus seulement), en littéraux :
#   VIP.IncomeBonus 0,15 ; Kim (×16 Cash, VIP) : (1 + 15 %) × 16 = ×18,4 ; Kim (×64 Speed, VIP) : 64 × (1 + 15 %) = ×73,6.
# La ligne « palier de 5 min » de l'ancien écran de repli (somme écrite dans le nom de la case) est retirée de la copie :
# l'écran v23 en service montre la somme dans RewardValue (banc recompenses1412) ; la somme versée = somme affichée reste
# contrôlée (R1, R2 versement). Les autres contrôles du banc sont gardés tels quels.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète ; PASSES_PC="preuve coupee-preuve" : preuve du rouge (doit échouer)
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
A="$ROOT/tools/ironix/bancs/achatsdecisions-banc"
NAME="banc pc1712-donnees-achats"
grep -q "^	VipAndX2Boosts = true," "$ROOT/src/shared/Config/Features.luau" || { echo "$NAME : VipAndX2Boosts n'est plus allumé : attentes à revoir : 0 vérification(s), 1 échec(s)"; exit 1; }
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/achatsdecisions-banc"
cp "$A/run.sh" "$T/achatsdecisions-banc/run.sh"
tr -d '\r' < "$A/tests.luau" | perl -0pe '
	my $n = 0;
	$n += s/check\(Mon\.VIP\.IncomeBonus == 0\.1 and /check(Mon.VIP.IncomeBonus == 0.15 and Mon.VIP.SpeedBonus == 0.15 and /;
	$n += s/"VIP \+10 %, boost ×2 argent, 50 \$ par minute au moins"/"VIP +15 % revenus et tapis (L-886), boost ×2 argent, 50 \$ par minute au moins"/;
	$n += s/check\(near\(gk, 17\.6, 1e-9\), `Kim \(×2 \+ ×16 Cash, VIP\) : \(1 \+ 10 %\) × 16 = ×17\.6/check(near(gk, 18.4, 1e-9), `Kim (×2 + ×16 Cash, VIP) : (1 + 15 %) × 16 = ×18.4 (L-886)/;
	$n += s/check\(rk == 64 and rl == 4, `Kim \(×2 Speed, ×64 Speed\) : ×\{rk\} \(attendu ×64\)/check(near(rk, 73.6, 1e-9) and rl == 4, `Kim (×2 Speed, ×64 Speed, VIP) : ×{rk} (attendu 64 × 1,15 = ×73.6, L-886)/;
	$n += s/\ncheck\(string\.find\(rowText, Format\.money\(want2\), 1, true\) ~= nil, [^\n]*\n/\n/;
	die "pc1712 : $n remplacement(s) sur 5, tests du banc achatsdecisions changés\n" unless $n == 5;
' > "$T/achatsdecisions-banc/tests.luau" || { echo "$NAME : copie des tests impossible : 0 vérification(s), 1 échec(s)"; exit 1; }
out=$(VERBOSE="${VERBOSE:-}" bash "$T/achatsdecisions-banc/run.sh" "$ROOT" ${PASSES_PC:-on coupee-on} 2>&1)
printf '%s\n' "$out" | if [ "${VERBOSE:-}" = "1" ]; then cat; else grep -E "ÉCHEC|ERREUR|EN ATTENTE" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc achatsdecisions .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -20
	echo "$NAME : arrêté avant la fin : 0 vérification(s), 1 échec(s)"
	exit 1
fi
c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
printf '%s\n' "$out" | grep -E "^  (on|coupee-on) : " || true
echo "$NAME : $c vérification(s), $f échec(s)"
[ "$c" -gt 0 ] || exit 1
exit $((f > 0))
