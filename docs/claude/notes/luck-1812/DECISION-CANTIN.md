# Décision de Cantin sur la Luck (18/12, texte intégral collé, après lecture de la synthèse par l'autre IA)

Validé définitivement : P3 (progression du crochetage par caractéristique : coefficients différenciés rareté / poids / mutations) ; suppression du ×N aléatoire ;
sans compétence = 0/4 ; réduction des déclassements (D1) ; ShelfStepUp 0,05 ; distribution K3 des rayons comme base ; écart de 2,5 à 6 % de revenu moyen à 4/4
accepté (pas d'égalité parfaite) ; DA du compteur et de la cinématique v22b conservée, gains des réussites dans l'unité spectaculaire de la zone avec une vraie hausse
des chances derrière.

Restent deux arbitrages :
1. Cumuls en zone 6 (×2 perm + ×3 + Server ×8 : moyen ×164→×422, médian ×84→×428, Secret > 1 t 1/1542→1/318 ; plafond ×50 inopérant à ×48). Simuler une variante à
   rendement décroissant : jusqu'à ×16 multiplication intégrale ; au-dessus ×16 + (théorique − 16) × 0,5 ; plafond ×50 (×24→×20, ×48→×32, ×144→×50). Limitation appliquée
   au cumul des boosts AVANT les coefficients du crochetage (chaque réussite garde son avantage). Zones 1, 3, 6 ; moyen, médian, jackpots ; puissance de chaque achat
   seul et valeur ajoutée de chaque achat cumulé.
2. Mutations sous Server Luck : reprendre la variante de B plafonnée à 50 % de mutés, Rainbow ≈ 0,9 % sous Server ×8 ; comparer à la proposition actuelle (25,1 % à 4/4).
   La Server Luck doit rester un événement communautaire spectaculaire et perceptible pour tous. Résultats à 0/4, 2/4, 4/4 et avec boosts personnels actifs.
3. Comparer uniquement : P3 actuelle ; P3 + rendements décroissants ; P3 + mutations serveur renforcées ; P3 + les deux ; contre le publié, surtout l'économie de fin
   de jeu ; chances d'un Secret, d'un Secret lourd, d'une mutation, d'un Rainbow. Vérifier la représentation des rayons quand la Server Luck est achetée rayons déjà
   remplis (l'étude supposait un renouvellement complet : bénéfice réel sur 30 min peut-être surestimé).
4. Mesures réelles : mesure-t-on déjà les taux de réussite du crochetage par niveau et par appareil ? Sinon proposer une mesure légère par la télémétrie existante.
5. Préparer sur une branche isolée les éléments communs validés de P3, derrière un interrupteur désactivé en PROD. Aucun avantage commercial changé en PROD sans
   son accord ; achats existants préservés ; offres, plafonds et probabilités affichées = réalité.
Synthèse courte pour ces deux arbitrages ; pas de nouvelle étude générale. Intuition de Cantin : P3 + rendements décroissants + mutations serveur renforcées (événements
serveur intéressants pour les 6 joueurs, pas de joueur tout-achat disproportionné, important car les joueurs se volent entre eux).

## Décision DÉFINITIVE de Cantin (18/12, plus tard) — remplace les deux arbitrages ci-dessus
Philosophie : corriger les incohérences (un ×3 acheté qui ne change rien à certains colis est le problème) ; un joueur qui cumule tous les achats peut avoir des objets
extrêmement puissants : choix assumé, les achats doivent être puissants et satisfaisants. « Vous vendez de la chance, il faut que les joueurs puissent constater
qu'ils ont réellement davantage de chance. »
Validé : P3 (coefficients rareté / poids / mutations) ; plus de ×N aléatoire ; sans compétence = 0/4 ; vraie amélioration à chaque réussite ; meilleurs colis améliorés
(réduction des déclassements) ; mutations normales de P3, SANS la variante MS ; rayons K3 ; multiplication intégrale des boosts compatibles ; DA du compteur conservée ;
télémétrie du crochetage.
REFUSÉ : rendements décroissants sur les multiplicateurs achetés, et plafond commercial ×50. ×2 × ×3 × ×8 = ×48 réellement ; avec un événement ×3 = ×144. Les formules de
probabilités peuvent être non linéaires et respecter les limites des distributions.
Vérification automatique (pas de nouvelle étude) : pour chaque zone et chaque rareté de colis accessible, avec les multiplicateurs disponibles et leurs cumuls :
qualité globale améliorée ; P(rareté ≥ r) jamais en baisse quand la Luck monte ; meilleurs colis aussi améliorés ; poids élevés en hausse ; mutations avantageuses en
hausse ; tout achat compatible de plus apporte un vrai bénéfice ; affiché = serveur exactement ; probabilités valides (≥ 0, total 100 %) même aux plus gros cumuls ;
aucun ancien plafond technique qui neutralise un boost (mutations, caisse exclusive si concernée par les offres).
Présentation : sur une zone et un colis, probabilité de chaque objet sans boost, ×2, ×3, ×8, ×48, ×144 ; idem sur le meilleur colis de la zone ; mutations et poids à côté.
Si cohérent : terminer l'implémentation dans le DEV, bancs nécessaires. Signaler seulement les risques concrets qui casseraient durablement le jeu, les sauvegardes ou la
progression. Aucune publication PROD sans son accord final.
