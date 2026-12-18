#!/usr/bin/env bash
# Mutants du banc cadeau (règle « Tests et sortie » : règle importante = un mutant dans une copie temporaire doit rougir).
# Chaque défaut est posé par run.sh dans SA copie de src (CADEAU_MUTANT), jamais dans le dépôt ; passe « on » (« off » pour le
# mutant de l'interrupteur, « sanspass » pour celui du retour arrière). Vert ici = chaque mutant a fait échouer une vérification.
#   acheteur   le cadeau va à l'acheteur            deuxfois   un PurchaseId déjà donné est redonné
#   sansgarde  Robux acceptés sans cadeau gardé     roblox     « pas possédé » de Roblox retire le gamepass offert
#   soimeme    cadeau à soi-même permis             possede    cadeau d'un gamepass déjà possédé permis
#   interdit   Server Cash devient offrable         coupe      fenêtre d'achat ouverte interrupteur coupé
#   intention  intention gardée après le reçu (le reçu suivant sans demande part au même joueur)
#   envol      2e acheteur accepté pendant que le même gamepass est en route pour le même joueur
#   autocollect  un lecteur (Auto Collect) ne voit plus le gamepass offert
#   relecture  (m1 du relecteur) demande pas revérifiée après la lecture de la DataStore : deux fenêtres au même instant
#   lecturepanne  (m2) fenêtre de gamepass ouverte alors que la DataStore est illisible
#   envolgarde  (m3) gamepass resté « en route » après une écriture ratée : nouvelle demande refusée à tort
#   recoupe    RobuxGiftPasses recoupé : les offres de gamepass disparaissent (cadeau déjà payé plus livré) ; passe sanspass
#   bash mutants.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
total=0
failed=0
for mutant in acheteur deuxfois sansgarde roblox soimeme possede interdit coupe intention envol autocollect recoupe relecture lecturepanne envolgarde; do
	pass=on
	case "$mutant" in coupe) pass=off ;; recoupe) pass=sanspass ;; esac
	out=$(CADEAU_MUTANT="$mutant" PARTS=serveur PASSES="$pass" bash "$ME/run.sh" "$ROOT" 2>&1)
	code=$?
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
