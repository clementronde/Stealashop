#!/usr/bin/env bash
# Preuve du rouge du banc preuves1-boutique (lot PREUVES-1, 17/12) : chaque mutant change une ligne du vrai code dans une
# copie temporaire de src (le dépôt n'est jamais touché) ; le banc doit rougir sur l'assertion du critère visé.
#   bash mutants.sh [racine du dépôt]   (sortie gardée dans mutants.out à côté)
# Un mutant dont la ligne n'est plus trouvée compte comme échec de l'outil (le banc ne prouverait plus rien).
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
ok=0; ko=0
# id | critère | fichier sous src | motif perl (ligne exacte) | remplacement | assertion qui doit rougir
MUTANTS=(
	"M136a|T-136|server/Services/DisplayService.luau|\tdata.Display\[tostring\(slot\)\] = nil|\t-- mutant : présentoir jamais libéré|T-136 retrait"
	"M136b|T-136|server/Services/DisplayService.luau|\ttable.sort\(candidates, function\(a: Candidate, b: Candidate\): boolean|\ttable.sort(candidates, function(b: Candidate, a: Candidate): boolean|T-136 « Display Best »"
	"M283|T-283|client/Controllers/ShopBuildController.luau|\t\tsetBusy\(plot, -1\)|\t\tsetBusy(plot, 0)|T-283 le panneau des présentoirs revient"
	"M318|T-318|shared/ShopFloor.luau|\treturn ShopFloor.NextSlot\(bought - 1, stands\)|\treturn ShopFloor.NextSlot(bought, stands)|T-318"
	"M384|T-384|shared/Config/Mutations.luau|\tlocal effectFactor = if effect then effect.IncomeMultiplier else 1|\tlocal effectFactor = 1|T-384 mutation Gold"
	"M561a|T-561|server/Services/ShopService.luau|local SIGN_REACH = 30|local SIGN_REACH = 32|T-561 serveur"
	"M561b|T-561|client/Controllers/UpgradeController.luau|local PROMPT_DISTANCE = 8|local PROMPT_DISTANCE = 10|T-561 invite de repli"
)
for m in "${MUTANTS[@]}"; do
	IFS='|' read -r id crit file pat rep want <<< "$m"
	copy="$TMP/$id/src"
	mkdir -p "$TMP/$id"; cp -r "$ROOT/src" "$copy"
	n=$(PAT="$pat" REP="$rep" perl -i -ne 'BEGIN { $n = 0; $p = $ENV{PAT}; $r = $ENV{REP}; $r =~ s/\\t/\t/g } my $e = $_ =~ s/\r?\n\z//r; if ($e =~ /^$p$/) { $n++; print "$r\n" } else { print } END { print STDERR "$n\n" }' "$copy/$file" 2>&1 >/dev/null)
	if [ "$n" != "1" ]; then
		echo "$id ($crit) : ligne visée trouvée $n fois dans $file : OUTIL CASSÉ"
		ko=$((ko + 1)); continue
	fi
	out=$(P1B_SRC="$copy" P1B_PASSES=coupee bash "$ME/run.sh" "$ROOT" 2>&1); rc=$?
	hits=$(printf '%s\n' "$out" | grep -F "ÉCHEC" | grep -cF "$want")
	if [ "$rc" -ne 0 ] && [ "$hits" -gt 0 ]; then
		echo "$id ($crit) : ROUGE comme attendu ($hits assertion(s) « $want » en échec) — $file : $rep"
		printf '%s\n' "$out" | grep -F "ÉCHEC" | grep -F "$want" | head -3 | sed 's/^/    /'
		ok=$((ok + 1))
	else
		echo "$id ($crit) : PAS ROUGE (code $rc, $hits assertion visée en échec) — le banc ne prouve pas ce critère"
		printf '%s\n' "$out" | tail -5 | sed 's/^/    /'
		ko=$((ko + 1))
	fi
done
echo "mutants preuves1-boutique : $ok rouge(s) attendu(s), $ko anomalie(s)"
exit $((ko > 0))
