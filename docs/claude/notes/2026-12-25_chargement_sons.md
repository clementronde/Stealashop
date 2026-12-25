# Écran de chargement : les trois sons de la casse (accepté par Clément le 25/12, publication à venir)

Sons de l'écran de chargement (casse de la vitre) : validés par Clément le 25/12 (« OK pour chargement »).
À brancher quand les trois Sound sont posés dans le DEV (publication au nom du groupe d'abord).

Où ils sont : ReplicatedStorage/Assets/Sounds/UI. Un seul son par moment, PlaybackSpeed 1, volume déjà réglé sur l'objet (celui de l'écoute de Clément).
Accroche : LoadingBreak.Moment(nom, rang), déjà appelée aux bons instants, jamais un temps en secondes.
- Impact 1 : Loading_GlassHit1
- Impact 2 : Loading_GlassHit2
- Drop : Loading_GlassBreak (sa fin couvre le début du demi-tour)
- Grab, Release, Turn, Done : pas de son.

Peut-on jouer un son à ce moment-là ? Oui.
- La casse ne se prépare qu'à l'étape Assets (LoadingBreak, Advance), après game:IsLoaded() : les objets Sound de ReplicatedStorage sont donc déjà arrivés. Pas besoin de les mettre dans ReplicatedFirst.
- Le fichier audio, lui, peut manquer encore. Assets/Sounds/UI est dans RealPreload, mais ce préchargement tourne en même temps et peut ne pas être fini à 90 %.
  À faire : dans prepare(), précharger les trois Sound par un ContentProvider:PreloadAsync À PART, dans son propre task.spawn. Ne pas les ajouter à la liste de la vitre et de l'animation : un échec y met `broken`, et un son raté annulerait la casse.
- La casse n'attend jamais un son. À l'instant du moment, si le Sound est absent ou si IsLoaded est faux : pas de son (sinon il partirait en retard).
- Passer par les objets trouvés dans Assets/Sounds/UI, pas par MarkerSounds : LoadingBreak ne doit pas dépendre du reste du client.

Lecture : une copie du Sound dans SoundService, donc en 2D, pas dans la carte ni dans l'écran (détruit à la fermeture).
SKIP : dans Restore(true), couper le son en cours en 0,1 s. Fin normale : laisser finir le dernier son (il dépasse la fermeture d'environ 0,3 s), puis détruire la copie.
Visites suivantes : pas de casse, donc pas de son.
Vérifié en lisant le code (origin/main du 25/12), pas en Play.
