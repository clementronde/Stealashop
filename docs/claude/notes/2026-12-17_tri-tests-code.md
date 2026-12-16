# Tri du 17/12 : tests de pure logique retirés (règle de Cantin)

Cantin (17/12) : « tout ce qui est seulement du code et qui n'a pas de visuel à regarder, tu peux ne pas faire de tests et valider les tests ». Tri des 363 lignes de « Tests à faire » par 3 agents (lecture seule), appliqué par le chef code. Preuve = banc SUCCES dans les reçus de `.lancements-bancs` (15-16/12). Gardés malgré un banc vert : T-786 (cadeaux) et T-476 (inventaire sauvegardé), règle C2. Argent réel, achats Robux, sauvegardes : toujours joués par Cantin.

```
RETIRÉS
T-603 | unevitrine (114, SUCCES 15/12), greedyfix, refusedhit (SUCCES 16/12)
T-691 | chaseexit (SUCCES 16/12), t677 (SUCCES 15/12)
T-696 | safehide (SUCCES 15/12)
T-535 | a526 (contrôle Z19b), a309 (SUCCES 16/12)
T-769 | l796 (SUCCES 16/12) ; reste joué par Claude, étape 8 disparue
T-749 | boostready (SUCCES 15/12), invisible (SUCCES 16/12)
T-538 | a309, a440, a517, a526, a53 (SUCCES 16/12)
T-475 | a516 (script a533-banc, fourgon V2 jamais cassé sans coup, 83/0, reçu 20261215-200354-f447f1f1)
T-573 | hudmaskintent (E1-E14 : bannière pas rendue après un événement fini, chrono à jour sinon ; 122/0, reçu 20261216-224017-2222ddaf)
T-578 | t578 (on et off : développeurs ni écrits, ni lus, ni montrés, statues comprises ; 62/0, reçu 20261216-220213-e0621c21)
T-781 | murnuit (90, SUCCES 16/12, portail chez l'arrivant de nuit), fourgonannonce (SUCCES 16/12) ; fourgon déjà vu par Claude en Play le 14/12
T-814 | veilmask (72, SUCCES 16/12 : voile non rallumé au Pop, rouge sur la base) ; l'ouverture d'un colis des récompenses reste jouée par T-891
T-831 | adminv6 (167, SUCCES 16/12, onglet LOG et filtres L, J, O), adminjournal (31, SUCCES 16/12)
T-851 | clement1412 (260, SUCCES 16/12 : objet au sol sans retour au rayon, exceptions)
T-853 | clement1412 (260, SUCCES 16/12 : ouverture seule à 10 min, une fois, jamais pendant tuto, colis, poursuite)
T-869 | crochetarbre (474), l749 (67), v22fixes (162), cinemav22 (3786), v22partout (604), tous SUCCES 16/12 ; le ressenti de la difficulté est gardé dans T-888 (revu avec Cantin le 17/12)
T-872 | adminf2r (210, SUCCES 16/12, câblage de chaque onglet et commande), admin1612 (145, SUCCES 16/12) ; le rendu du panneau reste dans T-879 et T-881
T-892 | grosobjets (52), grosobjets-coupe, bigprompt, SUCCES 16/12 (prise au pied seulement, pas depuis la zone safe)
T-893 | lotl1612 (366, SUCCES 16/12) ; relevé de la sortie « [Contrat] Replis » faisable par Claude, sans humain
RÉDUITS
T-522 T-582 T-606 T-623 T-697 T-521 T-539 T-599 T-551 T-092 T-728 T-741 T-758 T-772 T-314 T-354 T-375 T-788 T-790 T-797 T-800 T-807 T-816 T-824 T-835 T-837 T-845 T-848 T-850 T-885 T-886 T-888 T-889 T-890 T-891
```

Détail par test (RETIRER / RÉDUIRE / GARDER, raisons) :

