# L-953 · Pose P29, roulement I26 et révélations R21 à R27

Clément a retenu la Roulette en laiton et les sept révélations. [Audio61.luau](Audio61.luau) lit les références privées du groupe dans la place. Aucun ID sonore à recopier dans le dépôt. Exclusivement dans le DEV 10774974820 avec V29-Selection. Clément a retenu P29 pour le contact du colis. Cette décision remplace le maintien de la pose sans ajout. Garder les 25 sons de repli, les repères de la partition, la musique et le tirage.

## Raccord des 16 premiers sons, déjà visible en Edit DEV

Conserver le branchement existant dans CinemaV29Scene et ShelfOpen/V29. Le principe de liaison ci-dessous reste indicatif. Le dossier privé ReplicatedStorage.SAS61AudioDev porte les attributs I26_1 à I26_9 et les sept noms de rareté. P29 est un dix-septième attribut séparé. Si la configuration est absente ou incomplète, conserver le kit existant.

```luau
local Audio61: any = nil
if game.GameId == 10774974820 then
    local module = film("Audio61")
    if module and type(module.bind) == "function" then
        Audio61 = module.bind(game.GameId, ReplicatedStorage:FindFirstChild("SAS61AudioDev"))
    end
end
```

Dans warm, ajouter les entrées de Audio61.ids quand Audio61 existe, dès le premier appel avant PreloadAsync. Le garde warmed empêche une deuxième passe. Si le dossier arrive après la réplication initiale, relancer bind à son arrivée et précharger uniquement le complément sans bloquer la scène. Pour les nouveaux sons, créer des Sound clients silencieux et non joués dans un dossier local sous SoundService, puis précharger ces instances. Garder les références vivantes. En Edit, hors de la scène, IsLoaded reste faux et TimeLength à zéro malgré 16 statuts Success. Vérifier le chargement via ContentProvider, sans attendre dans onCue.

```luau
local provider = game:GetService("ContentProvider")
local function ready(id: string): boolean
    return provider:GetAssetFetchStatus(id) == Enum.AssetFetchStatus.Success
end
``` Ne jamais bloquer la première image.

Dans Options, après result et avant onCue, créer une seule fermeture par film. Ici selection désigne le choix effectif de V29-Selection et ready vérifie le Sound préchargé par ID.

```luau
local route = if Audio61 then Audio61.route(game.GameId, selection, result, item.Rarity, ready) else nil
```

Au début de onCue, avant le test de volume, utiliser les valeurs suivantes.

```luau
local id, speed = Sons[name], 1
if route then id, gain, speed = route(name, id, gain) end
local volume = gain * sfxVolume()
```

Dans la création existante, remplacer l'affectation de SoundId par `sound.SoundId = id` et régler `sound.PlaybackSpeed = speed` avant Play. Conserver le nettoyage et une seule voix par repère.

Le cran avance même volume coupé et même si Roll3 se répète. Conserver le nombre de cases de V29-Selection (4 à 5 ou 4 à 9). Les WAV contiennent déjà la progression sur neuf pas. Le module compense la hauteur et le niveau sur les parcours courts pour atteindre +1,8 demi-ton. Prize suit la rareté de l’objet gagnant, de Common à Secret. Une rareté absente ou un son indisponible garde le kit initial. Repli indépendant pour le roulement entier et pour Prize.

## Contact du colis

Lire séparément l’attribut chaîne `P29` sur le même dossier privé en DEV. Le module fourni ne route que Roll et Prize. Inclure P29 dans le préchargement. Sa disponibilité ne doit pas conditionner la roulette ni la révélation. Appliquer le volume SFX du joueur. P29 dure 285 ms et démarre au contact.

- Pendant `PickStart`, déclencher une fois au franchissement de 0,54 s dans le temps de `session.step` (0,22 s de levée puis 0,32 s de chute).
- Pendant la chute directe sans crochetage, déclencher au franchissement de 0,32 s. Si `Grounded` est vrai, la caisse est déjà posée. Ne rien rejouer.
- Remplacer tout ancien bruit de pose à cet instant. Éviter les temporisations qui survivent à une annulation. Si P29 manque au contact, rester silencieux pour ce geste.

## Premier chargement à corriger côté Ironix

Au premier essai client, le parcours à quatre crans utilisait I26, ceux à cinq crans et plus revenaient au kit initial. Après préchargement dans la scène, 48 crans et 7 révélations ont donné un signal sur sept simulations avec Rendu et PartitionArcade. Le test ne permet pas de départager délai de chargement et cycle de vie des Sound.

Lancer le chargement à l’arrivée de la configuration, sans attendre la sélection. Revoir la disponibilité au premier cran avant de figer le choix de roulette, puis à Prize pour la révélation. La fermeture route révisée vérifie ces deux états au moment des repères concernés. Synchroniser cette révision et traiter le préchargement côté hôte. Conserver un timbre cohérent sur toute la série, sans double son ni blocage de l’ouverture. Sur le parcours commun, confirmer la première ouverture à froid avec au moins cinq crans et le contact unique du colis.

## État de la remise

Lot initial de 16 identifiants distincts, complété par P29. En Edit DEV, ContentProvider a renvoyé Success pour les 16 fichiers. Contrôle Luau hors moteur sur 20 parcours. Contrat commun INCOMPLET, fiche L-953 absente lors du dernier relevé. V29-Selection présente en Edit. DEV v2771, 17 attributs contrôlés après sauvegarde. Raccord I26 et révélations vu en Edit avec UnboxAudio61Dev activé. P29 préchargée en Edit, branchement à compléter. Mix final non confirmé. Réutiliser la prise commune avec son pour le premier cran à froid et Prize. Retour arrière par désactivation du routage et du préchargement supplémentaire.

Source des crans retravaillés [leocb, Spin the wheel clicks](https://freesound.org/people/leocb/sounds/752284/), CC0.
