**Validé par Clément le 22/12.** La nouvelle marche du pirate est publiée (87808746310170). Les autres marches et pauses ne le sont pas encore.

# Passants moins linéaires : démarches et pauses


## Ce qui venait de l'animation (à nous)
- **Le pirate qui ne tangue pas** : tu avais raison, c'est notre fichier. Le bassin penchait de 4° et le buste revenait dans l'autre sens : il ne restait que 1,5° à l'écran. **`Walk` est refaite** (validée par Clément) : le buste penche de 10 à 12° de chaque côté, avec un pas de côté toutes les 4 s. Rien à coder : même nom, même boucle, même priorité, toujours faite pour 5 studs/s. Seul l'`AnimationId` de `NPC_Passerby_Z2_01/Animations/Walk` changera (ancien : 100560622879572). Une chose à vérifier de ton côté : le pas de côté emmène le corps jusqu'à 1 stud à droite du circuit, en plus de ton zigzag de 0,8. Loin de l'eau, donc.
- **Tous les passants d'une zone ont la même démarche**, et une seule pause (`Idle`). Tes allures tirées au sort jouent la même marche plus ou moins vite.

## Ce qui vient du trajet (à toi)
`CrowdVariety` fait déjà l'allure, les demi-tours, les arrêts et un zigzag de 0,8 stud. Restent :
1. **Des virages arrondis.** `MoveTo` va tout droit d'un `WitnessPath` au suivant et tourne sec. L'écart de 0,8 stud se voit peu.
2. **Une vitesse par modèle.** `WalkSpeed` et `WalkAnimSpeed` valent 5 pour tout le monde. Il nous faut deux attributs sur le modèle, lus s'ils existent, noms proposés : `WalkSpeed` et `WalkAnimSpeed`. Sans eux, le flâneur et le pressé glissent.
3. **Un geste pendant l'arrêt** : à chaque pause, tirer une des animations `Pause_*` présentes dans le modèle, sinon `Idle`.
4. **Se tourner** : vers la vitrine la plus proche pour `Pause_Window`, vers un joueur à moins de 15 studs environ (V0 proposé) pour `Pause_Wave`.
5. **Les zones 7 à 12** (et 3 à 6, qui n'ont pas de passants) : une ligne par zone dans `Config/Passerby.Zones`. Côté map, il faut leurs `WitnessPaths`.

## Les animations
R15 standard, aucun marqueur, le pied posé ne glisse pas à la vitesse indiquée. Les trois marches gardent le nom `Walk` : chaque modèle a la sienne dans son dossier `Animations`, donc **rien à changer au contrat pour elles**.

| Fichier | Nom dans le modèle | Boucle | Priorité | Durée | Vitesse au sol |
| --- | --- | --- | --- | --- | --- |
| `Walk_Stroll` | `Walk` | oui | Movement | 3,60 s | 3 studs/s |
| `Walk_Hurry` | `Walk` | oui | Movement | 3,60 s | 8 studs/s |
| `Walk_Skip` | `Walk` | oui | Movement | 1,87 s | 5 studs/s, soit 3,75 pour un enfant à l'échelle 0,75 |
| `Pause_Window` | `Pause_Window` | oui | Action | 5 s | |
| `Pause_Phone` | `Pause_Phone` | oui | Action | 5 s | |
| `Pause_Wave` | `Pause_Wave` | non | Action | 2,20 s | |

`Contract/Animations.Passerby`, trois lignes facultatives :
```lua
	{ Name = "Pause_Window", Loop = true, Priority = "Action" },
	{ Name = "Pause_Phone", Loop = true, Priority = "Action" },
	{ Name = "Pause_Wave", Loop = false, Priority = "Action" },
```
Le téléphone est une petite pièce `Phone` soudée à la main droite, invisible hors de `Pause_Phone` : à toi de basculer sa `Transparency`.
