#!/usr/bin/env bash
# Mutants du banc chancenouveau, dans des copies temporaires de src : chacun doit faire rougir le banc.
#   bash mutants.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"; ROOT="${1:-/c/StealAShop}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
S=server/Services/NewPlayerLuckService.luau; O=shared/OpenLuck.luau; L=shared/Config/LuckP3.luau
bad=0; n=0
m() { # m <nom> <fichier> <texte> <remplacement> [texte 2, remplacement 2 dans le même fichier]
	n=$((n + 1)); rm -rf "$TMP/src"; cp -r "$ROOT/src" "$TMP/src"
	if ! FROM="$3" TO="$4" perl -0pi -e 'BEGIN { $n = 0 } $n = s/\Q$ENV{FROM}\E/$ENV{TO}/; END { exit($n == 1 ? 0 : 1) }' "$TMP/src/$2"; then echo "  $1 : texte introuvable"; bad=$((bad + 1)); return; fi
	out="$(SRC_MUTANT="$TMP/src" TIRAGES=20000 bash "$ME/run.sh" "$ROOT")"
	if printf '%s' "$out" | grep -q "arrêté avant la fin"; then echo "  $1 : banc arrêté (ne compte pas)"; bad=$((bad + 1))
	elif printf '%s\n' "$out" | grep -q "ÉCHEC"; then echo "  $1 : rouge ($(printf '%s\n' "$out" | grep -m1 ÉCHEC | cut -c1-140))"
	else echo "  $1 : PAS VU"; bad=$((bad + 1)); fi
}
m jamais-finie "$S" 'played < Config.Seconds' 'played < math.huge'
m borne "$S" 'played < Config.Seconds' 'played <= Config.Seconds'
m partie-seule "$S" 'TelemetryService.GetPlaySeconds(player)' '(TelemetryService.GetPlaySeconds(player) or 0) - data.Lifetime.PlaySeconds'
m sans-marque "$S" ' or data.NewPlayerLuck ~= true' ''
m vieux-marque "$S" 'lifetime.PlaySeconds == 0 and ' ''
m braquage-oublie "$S" ' and lifetime.Heists == 0' ''
m interrupteur-ignore "$S" '	if not LiveFeatures.On(FEATURE) then' '	if false then'
m marque-coupe "$S" ' or not LiveFeatures.On(FEATURE)' ''
m essai-en-prod "$S" 'RunService:IsStudio() or ProductIds.IsDev' 'true'
m attribut-client "$S" '		data.NewPlayerLuck = true' '		data.NewPlayerLuck = true; player:SetAttribute("NewPlayerLuck", true)'
m partout "$O" 'if events == nil and OpenLuck.NewPlayer' 'if OpenLuck.NewPlayer'
m source-oubliee "$L" '		add(boosts.NewPlayer)' ''
m multipliee "$L" '		add(boosts.NewPlayer)' '		total = math.max(total, 1) * factor(boosts.NewPlayer, 1)'
m facteur shared/Config/NewPlayerLuck.luau 'Factor = 2,' 'Factor = 3,'
echo "mutants chancenouveau : $((n - bad)) rouges sur $n"
exit $((bad > 0))
