# Prendre et poser un objet : il reste dans les mains (texte pour la liaison, sans numéro)

**Gestes validés par Clément le 22/12** sur le film tourné dans Studio (« pour prendre et poser les objets, c'est vraiment beaucoup mieux »).
`Grab` (0,60 s) et `Place` (0,90 s), sans boucle, priorité `Action`, corps entier. On remplace l'`AnimationId` des deux objets de `ReplicatedStorage/Assets/Animations/Player`. **Ils se posent sans attendre le code** : mêmes noms, mêmes marqueurs.

| Animation | Marqueurs |
| --- | --- |
| `Grab` | **`Lift`** 0,10 s (neuf : les mains touchent l'objet), `Grab` 0,233 s (il est sur la tête) |
| `Place` | **`Lower`** 0,067 s (neuf : il quitte la tête), `Release` 0,20 s (il est posé) |

Les deux marqueurs neufs sont déjà dans les fichiers ; tant que le code ne les lit pas, ils ne font rien.

**Le défaut d'aujourd'hui** : l'objet disparaît environ 0,1 s, puis apparaît sur la tête. Cause : `CarryController.holdUntilGrab` cache `CarryVisual` jusqu'au marqueur `Grab` (`hideVisual`), alors que l'objet a déjà quitté le présentoir.

**Ce qu'on voudrait**, chez le joueur qui prend seulement (serveur et autres joueurs inchangés) :
1. **Avant `Lift`** : l'objet reste visible à sa place.
2. **À `Lift`** : les mains le touchent. Si le joueur est un peu loin, l'objet glisse vers ses mains dans les 0,05 s d'avant. Jamais de vide entre les deux.
3. **De `Lift` à `Grab`** : il suit le milieu de `LeftHand` et `RightHand`. Il passe **devant** le visage, puis se pose sur la tête. Trajet exact : table `TRAJET` et fonction `objet` de `tools/clement/gestes_scene_lab_2026-12-22.luau`.
4. **Il ne tourne pas sur lui-même.** Il garde sur la tête le sens qu'il a sur le présentoir : sa face vers celui qui le prend, donc vers sa caméra quand il court. C'est un demi-tour fixe dans le `C1` de `weldToHead`.
5. **Poser** : même trajet à l'envers, de `Lower` à `Release`. L'objet du présentoir ne se montre qu'à `Release`.

**Une façon de faire** : au lieu de cacher `CarryVisual`, le client règle le `C0` de sa soudure à chaque image, puis remet la valeur du serveur.

**Cas à prévoir** : `Carrying` arrive après `Lift` (réseau lent) : l'objet part de sa place et rejoint les mains en route. Après `Grab` : un glissé court jusqu'à la tête. Prise refusée : il n'a jamais bougé.

**C'est réussi si** : image par image, l'objet est visible tout le temps, les mains le touchent au départ, il ne tourne pas, ne saute pas et ne traverse pas la tête ; aussi avec 150 ms de réseau.



## ID publiés au nom du groupe (Clément, 22/12)
| Nom | ID |
|---|---|
| `Player_Grab` | 136776053617645 |
| `Player_Place` | 119513490312822 |
