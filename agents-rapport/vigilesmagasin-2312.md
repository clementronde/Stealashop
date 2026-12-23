# Un vigile propre à chaque magasin (L-1017, 23/12)

Base `01b94714`, commit de code `a43be900`, rien poussé, rien écrit dans Studio. Statut : **Codé, Vérifié auto**. Aucun magasin de la place DEV ne porte encore l'attribut : rien ne change en jeu tant que Clément ne le pose pas.

## Ce qui change
- Un magasin PNJ peut porter l'attribut texte **`GuardModel`** = nom d'un modèle de `ReplicatedStorage/Assets/Guards`. Son vigile de jour est alors ce modèle : ronde, vol, objet repris au sol, intrus, remplaçant.
- Absent, inconnu, sans `Humanoid` ou sans `HumanoidRootPart` : `Guard_Z<zone>`, puis `Guard`, puis le rig du code, comme avant.
- Nom faux : **une seule** ligne orange au ContractChecker, qui liste les magasins et les noms posés. Jamais rouge.
- Pas d'interrupteur : l'attribut en tient lieu.
- Ne changent pas : vigiles de nuit (look de la zone), police, conducteurs du camion et du fourgon, gardes de boutique, robot. Le client ne lit nulle part le nom `Guard_Z<n>`.

## Pour Clément
**Où poser l'attribut** : sur le Model du magasin, celui qui a le tag `NPCStore` et l'attribut `Zone` (ex. `Workspace/Map/Zone_6/STORE_Z6_Sparte`), type `string`. Nom conseillé (V0) : `Guard_Z<n>_<Nom>`, ex. `Guard_Z6_Hoplite`. Le mot `Guard` évite que le ContractChecker le prenne pour un vendeur.

**Ce que le modèle doit contenir** (relevé sur `Guard_Z1` à `Guard_Z6` dans la place DEV). Le plus sûr : dupliquer un `Guard_Z<n>` et changer seulement sa tenue.

| Élément | Relevé | Sans lui |
| --- | --- | --- |
| `Humanoid` | R15, avec `Animator` ; `AutomaticScalingEnabled` = false ; nom et vie cachés | vigile de la zone |
| `HumanoidRootPart` | 2 × 2 × 1 à l'échelle 1, `PrimaryPart` du modèle | vigile de la zone |
| 15 pièces R15 | `Head`, `UpperTorso`, `LowerTorso`, bras, mains, jambes, pieds, noms standard ; rien d'ancré | animations cassées |
| Attachments standard du R15 | `RightGripAttachment`, `HatAttachment`, `NeckRigAttachment`… | accessoires mal placés |
| Dossier `Animations` | `Idle`, `Walk`, `Run`, `Sprint`, `Catch` (marqueur `Impact`), `PickUp` (marqueur `Grab`), `Tired`, `Alert` ; mêmes ID dans les modèles relevés | geste absent |
| Tenue | 5 à 9 `Accessory` avec un `Handle` soudé ; aucun script | |
| Lampe, facultative | Model `TOOL_Guard_Flashlight` soudé à `RightHand` : `Handle`, `HitPoint` (Attachment à la lentille), `PointLight` au besoin. Présente sur Z2, Z3, Z4 et Z6 | le code pose la sienne |

- `Alert` est dans les modèles mais pas au contrat (L-931), rien ne la joue. Les animations de L-987 (`GuardStrollIdle`, `GuardHuh`, `GuardHush`, `GuardDoze`, `GuardWake`, `WhistleRun`, `WhistleGiant`) ne sont dans aucun modèle : à ajouter aussi aux nouveaux vigiles le jour venu.
- **Taille** : le jeu met chaque vigile à l'échelle **1,5** (`Config/Guards.Scale`), quelle que soit celle du modèle. Les échelles 1,00 à 1,40 des six modèles ne se voient donc plus en jeu. Construire sur un R15 à l'échelle 1 ; un corps plus grand ou plus large sans passer par `ScaleTo` serait encore multiplié par 1,5.
- **Budget** : 1 000 triangles par accessoire (section 10.2). Aucun budget écrit pour le vigile entier. Repère mesuré : 311 à 378 instances et 45 à 72 pièces par vigile ; rester autour (V0). Triangles des modèles actuels non mesurés.
- **Collisions** : 4 pièces ont `CanCollide` dans les modèles relevés ; le code coupe celles des accessoires.

## Coût
Toujours un vigile de ronde par magasin, aucun calcul par image en plus. Chaque modèle neuf ajoute environ 350 instances rangées dans `Assets`.

## Preuves
| Contrôle | Résultat |
| --- | --- |
| Banc neuf `vigilesmagasin` | 179 vérifications, 0 échec ; 5 mutants sur 5 attrapés |
| Bancs voisins, un à la fois (lanceur, commit `a43be900`, arbre validé) | tous verts : `vigiles2212` 279, `a518` 267, `sleepguards` 151, `zone7` 135, `vigileretour` 116, `l602` 99, `a599` 85, `a436` 30 |
| Typecheck avant / après | 28 / 1 des deux côtés, aucune erreur neuve |

- Deux magasins de la zone 1, deux vigiles : chacun garde le sien en ronde, en poursuite, après la capture, à son remplacement et après une nuit.
- Sans attribut ou avec un nom faux : même déroulé, image par image, que le code d'avant.
- **Pas prouvé** : la tenue, les animations et l'échelle réelles (faux Roblox).

## À regarder en jeu
Quand deux modèles seront posés dans une même zone : les deux vigiles sont différents, et celui qui poursuit est celui du magasin volé. Aucune fiche de test : c'est un changement visuel.
