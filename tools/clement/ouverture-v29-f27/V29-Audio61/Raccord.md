# L-953 · Roulement I26 et révélations R21 à R27

Clément a retenu la Roulette en laiton et les sept révélations. [Audio61.luau](Audio61.luau) lit les références privées du groupe dans la place. Aucun ID sonore à recopier dans le dépôt. Exclusivement dans le DEV 10774974820 avec V29-Selection. Aucun son de pose retenu. Garder les 25 sons de repli, les repères de la partition, la musique et le tirage.

## Raccord demandé à Ironix

Importer le ModuleScript à côté de Sons dans ShelfOpen/V29. Dans CinemaV29Scene, juste après la définition de film, prévoir le raccord ci-dessous. Le dossier privé ReplicatedStorage.SAS61AudioDev porte les attributs I26_1 à I26_9 et les sept noms de rareté. Si la configuration est absente ou incomplète, conserver le kit existant.

```luau
local Audio61: any = nil
if game.GameId == 10774974820 then
    local module = film("Audio61")
    if module and type(module.bind) == "function" then
        Audio61 = module.bind(game.GameId, ReplicatedStorage:FindFirstChild("SAS61AudioDev"))
    end
end
```

Dans warm, ajouter les entrées de Audio61.ids quand Audio61 existe, dès le premier appel avant PreloadAsync. Le garde warmed empêche une deuxième passe. Si le dossier arrive après la réplication initiale, relancer bind à son arrivée et précharger uniquement le complément sans bloquer la scène. Conserver les Sound dans le holder existant. En Edit, hors de la scène, IsLoaded reste faux et TimeLength à zéro malgré 16 statuts Success. Vérifier le chargement via ContentProvider, sans attendre dans onCue.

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

## État de la remise

16 identifiants distincts. En Edit DEV, ContentProvider a renvoyé Success pour les 16 fichiers. Contrôle Luau hors moteur sur 20 parcours. Contrat commun INCOMPLET, fiche L-953 absente lors du dernier relevé. V29-Selection présente en Edit. Vérifier la présence de la configuration en DEV avant activation. Raccord audio et écoute en jeu non confirmés. Réutiliser la prise commune avec son pour le premier cran à froid et Prize. Retour arrière par désactivation du routage et du préchargement supplémentaire.

Source des crans retravaillés [leocb, Spin the wheel clicks](https://freesound.org/people/leocb/sounds/752284/), CC0.
