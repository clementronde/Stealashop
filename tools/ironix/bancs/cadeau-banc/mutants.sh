#!/usr/bin/env bash
# Mutants du banc cadeau (règle « Tests et sortie » : règle importante = un mutant dans une copie temporaire doit rougir).
# Chaque défaut est posé par run.sh dans SA copie de src (CADEAU_MUTANT), jamais dans le dépôt ; partie serveur, passe « on »
# sauf indication. Vert ici = chaque mutant a fait échouer une vérification. Lancés 6 à la fois.
#   acheteur   le cadeau va à l'acheteur            deuxfois   un PurchaseId déjà donné est redonné
#   sansgarde  Robux acceptés sans cadeau gardé     roblox     « pas possédé » de Roblox retire le gamepass offert (paliers)
#   soimeme    cadeau à soi-même permis             possede    cadeau d'un gamepass déjà possédé permis (paliers)
#   interdit   Server Cash devient offrable         coupe      fenêtre d'achat ouverte interrupteur coupé (off)
#   intention  intention gardée après le reçu (le reçu suivant sans demande part au même joueur)
#   envol      2e acheteur accepté pendant que le même gamepass est en route pour le même joueur
#   autocollect  un lecteur (Auto Collect) ne voit plus le gamepass offert
#   relecture  (m1 du relecteur) demande pas revérifiée après la lecture de la DataStore : deux fenêtres au même instant
#   lecturepanne  (m2) fenêtre de gamepass ouverte alors que la DataStore est illisible
#   envolgarde  (m3) gamepass resté « en route » après une écriture ratée : nouvelle demande refusée à tort
#   echelle    carte d'une échelle offrable alors que RobuxGiftTiers est coupé
#   recoupe    RobuxGiftPasses recoupé : les offres de gamepass disparaissent (cadeau déjà payé plus livré) ; passe sanspass
#   memoirepartout  cadeaux gardés en mémoire sur un vrai serveur (perdus à son arrêt) ; passe sansacces
#   doublecompte  même reçu appelé deux fois pendant l'écriture : compté deux fois au classement
#   hebdo      cadeau oublié de TOP ROBUX WEEK      sansecran  bouton cadeau montré sans l'écran de Clément (boutique)
#   ecrancache  choix du joueur caché par la boutique ouverte    milieu  bouton cadeau laissé au milieu de la carte (boutique)
#   bash mutants.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
OUTS="$(mktemp -d)"; trap 'rm -rf "$OUTS"' EXIT
MUTANTS="acheteur deuxfois sansgarde roblox soimeme possede interdit coupe intention envol autocollect relecture lecturepanne envolgarde echelle recoupe hebdo doublecompte memoirepartout sansecran ecrancache milieu"
one() { # one <mutant> : sortie et code dans $OUTS
	local mutant="$1" pass=on part=serveur
	case "$mutant" in coupe) pass=off ;; recoupe) pass=sanspass ;; roblox | possede) pass=paliers ;; sansecran) pass=sansecran part=boutique ;; ecrancache | milieu) part=boutique ;; memoirepartout) pass=sansacces ;; esac
	CADEAU_MUTANT="$mutant" PARTS="$part" PASSES="$pass" bash "$ME/run.sh" "$ROOT" > "$OUTS/$mutant.out" 2>&1
	echo $? > "$OUTS/$mutant.code"
}
running=0
for mutant in $MUTANTS; do
	one "$mutant" &
	running=$((running + 1))
	if [ "$running" -ge 6 ]; then wait; running=0; fi
done
wait
total=0
failed=0
for mutant in $MUTANTS; do
	out=$(cat "$OUTS/$mutant.out" 2>/dev/null)
	code=$(cat "$OUTS/$mutant.code" 2>/dev/null || echo "?")
	red=$(printf '%s\n' "$out" | grep -cE "ÉCHEC")
	total=$((total + 1))
	# Rouge = au moins une vérification en échec (le banc peut ensuite s'arrêter : la suite dépend de ce qui a cassé).
	if [ "$code" != "0" ] && [ "$red" -gt 0 ] && ! printf '%s\n' "$out" | grep -qE "mutant ou réglage|mutant inconnu"; then
		echo "  mutant $mutant : rouge ($red vérification(s) en échec), premier : $(printf '%s\n' "$out" | grep -E "ÉCHEC" | head -1 | sed -E 's/^\[[^]]*\] *//; s/^ +//')"
	else
		echo "  mutant $mutant : PAS ROUGE (code $code)"
		printf '%s\n' "$out" | tail -5 | sed 's/^/    /'
		failed=$((failed + 1))
	fi
done
echo "banc cadeau, mutants : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