```
T-023 | GARDER | sensation de vitesse en portant, question de ressenti
T-051 | GARDER | ressenti de la cadence, animation qui suit
T-060 | GARDER | ressenti des sauts contre les rayons, physique réelle
T-074 | GARDER | clarté à l'écran demandée, jugement humain du rendu
T-078 | GARDER | rendu du chrono, couleurs, fondu et zoom
T-103 | GARDER | mise en scène : tampon, musique, bandes, caméra
T-104 | GARDER | rendu RUN!, bords rouges, vigile rouge, téléphone
T-116 | GARDER | calibrage du ping réel, aucun banc possible
T-272 | GARDER | agrément de la remontée par paliers, ressenti
T-500 | GARDER | ressenti de la capture au contact, allumage PROD
T-522 | RÉDUIRE | logique serveur prouvée, reste geste et effets visibles 
T-550 | GARDER | deux vrais joueurs, traversée du rideau visible
T-552 | GARDER | difficulté de la poursuite, ressenti du rapprochement
T-580 | GARDER | assombrissement, faisceau, deux joueurs : rendu humain
T-582 | RÉDUIRE | logique heistnotimer prouvée, reste ressenti de respiration 
T-583 | GARDER | invite côté client sans banc, murs invisibles
T-584 | GARDER | lampe en main et faisceau : rendu visuel
T-590 | GARDER | cône, couleurs, assombrissement, fluidité sur téléphone
T-593 | GARDER | fluidité de la ronde, rendu de l'animation
T-595 | GARDER | niveau de projection à juger, ressenti du ragdoll
T-597 | GARDER | déplacement réel du vigile dans la Supérette
T-600 | GARDER | fondu de l'image et cône : rendu visuel
T-603 | RETIRER | unevitrine (114, SUCCES 15/12), greedyfix, refusedhit (SUCCES 16/12)
T-608 | GARDER | ressenti de la détection, Cantin joue, logs lus
T-617 | GARDER | chemin réel du vigile dans les réserves
T-630 | GARDER | signes, course et recherche du vigile visibles
T-645 | GARDER | parcours complet des nouvelles zones, map réelle
T-647 | GARDER | ressenti de vitesse et distance du vigile
T-653 | GARDER | rendu du rideau, herse et lattes enneigées
T-655 | GARDER | lisibilité et taille de la barre de PV
T-656 | GARDER | juger si 100 studs reste trop, ressenti
T-674 | GARDER | niveau d'assombrissement de la zone 2, visuel
T-675 | GARDER | comportement réel jusqu'à la ligne, aucun banc
T-677 | GARDER | bond, disparition, sens de projection : visuel
T-679 | GARDER | parcours des zones 4-6 sur la vraie map
T-691 | RETIRER | chaseexit (SUCCES 16/12), t677 (SUCCES 15/12)
T-696 | RETIRER | safehide (SUCCES 15/12)
T-721 | GARDER | douceur du ralentissement, pur ressenti
T-724 | GARDER | aucun saut du vigile à l'écran, visuel
T-725 | GARDER | enchaînement des musiques, son à écouter
T-738 | GARDER | absence d'effets et ressenti des coups valides
T-768 | GARDER | reste le ressenti dehors avec un objet
T-087 | GARDER | rendu du flash, course, foule, PC et téléphone
T-276 | GARDER | foule figée au bord d'écran, visuel
T-534 | GARDER | traversée physique réelle, aucun banc nommé identifiable
T-540 | GARDER | animation des passants et du caddie
T-634 | GARDER | animations des lutins et du pingouin
T-047 | GARDER | rendu du saut Glitch, jugement visuel
T-082 | GARDER | lisibilité et placement du billboard porté
T-384 | GARDER | mutation visible ; cohérence $/s sans banc vert
T-451 | GARDER | style et couleur des paliers à juger
T-535 | RETIRER | a526 (contrôle Z19b), a309 (SUCCES 16/12)
T-542 | GARDER | apparition des lignes, pops, carte : rendu
T-544 | GARDER | compteur et voile de rareté : rendu visuel
T-586 | GARDER | banc luckcamion sans reçu récent, couleur palier
T-606 | RÉDUIRE | poids prouvé par bancs, reste lisibilité et arbitrage 
T-610 | GARDER | C2 : argent et sauvegarde du poids
T-623 | RÉDUIRE | revenus prouvés par bancs, reste tirage et Kraken animé 
T-629 | GARDER | fumée, disparition des vigiles et joueurs : visuel
T-657 | GARDER | durée et lisibilité du défilement, ressenti
T-673 | GARDER | l748 ne vérifie ni tirage ni raretés
T-676 | GARDER | fondu de l'étagère et caméra : visuel
T-697 | RÉDUIRE | tirage prouvé par l736, reste Index et modèles 
T-720 | GARDER | montée et ralenti de la cote : animation
T-754 | GARDER | restes à l'écran, caméra, mouvements réduits : visuel
T-136 | GARDER | ancien compte sauvé, rendu et téléphone
T-270 | GARDER | plaques, flottement, sauts et étiquette : rendu
T-352 | GARDER | argent et inventaire sauvé, aucun banc vert
T-440 | GARDER | collisions réelles de l'étage et de l'extension
T-476 | RETIRER | a534 (SUCCES 15/12)
T-521 | RÉDUIRE | pose et prise prouvées, reste rendu de Clément 
T-636 | GARDER | C2 : argent et sauvegarde à l'arrêt
T-643 | GARDER | C2 : remboursement d'argent et profil sauvé
T-648 | GARDER | lisibilité de l'étiquette, deux joueurs, téléphone
T-658 | GARDER | écrans à l'étage lisibles et atteignables : placement
T-693 | GARDER | C2 : position sauvée au rejoin (etagepose vert)
T-723 | GARDER | pose à la vraie caméra, téléphone : interaction
T-727 | GARDER | argent des plaques, aucun banc de cadence
T-729 | GARDER | taille et place de la barre : visuel
T-740 | GARDER | C2 : inventaire sauvé, risque de perte (displaybestfloor vert)
T-769 | RETIRER | l796 (SUCCES 16/12) ; reste joué par Claude, étape 8 disparue
T-771 | GARDER | montée du son des plaques à écouter
T-498 | GARDER | banc exact non retrouvé (a134 pas preuve)
T-539 | RÉDUIRE | achat et dégâts prouvés, reste icônes et coups 
T-541 | GARDER | animations, sons lourds et arrêt sur image
T-543 | GARDER | aucun banc de la répartition par rareté
T-546 | GARDER | tenue des armes et coups : animation
T-553 | GARDER | stabilité et rendu de la boutique, téléphone
T-557 | GARDER | texte « +X Speed » sans banc trouvé
T-574 | GARDER | gain du panneau sans banc trouvé
T-626 | GARDER | rythme et pops des bulles, téléphone, saccades
T-684 | GARDER | PROD, profil sauvé, textes et ressenti des dégâts
T-726 | GARDER | éparpillement et lisibilité des pops : visuel
T-751 | GARDER | billboard de Clément, chevauchement, PC et téléphone
T-148 | GARDER | image figée ressentie sur vrai appareil, téléphone
T-366 | GARDER | C2 : produit Robux, reçu et sauvegarde
T-599 | RÉDUIRE | clic PC prouvé par onglets, reste téléphone 
T-644 | GARDER | C2 : Server Luck Robux gardée, sauvegarde
T-660 | GARDER | C2 : achat Robux et rejoin
T-743 | GARDER | boutique Robux et animation de la caisse
T-749 | RETIRER | boostready (SUCCES 15/12), invisible (SUCCES 16/12)
T-756 | GARDER | C2 : bulles payantes, achat Robux
T-760 | GARDER | C2 : passes Robux et reçus
T-248 | GARDER | jauge et écran du coffre à voir
T-249 | GARDER | écrans quêtes et roue, aucun banc nommé
T-502 | GARDER | placement du colis hors du cadeau : visuel
T-520 | GARDER | argent versé = affiché sans banc, cases
T-530 | GARDER | aucun banc précis, a171 en ECHEC_JEU
T-538 | RETIRER | a309, a440, a517, a526, a53 (SUCCES 16/12)
T-551 | RÉDUIRE | zone de référence prouvée, reste message et dashboard 
T-688 | GARDER | rotation des textes et lisibilité de la roue
T-744 | GARDER | vrai groupe Roblox et compte neuf réel
T-750 | GARDER | argent, objets, sauvegarde ; icônes de Clément
T-755 | GARDER | vrai compte, JOIN réel, temps gardé au rejoin
T-195 | GARDER | vrai téléphone, compte neuf, chrono humain
T-419 | GARDER | compréhension du tuto sans son, téléphone
T-501 | GARDER | cas L-453 absent du banc a169
T-569 | GARDER | compréhension et rendu du tuto, compte neuf
T-589 | GARDER | C2 : première minute, compte neuf, tuto
T-776 | GARDER | C2 : première minute et offres payantes, PROD éteint
T-777 | GARDER | deux joueurs, compte neuf, première minute
T-778 | GARDER | rendu de l'anneau et de l'invite, première minute
T-779 | GARDER | rendu et lisibilité de « SMASH! », première minute
T-092 | RÉDUIRE | rendez-vous prouvé ; reste l'affichage du compte à rebours 
T-475 | RETIRER | a516 (script a533-banc, fourgon V2 jamais cassé sans coup, 83/0, reçu 20261215-200354-f447f1f1)
T-494 | GARDER | aucun banc vert identifié ; pastille bleue à voir
T-565 | GARDER | difficulté et rythme de la jauge à juger
T-573 | RETIRER | hudmaskintent (E1-E14 : bannière pas rendue après un événement fini, chrono à jour sinon ; 122/0, reçu 20261216-224017-2222ddaf)
T-601 | GARDER | taille et lisibilité de la jauge, téléphone
T-628 | GARDER | son des coups à écouter, deux joueurs
T-708 | GARDER | rendu du compte à rebours sur le mur
T-728 | RÉDUIRE | nuit prouvée ; restent la boutique Robux et le message 
T-741 | RÉDUIRE | règles prouvées ; restent l'affichage et deux vrais serveurs 
T-745 | GARDER | placement des colis dans la vraie carte
T-015 | GARDER | enchaînement des deux sons à écouter
T-065 | GARDER | vraies invites à portée ; touche la sauvegarde (C2)
T-322 | GARDER | rendu de la statue jugé par Clément
T-474 | GARDER | rendu et rythme de l'écran de chargement
T-602 | GARDER | effets visuels et réglages gardés au rejoin (C2)
T-627 | GARDER | sons à écouter (achat, pose, tuto)
T-739 | GARDER | placement et animation des boutons à voir
T-030 | GARDER | deux vrais joueurs, barre de PV partagée
T-071 | GARDER | deux vrais comptes amis Roblox nécessaires
T-191 | GARDER | six vrais joueurs sur un serveur
T-214 | GARDER | vrai achat Robux, deux joueurs (C2)
T-245 | GARDER | deux vrais joueurs, maintien de vol réel
T-259 | GARDER | rendu des billboards, deux vrais joueurs
T-273 | GARDER | sensation de traversée, deux vrais joueurs
T-288 | GARDER | ragdoll, vitre et secousse à juger
T-351 | GARDER | contour rouge visible, deux vrais joueurs
T-355 | GARDER | rendu des feux et bannières, deux joueurs
T-435 | GARDER | sensation du coup de batte, deux joueurs
T-445 | GARDER | casse à plusieurs, annonce et colis visibles
T-513 | GARDER | rendu chez le spectateur, capture pour Clément
T-518 | GARDER | visibilité des panneaux, deux vrais joueurs
T-547 | GARDER | fluidité des mouvements et réseau réels, deux joueurs
T-548 | GARDER | fluidité et trafic réseau réels, deux joueurs
T-567 | GARDER | ressenti de la batte sur cible réelle
T-591 | GARDER | sons à écouter, deux vrais joueurs
T-607 | GARDER | deux vrais joueurs ; rideau local à voir
T-642 | GARDER | rendu des trails, vrai téléphone, six joueurs
T-649 | GARDER | sauvegardes après un vol, rejoin (C2)
T-651 | GARDER | deux comptes, délai de réaction à juger
T-706 | GARDER | rendu des titres, choix gardé au rejoin (C2)
T-722 | GARDER | rendu du poids porté, vu par l'autre
T-735 | GARDER | trois vrais joueurs, objet au sol visible
T-736 | GARDER | deux vrais joueurs, dépôt réel à la porte
T-748 | GARDER | deux vrais joueurs, vitre reconstruite à voir
T-761 | GARDER | achat VIP Robux et rendu du titre (C2)
T-763 | GARDER | projection et marquage rouge, deux joueurs
T-765 | GARDER | deux vrais joueurs, effets admin à voir
T-048 | GARDER | perf et rendu sur vrai téléphone
T-049 | GARDER | fluidité sur vrai téléphone
T-193 | GARDER | à-coup de la foule sur vrai téléphone
T-244 | GARDER | ressenti du relâché au doigt, téléphone
T-253 | GARDER | sensation du clic au doigt, téléphone
T-275 | GARDER | vrai téléphone, changement d'objet au doigt
T-292 | GARDER | vraie manette, confort des menus
T-392 | GARDER | fps et mémoire sur vrai téléphone
T-572 | GARDER | boutons tactiles sur vrai téléphone
T-579 | GARDER | fluidité et décor lointain sur téléphone
T-631 | GARDER | vrai téléphone et manette, sensibilité du stick
T-733 | GARDER | vraie manette et vrai casque VR
T-072 | GARDER | invitation Roblox sur vrai client publié
T-280 | GARDER | vraie notification Roblox, jeu publié
T-293 | GARDER | données réelles du Creator Hub après publication
T-350 | GARDER | vrai ConfigService du jeu publié, PROD (C2)
T-376 | GARDER | jeu TEST réel, achats et profils (C2)
T-506 | GARDER | gel serveur réel mesuré, MicroProfiler, téléphone
T-578 | RETIRER | t578 (on et off : développeurs ni écrits, ni lus, ni montrés, statues comprises ; 62/0, reçu 20261216-220213-e0621c21)
T-758 | RÉDUIRE | émission prouvée ; reste la réception au Creator Hub 
T-772 | RÉDUIRE | émission prouvée ; reste la réception au Creator Hub 
T-447 | GARDER | coups secs à juger par Clément
T-481 | GARDER | rendu de l'animation Collect et son
T-503 | GARDER | prise de l'objet en main à voir
T-528 | GARDER | animations batte et marteau à juger
T-529 | GARDER | animations masse et hache, traversées à voir
T-536 | GARDER | animations des 4 armes et sensation
T-632 | GARDER | objet tenu redressé, à voir en jeu
T-681 | GARDER | icônes et tenue des nouvelles armes
T-252 | GARDER | allure, rendu et sons de la foule
T-537 | GARDER | animation du passant au caddie à voir
T-667 | GARDER | animations du passant pirate à voir
T-680 | GARDER | costumes et animations des vigiles à voir
T-682 | GARDER | animations du passant et caddie à voir
T-707 | GARDER | réaction du pirate à voir ; passants L-935
T-469 | GARDER | pastille bleue « ZONE N » à voir
T-505 | GARDER | rendu des gros objets à l'ouverture
T-668 | GARDER | rendu et sensation de la révélation
T-034 | GARDER | tailles et défilement sur vrai téléphone
T-261 | GARDER | survol et clic à juger à la souris
T-291 | GARDER | textes affichés sur vrai téléphone
T-299 | GARDER | rendu de l'annonce et des panneaux
T-346 | GARDER | vente contre argent (C2), rendu téléphone
T-372 | GARDER | rendu, sensation et téléphone restent à voir
T-387 | GARDER | animation des billets et son à voir
T-417 | GARDER | raté le 16/12 : gerbes et achats
T-427 | GARDER | images des offres sur jeu publié
T-429 | GARDER | coins et couleurs des boutons à voir
T-430 | GARDER | repasse UI, téléphone et PC à voir
T-489 | GARDER | zoom et lisibilité sur vrai téléphone
T-490 | GARDER | liseré de rareté à voir ; aucun banc
T-491 | GARDER | pilule, bouton « + » au doigt, rendu
T-662 | GARDER | images de zone de l'Index sur téléphone
T-670 | GARDER | encoche, boutons et textes sur téléphone
T-717 | GARDER | icônes des trails à voir
T-775 | GARDER | rendu de l'écran de chargement, téléphone
T-111 | GARDER | raccords du fond de boutique à voir
T-283 | GARDER | rythme et son de la construction Lego
T-314 | RÉDUIRE | tailles prouvées ; reste le rendu en boutique 
T-318 | GARDER | construction Lego et rendu de l'étage
T-331 | GARDER | immédiateté du kaching à juger
T-332 | GARDER | rendu du verre de la porte
T-354 | RÉDUIRE | ordre prouvé ; reste « gauche » vue en entrant 
T-363 | GARDER | taille et flottement du socle à voir
T-375 | RÉDUIRE | tailles prouvées ; reste la gêne visuelle 
T-399 | GARDER | rendu du tapis Gold et panneau
T-418 | GARDER | boucles d'animation des objets à voir
T-456 | GARDER | scintillement à l'écran, de loin
T-462 | GARDER | rendu des mutations Diamond et Gold
T-463 | GARDER | taille de l'éclat de pose à voir
T-496 | GARDER | rendu du tapis Casino, jour et nuit
T-515 | GARDER | lisibilité du panneau devant les boutiques, rendu
T-561 | GARDER | placement visuel du panneau d'amélioration à juger
T-562 | GARDER | ressenti du tapis tenu, flèches et joystick
T-564 | GARDER | rendu du contour noir de près, loin
T-621 | GARDER | animations et tailles des objets pirates, rendu
T-633 | GARDER | rendu et animation du badge antivol à juger
T-665 | GARDER | ressenti de l'échelle, physique réelle du perso
T-704 | GARDER | rendu des objets exposés et icônes Index
T-718 | GARDER | rendu des objets de l'Espace, boucles, icônes
T-295 | GARDER | rendu du hub, collisions ressenties, fluidité téléphone
T-325 | GARDER | rendu des contours façon BD, distances
T-337 | GARDER | rendu des zones au sol et classements
T-390 | GARDER | ambiance de nuit et barricade à juger
T-391 | GARDER | rendu de la rue et du ciel
T-472 | GARDER | étiquette du stand à revoir à l'œil
T-523 | GARDER | ombres visibles et fluidité ressentie, rendu
T-625 | GARDER | éclairage de jour et de nuit, rendu
T-640 | GARDER | rendu des zones 2 et 3 en course
T-663 | GARDER | murs invisibles ressentis en longeant les bords
T-664 | GARDER | jonction des zones et bannière, rendu
T-669 | GARDER | rendu des navires, herse et enseigne
T-780 | GARDER | rendu des pluies et teintes du ciel
T-781 | RETIRER | murnuit (90, SUCCES 16/12, portail chez l'arrivant de nuit), fourgonannonce (SUCCES 16/12) ; fourgon déjà vu par Claude en Play le 14/12
T-785 | GARDER | deux vrais joueurs, barre de maintien à voir
T-786 | RETIRER | a517/a530 (153, SUCCES 16/12, objet de la zone du colis), giftzone (125, SUCCES 16/12, cadeau de zone 1)
T-787 | GARDER | C2 : sauvegarde de l'objet rangé, DataStore
T-788 | RÉDUIRE | refus, PROD simulée, non-admin et journal prouvés par bancs ; reste l'écran 
T-790 | RÉDUIRE | logique serveur prouvée ; reste le vrai groupe Roblox 
T-792 | GARDER | C2 : achats et effets payés, test humain
T-794 | GARDER | C2 : sauvegarde des objets, relecture profonde avant PROD
T-797 | RÉDUIRE | fermetures prouvées par banc ; reste la marge ressentie 
T-798 | GARDER | C2 : vrai groupe, réclamation gardée au rejoin
T-799 | GARDER | deux vrais joueurs, ressenti de la physique
T-800 | RÉDUIRE | serveur prouvé par bancs ; reste le rendu client 
T-801 | GARDER | rendu des rubans et pastilles, police, couleurs
T-802 | GARDER | C2 : vrai achat Robux, plus rendu
T-803 | GARDER | C2 : première minute, ressenti du tapis
T-805 | GARDER | classement de la semaine sans banc propre
T-806 | GARDER | deux serveurs réels, rendu et ressenti admin
T-807 | RÉDUIRE | plaque absente prouvée par banc ; reste la lecture 
T-811 | GARDER | ressenti de la traversée du décor en poursuite
T-812 | GARDER | C2 : tuto et première minute, ressenti
T-813 | GARDER | C2 : tuto tactile compte neuf, rendu
T-814 | RETIRER | veilmask (72, SUCCES 16/12 : voile non rallumé au Pop, rouge sur la base) ; l'ouverture d'un colis des récompenses reste jouée par T-891
T-815 | GARDER | ressenti de la distance du vigile
T-816 | RÉDUIRE | valeurs et poursuite prouvées ; reste le ressenti 
T-818 | GARDER | rendu des pluies, annonces et effacements
T-820 | GARDER | vraie fenêtre de favori Roblox, rendu
T-821 | GARDER | rendu des icônes et objets 3D
T-824 | RÉDUIRE | décompte prouvé par banc ; reste la lisibilité 
T-825 | GARDER | panneaux au sol à voir
T-826 | GARDER | C2 : achats rejoués, argent
T-827 | GARDER | ressenti de la ruée du vigile, PROD
T-828 | GARDER | tension de la poursuite et rendu du couloir
T-829 | GARDER | survol visuel, aucun banc du correctif
T-831 | RETIRER | adminv6 (167, SUCCES 16/12, onglet LOG et filtres L, J, O), adminjournal (31, SUCCES 16/12)
T-833 | GARDER | deux serveurs réels, interrupteurs entre serveurs
T-834 | GARDER | ressenti de la vitesse et trajet visible
T-835 | RÉDUIRE | message et jauge prouvés ; reste le rendu 
T-836 | GARDER | streaming réel du moteur, non simulé
T-837 | RÉDUIRE | règle BEST prouvée par banc ; reste le rendu 
T-841 | GARDER | ressenti de l'ouverture, durées, téléphone
T-842 | GARDER | C2 : achat Robux de la caisse
T-843 | GARDER | deux vrais joueurs, rendu des bandeaux
T-844 | GARDER | rendu de l'annonce, taille et voile
T-845 | RÉDUIRE | clics et textes prouvés ; reste le placement 
T-848 | RÉDUIRE | durée, recharge et propriétaire prouvés ; reste le contact 
T-850 | RÉDUIRE | vol en 2 s prouvé ; reste l'achat Robux (C2) 
T-851 | RETIRER | clement1412 (260, SUCCES 16/12 : objet au sol sans retour au rayon, exceptions)
T-853 | RETIRER | clement1412 (260, SUCCES 16/12 : ouverture seule à 10 min, une fois, jamais pendant tuto, colis, poursuite)
T-854 | GARDER | C2 : likes sauvegardés au rejoin, deux joueurs
T-855 | GARDER | toucher sur téléphone, compréhension du geste
T-856 | GARDER | deux joueurs, physique réelle de la vitre
T-857 | GARDER | C2 : tuto compte neuf, sauvegarde, rendu
T-858 | GARDER | C2 : vrais achats Robux, en-têtes ratés
T-859 | GARDER | C2 : effet de gamepass, deux joueurs
T-860 | GARDER | deux serveurs réels, écran à poser
T-861 | GARDER | icônes des pastilles à juger à l'œil
T-862 | GARDER | rendu du bandeau, achats en argent du jeu
T-863 | GARDER | C2 : argent des récompenses, rendu
T-865 | GARDER | positions du tuto à voir en jeu
T-866 | GARDER | rendu des barres et écrans de Clément
T-867 | GARDER | C2 : titres sauvegardés, deux serveurs réels
T-868 | GARDER | vraie pub et vrai téléphone
T-869 | RETIRER | crochetarbre (474), l749 (67), v22fixes (162), cinemav22 (3786), v22partout (604), tous SUCCES 16/12 ; le ressenti de la difficulté est gardé dans T-888 (revu avec Cantin le 17/12)
T-870 | GARDER | retouche du liseré demandée par Clément, rendu
T-872 | RETIRER | adminf2r (210, SUCCES 16/12, câblage de chaque onglet et commande), admin1612 (145, SUCCES 16/12) ; le rendu du panneau reste dans T-879 et T-881
T-873 | GARDER | son de tension et bulles à l'oreille
T-875 | GARDER | rendu du film comparé aux films de Clément
T-877 | GARDER | vrai téléphone avec latence, achat Lock Robux
T-878 | GARDER | C2 : clés DataStore, partie PROD
T-879 | GARDER | deux comptes, rendu du panneau v10
T-880 | GARDER | rendu de l'Index v18c, couleurs
T-881 | GARDER | retours de Clément ouverts, rendu à corriger
T-882 | GARDER | C2 : offres Robux, éléments à poser
T-883 | GARDER | C2 : offre d'achat, compte neuf réel
T-884 | GARDER | C2 : achat Robux du niveau de tapis
T-885 | RÉDUIRE | achat et point 3 prouvés ; reste le visible 
T-886 | RÉDUIRE | choix d'ouverture prouvé, cadeau validé ; reste le rendu 
T-888 | RÉDUIRE | revu avec Cantin le 17/12 : seule la difficulté 
T-889 | RÉDUIRE | étiquette prouvée par banc ; reste l'alerte visible 
T-890 | RÉDUIRE | textes et clics prouvés ; reste ombres et placement 
T-891 | RÉDUIRE | revu avec Cantin le 17/12 : seul le placement 
T-892 | RETIRER | grosobjets (52), grosobjets-coupe, bigprompt, SUCCES 16/12 (prise au pied seulement, pas depuis la zone safe)
T-893 | RETIRER | lotl1612 (366, SUCCES 16/12) ; relevé de la sortie « [Contrat] Replis » faisable par Claude, sans humain
T-333 | GARDER | son de l'amélioration Lego à l'oreille
T-404 | GARDER | sons à écouter, casque et téléphone
T-426 | GARDER | test raté, tics sonores manquants à réentendre
T-666 | GARDER | sons des bulles et chute à l'oreille
T-303 | GARDER | rendu des chevrons, flash, HUD vidé
T-405 | GARDER | rendu du flash de la ligne safe
T-431 | GARDER | rendu des feux d'artifice, hauteur
T-438 | GARDER | rendu de la carte, label Weight à corriger
T-449 | GARDER | rendu ITEM SECURED, deux serveurs réels
T-176 | GARDER | deux vrais joueurs, rendu de l'objet énorme
T-334 | GARDER | musique à l'oreille, deux vrais joueurs
T-385 | GARDER | deux joueurs, rendu des titres et Diamond
T-395 | GARDER | son de victoire entendu par l'autre joueur
T-450 | GARDER | rendu des gains, deuxième joueur réel
T-710 | GARDER | ressenti visuel du « 1 IN N », vigile
T-747 | GARDER | C2 : inventaire gardé au rejoin, sauvegarde
```
