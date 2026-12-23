# Lot chancenouveau (23/12, L-1021) : chance cachée des nouveaux joueurs

Statut : Codé, Vérifié auto. `NewPlayerLuck = false`, `NewPlayerLuckDev = true` (première minute). Pas joué, rien poussé.

## Ce qui change pour le joueur

Un nouveau joueur a une source de chance ×2 de plus sur les colis des rayons de magasin PNJ pendant ses 5 premières minutes de jeu, une
seule fois. Aucun texte, chrono, icône ni attribut chez le client. Elle s'ajoute aux autres dans la somme de Luck P3 (seule : ×2 ; avec une
dose ×3 : ×5) et n'agit que si `LuckP3` est allumé. Jamais sur la caisse exclusive, la roue, le camion, le fourgon ou la Fortune Tower.

## Chances réelles d'un débutant, caisse par caisse (zone 1, sans crochetage)

| Caisse | Règle d'aujourd'hui | Peu commun | Objet muté | 250 kg et plus |
| --- | --- | --- | --- | --- |
| 1re (tuto) | objet du tuto imposé (Peu commun), 10 kg, sans mutation : aucun tirage | imposé | 0 | 0 |
| 2e | ×10 imposé (`SecondBoxLuck`), une fois par profil | 6,9 % | 14,2 % | 16,3 % |
| 3e et suivantes | aucune chance ajoutée | 2,5 % | 10,8 % | 5,7 % |
| 3e et suivantes, avec la chance cachée | ×2 | 3,6 % | 19,3 % | 8,6 % |

V0 prise : la chance cachée ne s'ajoute pas aux deux caisses du tuto, déjà forcées. Rien à coder pour ça : une chance imposée remplace déjà
toutes les sources. Cas à part : une 2e caisse ouverte avant d'avoir rangé l'objet du tuto n'a pas le ×10 ; elle a donc la chance cachée.

## Est-ce que ça se sent ? Presque pas en 5 minutes

Simulateur sim-v1, 401 parties par ligne, mêmes graines avec et sans ; `etudes/chancenouveau-2312/lance.sh`. L'heure où l'objet du tuto est exposé
(1, 2 ou 3 min) est une hypothèse ; les colis sont comptés à l'ouverture.

| Joueur, objet du tuto exposé à 2 min | Colis à la chance cachée en 5 min | Aucun |
| --- | --- | --- |
| Débutant qui suit la barre d'objectif | 0,7 (1,0 si exposé à 1 min ; 0 à 3 min) | 28 % des parties |
| Débutant qui ne la suit pas | 1,5 (2,2 à 1 min ; 0,7 à 3 min) | 15 % |
| Joueur moyen qui suit la barre | 2,4 (3,8 à 1 min ; 0,8 à 3 min) | 7 % |

Débutant qui suit la barre, objet du tuto exposé à 2 min (médianes, sans -> avec) :

| Durée | Colis concernés | Argent gagné à 5 / 15 / 35 min | Revenu à 15 min | Zone 2 | Zone 3 (moyenne) |
| --- | --- | --- | --- | --- | --- |
| 5 min | 0,7 | 8,4K = / 4,6M -> 4,7M / 74,3M -> 75M | 8,7K -> 9K (+3 %) | 5,6 min, inchangée | 16,5 -> 16,3 min |
| 10 min | 4,2 | = / 5M / 84M | 10,2K (+17 %) | inchangée | 16,2 min |
| 15 min | 7,6 | = / 5,4M / 90,6M | 11,4K (+31 %) | inchangée | 16,2 min |
| 30 min | 17 | = / 5,4M / 137M | 11,4K, puis revenu presque doublé à 35 min | inchangée | 16,2 min |

**Conseil : 10 minutes** (`Config/NewPlayerLuck.Seconds = 600`) si l'on veut un effet, environ 4 colis ; 15 min pour qu'il soit net. À 30 min, on
double le revenu à 35 min : trop pour l'économie. La zone 2 ne bouge pas : elle dépend de la Speed et du cadeau de fin de tuto.

## « 1 IN N » et score (question de Clément)

- **« ×N LUCK »** suit la vraie chance du tirage, cette source comprise : le score fini en zone 1 passe de ×1 à environ ×2,4.
- **« 1 IN N »** ne bouge avec aucune source, dose ou Server Luck comprises : c'est la cote de l'objet au tirage de référence, la même pour
  tout le monde. Elle ne change donc pas non plus ici.
- Le détail des chances (boutique Robux) ne compte pas la source : pendant ces 5 minutes, il annonce un peu moins que la réalité.

## Comment ça marche

- **Nouveau** : à la première arrivée d'un profil vierge (ni temps de jeu, ni braquage, ni vol), `NewPlayerLuck = true` y est écrit, champ
  facultatif, sans changement de version. Un profil qui a déjà joué, même 3 minutes, n'est ni marqué ni modifié. Un compte créé interrupteur
  éteint ne l'aura pas si on l'allume ensuite.
- **Temps** : `Lifetime.PlaySeconds` + la partie en cours. Reconnexion : rien ne repart de zéro, rien ne se consomme hors du jeu.
- **RESET** : la chance ne revient pas. La marque part et le temps de la partie en cours est ajouté au profil neuf, qui n'est donc plus vierge.
- **Fichiers** : `NewPlayerLuckService` et `Config/NewPlayerLuck` (neufs), `OpenLuck.P3Parts`, `Config/LuckP3.CombineBoosts`, le type du profil,
  `Features`. `StoreHeistService` n'est pas touché.

## Essayer au DEV sur un vieux compte

Console du serveur (F9) ou barre de commande : `workspace:SetAttribute("NewPlayerLuckTest", "<joueur>")`. Même chance pendant 5 min, profil pas
touché, sans effet en PROD. Le score de l'ouverture finit à environ ×2,4 au lieu de ×1 en zone 1 (sans autre bonus ni crochetage).

## Preuves

- Banc neuf `chancenouveau` : 102 vérifications, 0 échec (allumé et coupé). Vrai début de `startReveal`, vraies accroches du tuto, vrai départ,
  vrai RESET ; tirages comptés contre des chances calculées à part. 14 mutants sur 14 rouges.
- Voisins verts, commit 2b117358 : luckp3, chancesvraies, oddsconform, l882, luckrecal, rtbf, ancienprofil, publicationpaires.
- Typecheck 28 / 1, aucune différence. Le lanceur a la ligne `chancenouveau` (le script arrive avec la fusion).
- À jouer avant la PROD : un compte neuf, les 5 premières minutes (première minute du joueur).
