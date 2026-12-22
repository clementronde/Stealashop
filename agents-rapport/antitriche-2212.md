# Lot antitriche (22/12) : points S1, S2 et S5 de l'audit de sécurité

Base d46fdecb, code dans 39015587, cfa5e6af puis f803843d. Interrupteur `AntiCheat2212` : **false en PROD, true dans le DEV** (`Config/Features`, dernier bloc).
Statut : Codé, Vérifié auto. Pas encore joué. Ce rapport ne décrit pas comment tricher.

## Ce que le joueur verra
- Joueur honnête : rien de nouveau, et moins d'erreurs. Le banc a trouvé des sanctions **injustes qui existent aujourd'hui** (voir plus bas) ; elles disparaissent interrupteur allumé.
- Joueur qui n'a pas fait le trajet : son objet n'est pas rangé.

## À poser par le chef
- **`UnboxService` : aucune ligne.** `verifyCarry` (l.1279) passe déjà le départ et l'heure de la prise à `Verify` ; c'est `Verify` qui contrôle maintenant le trajet même après un déplacement du serveur. Le banc exécute la vraie fonction `verifyCarry`.
- **`WindowService`, conseillé** : seule remote de l'audit qui agit à distance sans passer par `Verify`. Dans `onHitWindow`, remplacer `if distance > Balance.Hit.ServerMaxDistance then` par `if not (distance <= Balance.Hit.ServerMaxDistance) then`. Pas fait ici (fichier hors lot).
- **Lanceur des bancs** : `"antitriche2212:$REPO/tools/ironix/bancs/antitriche2212-banc/run.sh:$REPO"`. Pas inscrit : le lanceur est partagé. Le banc a été lancé directement (il est autonome).

## Vérifié dans le code avant de corriger
| Point | Constat | Correction |
| --- | --- | --- |
| S1 | Confirmé. `Verify` renvoyait `true` dès qu'un `Allow` suivait la prise | Seule la distance faite par le serveur est ajoutée au permis ; le reste du trajet reste contrôlé |
| S1, contrôle « comme PvPService » | Fait dans `Verify`, donc pour l'objet PNJ et l'objet volé. Pas le plafond fixe de `PvPService` : il vaut pour un voleur en zone safe et punirait un porteur rapide du couloir | Somme des vitesses réellement autorisées pendant le trajet |
| S2 | Confirmé dans le calcul. **Non vérifié** : que Roblox transmette une telle position au serveur | Position ignorée, action refusée sans rien retirer ; au bout de 1 s, personnage remis à sa dernière place valide avec son objet, sans détection |
| S5 | Confirmé | Pendant la fenêtre, seules comptent les positions atteignables depuis le départ ou l'arrivée ; sinon l'action est refusée, sans sanction, et le contrôle normal reprend à la fin |

## Sanctions injustes trouvées dans le code actuel
Banc coupé (identique, ligne à ligne, au code d'avant) : 54 trajets honnêtes sur 320 refusés. Le banc choisit exprès des cas durs : ce n'est **pas** la proportion en jeu.
- Arriver du couloir (196) dans une zone à 40 et n'être rangé que 3 s plus tard : 16, même avec un bon réseau. En jeu, il faut un rangement retardé.
- Deux téléportations de suite, reçues en retard : 16.
- Hors de ces 320 : un paquet de positions toutes les 1,7 s pendant toute la course, 9 courses sur 9 punies.
- Trou de réseau de 2 s, surtout au départ d'une course ou à la fin d'un `Allow` : 14 environ, sur plusieurs parcours.
- Téléportation dont le client n'a rien reçu pendant toute la fenêtre : 4. Une image à position invalide : 4.

## Un défaut de ma première version, corrigé
Interrupteur allumé, le banc historique a36 donnait 33 échecs : ma tolérance aux trous de réseau laissait passer un saut après un arrêt, et un retour au départ dans les 10 s d'un déplacement du serveur. Mon propre banc ne le voyait pas. Corrigé, avec les contrôles T3 à T6 et trois mutants. Une retouche intermédiaire punissait des réseaux en rafales (a36, L3b) : retirée ; le banc joue maintenant 102 courses avec des positions livrées par paquets, mais il n'aurait pas vu cette retouche-là, seul a36 la voit.
Tolérances qui restent :
- joueur à l'arrêt : 0,75 s de marche de plus au seuil du saut (`IdleStaleMax`), pour un réseau coupé juste au départ d'une course ;
- joueur qui réapparaît à son point de départ moins de 3 s après un déplacement du serveur, sans avoir bougé entre-temps : pas de sanction tout de suite, mais aucune action acceptée ; détecté s'il y reste.

**a36 interrupteur allumé : 190 sur 192.** Restent M4b et M4c, qui jouent exactement ce second cas (retour au départ 1,8 s après un déplacement). a36 lit la valeur PROD : il est vert aujourd'hui et aura ces 2 rouges le jour où `AntiCheat2212` passe à true. Attente à revoir ce jour-là (attendre 3 s de plus avant le saut) ; je n'ai pas touché au banc a36.

## V0 (`Config/AntiCheat`)
`PushSpeedMax` 230 · `PushSlack` 10 · `PushReachMax` 350 (projection la plus longue relevée : 336,8) · `InvalidSeconds` 1 · `InvalidChecks` 4 · `HistorySeconds` 180 · `IdleStaleMax` 0,75. Aucune valeur existante changée.

## Preuves
- `antitriche2212` allumé : 700 vérifications, 0 échec : 320 trajets honnêtes, 102 courses en réseau par paquets, 250 parties au hasard, puis les cas impossibles. Même code, 2 500 parties au hasard : 2 950 vérifications, 0 échec.
- Rouge avant : le même banc sur le service de d46fdecb échoue sur S1 (5 cas), S2 (7) et S5 (2).
- Coupé : sortie détaillée identique à celle de l'ancien service.
- 13 mutants, 13 attrapés (au moins un par règle).
- Typecheck A/B : 28 / 1, aucune différence.
- Bancs voisins : sur f803843d, a36, a146, l828, couloir, storespeed, ragdollcap, a503, likes, batrewind, a442 et publicationpaires : 11 sur 11 verts. Copie avec l'interrupteur allumé : l828, storespeed, a146, batrewind et couloir verts, a36 à 190 sur 192 (voir plus haut).

## Limites
- Faux Roblox : retard, trous et images du serveur sont simulés ; la vraie physique et le vrai réseau ne le sont pas.
- « Ressorts » : aucun ressort trouvé dans le code ; joué comme des sauts de 10,8 studs (hauteur prévue dans `Config/Gear`).
- Ce que seul un humain peut juger : une partie normale dans le DEV (tapis, vol, coup de batte, retour à la base, si possible en 4G). Problème si un objet est rendu ou si le perso est ramené en arrière sans raison ; chercher alors `[AntiCheatService]` dans les logs, « aucune sanction » signale un simple doute.
- Risque : un objet porté rendu à tort. Jamais d'argent ni d'objet déjà rangé.
