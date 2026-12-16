# Passage d'une production fidèle du DEV à la PROD (Cantin, 16/12/2026)

S'applique à chaque correction du chantier de fidélité (`INVENTAIRE.md`) et à toute production de Clément. Rien ne passe en PROD, aucun réglage PROD ne change et aucun ancien système n'est retiré sans l'accord explicite de Cantin, pour cette étape-là.

| # | Étape | Qui | Preuve exigée |
| --- | --- | --- | --- |
| 1 | **Intégration fidèle en DEV** : la production de Clément utilisée telle quelle (écran de Studio, module `Rendu.luau`, démo copie conforme + ADAPT déclarés), branchée aux vraies données, derrière un interrupteur existant si possible (`X = false`, `XDev = true`) | chef code et agents | commit, interrupteur, empreinte du module ou du constructeur, liste des ADAPT |
| 2 | **Vérifications automatiques** : bancs (allumé, coupé, rouge sur la base), typecheck A/B, contrôle de contrat, contrôle des propriétés artistiques possédées par Clément (registre de fidélité), avant / pendant / après la lecture, chaque zone, PC et téléphone simulés | chef code | reçus de bancs sur l'arbre `src` du commit |
| 3 | **Validation fonctionnelle par Cantin** : parcours de 10 à 20 min (plusieurs vérifications par partie), préparé avec les outils DEV ; Cantin lance le Play | Cantin | retour groupé (exceptions, points non observés) |
| 4 | **Validation artistique par Clément** : comparaison côte à côte démo / jeu (captures ou vidéo), passages précis indiqués | Clément | son « validé » écrit dans la liaison |
| 5 | **Vérification dans TEST avec la configuration exacte de la publication** : même code, même place, mêmes interrupteurs que la PROD prévue (TEST coupe les achats Robux et les badges) | chef code, puis Cantin | version TEST notée, ContractChecker sans rouge, contrôle UI-11 (ci-dessous) |
| 6 | **Proposition de passage en PROD** : liste des interrupteurs à allumer et des écrans de la place, avec leurs preuves 1 à 5 ; rien sur l'argent, les achats, les sauvegardes ou la première minute sans test humain passé (C2) | chef code → oui de Cantin | ligne de `docs/claude/publications.md` préparée |
| 7 | **Vérification après publication** : version publiée confirmée, révision des scripts et clés ConfigService de la PROD notées dans `publications.md`, contrôle rapide en jeu, journaux | chef code, Cantin | ligne de publication complétée |
| 8 | **Proposition de retrait de l'ancien système** après stabilisation (7 jours sans bug signalé) : retirer l'ancien chemin et son interrupteur, en un lot | chef code → oui de Cantin | commit de retrait, bancs |

## Contrôle UI-11 (écrans de la place contre interrupteurs de la publication)
Avant l'étape 5 et l'étape 6 : pour chaque écran `UI_*` et billboard `BB_*` présent dans la place à publier, vérifier que le contrôleur qui le lit est allumé dans la configuration de la publication (X, ou clé ConfigService prévue). Un écran renommé par Clément (ex. boutique v26, Index v19, admin v10) dont l'interrupteur de lecture reste `false` en PROD serait lu par l'ancien code : refus de publier, ou allumage de l'interrupteur dans la même publication. À outiller : un script qui croise la liste des écrans de la place (lecture MCP en Edit) avec `Config/Features` et les clés prévues.

## Registre de fidélité (à tenir, demandé par l'audit, REG-08, REG-10)
Pour chaque production validée : propriétaire artistique (Clément) des propriétés, état DEV / TEST / PROD, interrupteur, date prévue de retrait de l'ancien chemin. Les clés ConfigService posées en PROD et la révision git publiée sont journalisées dans `publications.md`.
