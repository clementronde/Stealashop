#!/usr/bin/env bash
# Mutants du banc revenge2212 : une règle retirée à la fois, dans la copie de src de run.sh (REVENGE_MUTANT), jamais dans le
# dépôt. Vert ici = chaque mutant a fait échouer au moins une vérification. Lancés 4 à la fois.
#   prix       Épique à 19 R$                       poids, mutation  copie sans son poids, sans sa mutation
#   dernier    le reçu livre le dernier vol du palier, pas la fenêtre payée
#   fichegardee  fiche gardée après le don : un autre reçu redonne l'objet
#   sanssauve  fenêtre ouverte avant la sauvegarde  plein       refus à l'inventaire plein
#   deuxfenetres  seconde fenêtre pendant la première
#   limite     limite du jour pas vérifiée à la demande   sens  l'autre sens de la paire oublié
#   parti      acheteur parti oublié par le serveur  jour       le jour ne change jamais
#   exclusif   objet de la caisse exclusive proposé  autrui     le vol d'un autre joueur est accepté
#   tard       pas de délai après le vol             borne      fiches sans plafond
#   vieux      champ abîmé pas remis en état         oubli      demande sans reçu bloquante pour toujours
#   tropvite   demande encore payable libérée au retour    index  vol compté à la livraison
#   rangement  erreur de rangement : don refait      id0 (id0)  produit pas créé proposé
#   coupe (off)  offre interrupteur coupé            recucoupe (off)  copie payée pas livrée interrupteur coupé
#   bot (vol)  AfterSteal pour un vol au bot         volcasse (vol)  erreur d'AfterSteal qui casse le vol
# Relecture du 22/12 :
#   limiterecu   limite pas revue au reçu d'une fiche Asked      arretbrutal  Seen pas sauvegardé avant la fenêtre
#   fichesvues   fiche montrée effacée après 10 min              vuessansfin, vuesplafond  fiches montrées sans fin, sans plafond
#   sanssignal   demande sans signal bloquante sur ce serveur    occupe       offre abandonnée pendant un achat
#   deuxpaiements  fiche retirée au premier de deux paiements    jourdemande  jour de la demande compté, pas celui du don
#   perdu        don perdu avec le serveur : reçu bloqué par sa trace
#   marque       copie pas marquée Paid                          devprod (prodseul), devabsent (devseul)  RevengeDev mal lu
#   sansdepot (vrai)  PvPService n'appelle plus RevengeService    fenetres  pas de plafond de fenêtres par vol
#   bash mutants.sh [racine du dépôt] ; MUTANTS="limite jour" pour choisir
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
OUTS="$(mktemp -d)"; trap 'rm -rf "$OUTS"' EXIT
MUTANTS="${MUTANTS:-prix poids mutation dernier fichegardee sanssauve plein deuxfenetres limite sens parti jour exclusif autrui tard borne vieux oubli tropvite index rangement id0 coupe recucoupe bot volcasse limiterecu arretbrutal fichesvues vuessansfin vuesplafond sanssignal occupe deuxpaiements jourdemande perdu marque devprod devabsent sansdepot fenetres}"
one() { # one <mutant> : sortie et code dans $OUTS
	local mutant="$1" pass=on part=achat
	case "$mutant" in id0) pass=id0 ;; coupe | recucoupe) pass=off ;; bot | volcasse) part=vol ;; sansdepot) part=vrai ;; devprod) pass=prodseul ;; devabsent) pass=devseul ;; esac
	REVENGE_MUTANT="$mutant" PARTS="$part" PASSES="$pass" bash "$ME/run.sh" "$ROOT" > "$OUTS/$mutant.out" 2>&1
	echo $? > "$OUTS/$mutant.code"
}
running=0
for mutant in $MUTANTS; do
	one "$mutant" &
	running=$((running + 1))
	if [ "$running" -ge 4 ]; then wait; running=0; fi
done
wait
# « (lu nil) » au premier contrôle : le mutant ne compile pas, il ne prouve rien.
total=0
failed=0
for mutant in $MUTANTS; do
	out=$(cat "$OUTS/$mutant.out" 2>/dev/null)
	code=$(cat "$OUTS/$mutant.code" 2>/dev/null || echo "?")
	red=$(printf '%s\n' "$out" | grep -cE "ÉCHEC")
	total=$((total + 1))
	if [ "$code" != "0" ] && [ "$red" -gt 0 ] && ! printf '%s\n' "$out" | grep -qE "mutant ou réglage|mutant inconnu|\(lu nil\)"; then
		echo "  mutant $mutant : rouge ($red), premier : $(printf '%s\n' "$out" | grep -E "ÉCHEC" | head -1 | sed -E 's/^\[[^]]*\] *//; s/^ +//')"
	else
		echo "  mutant $mutant : PAS ROUGE (code $code)"
		printf '%s\n' "$out" | tail -5 | sed 's/^/    /'
		failed=$((failed + 1))
	fi
done
echo "banc revenge2212, mutants : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
