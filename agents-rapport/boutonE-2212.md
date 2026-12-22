# Lot L : bouton E dynamique (Cantin et Clément, 22/12)

Base : 72f3fab9. Interrupteur : `PromptDynamic = false`, `PromptDynamicDev = true`, lu au démarrage. Rien n'est poussé.
Statut : Codé · Vérifié auto (hors Studio) · Validé : non, aucun Play fait · En PROD : non.

## Fait

- Toutes les invites E du monde se dessinent chez le joueur par `PromptDynamicController`. Aucun endroit qui crée une invite n'est réécrit ; serveur et portées inchangés.
- **Point** : le point de l'objet le plus proche du joueur (sa boîte), rejoint en 0,12 s. Colis du rayon : la boîte du colis, pas l'emplacement du rayon. Point posé exprès (présentoir, amélioration) ou objet de plus de 24 studs (façades) : l'invite reste à son point d'origine.
- **Taille et opacité** : courbe et durées de `Config/Shatter.OnGlass` (L-889), ramenées à la portée de chaque invite. Entrée 0,10 s, sortie 0,18 s. Jamais moins de 44 px de haut.
- **Écran** : gardée à 12 px des bords. Plusieurs invites d'un même objet : un seul point, une seule taille, `UIOffset` gardés.
- **Gardé** : maintien et anneau, touche, doigt, manette, `ClickablePrompt`, textes, invite détruite pendant le maintien.
- Une seule fonction par image, branchée seulement quand une invite est à l'écran.
- **Aspect** : sans modèle de Clément, une copie de celui de Roblox. `BB_Prompt` est utilisé s'il est posé.

Fichiers : `src/client/Controllers/PromptDynamicController.luau`, `src/client/Controllers/PromptDynamic/Look.luau`, `src/shared/Config/PromptDynamic.luau`, un bloc dans `Config/Features.luau` et un dans `Contract/UI.luau`, `tools/ironix/bancs/boutone2212-banc/`. `HeistController` n'est pas modifié.

## Point 4 : « E Open » invisible sur une caisse (L-979)

Cause possible, établie par calcul et pas vue en jeu : pendant le tuto, l'écran `UI_TutorialGesture` (DisplayOrder 72) passe devant les invites. Sur PC en 1080p, l'anneau fait environ 188 px et la main 244 px, centrés sur la caisse ; l'invite « Open » de Roblox (environ 207 × 72 px) tombe entièrement dessous. Sur téléphone, seul son milieu est couvert.
Ligne de vue et point d'ancrage dans le rayon écartés (`RequiresLineOfSight = false` ; ancrages libres, rapport du lot F).

- Clavier et manette : l'invite passe à 8 px au-dessus de l'anneau (ou dessous s'il n'y a pas la place). Cette cause disparaît.
- Doigt : elle ne bouge pas, car le doigt montré indique où appuyer. Elle reste donc en partie couverte.
- Non établi : que ce soit bien ce que L-979 a vu. Hors tuto, cette cause n'explique rien.

## Preuves

- Banc `boutone2212` : 75 vérifications, 0 échec. Allumé 64, coupé 5 (style jamais touché, aucune connexion), 6 mutants rouges.
- Typecheck : 28 / 1 avant et après, aucune erreur nouvelle.
- Voisins verts : bigprompt, manette1812, wanted2212, feedback.
- Voisins rouges, mêmes lignes d'échec sur la base : prodmode, tutov4, tutov7, vitres889. `vitres889` s'arrête avant son premier contrôle, sur la base aussi : il ne prouve rien pour ce lot. Ces quatre-là ne figurent pas dans la liste des rouges connus.
- Limite : le banc tourne sur un faux Roblox. Il ne prouve ni le rendu, ni que le moteur ne dessine plus sa propre invite, ni le tactile réel.

Ligne à ajouter au lanceur (hors dépôt, pas touché) :
`"boutone2212:$REPO/tools/ironix/bancs/boutone2212-banc/run.sh:$REPO"`

## V0 (valeurs non données)

| Valeur | V0 | Raison |
| --- | --- | --- |
| Distances | courbe L-889 × portée / 20 | même allure pour une invite de 7,5 ou de 20 studs |
| Hauteur minimale | 44 px partout | règle téléphone ; en pratique, l'invite rétrécit de 72 à 44 px, pas jusqu'à 0,45 |
| Opacité au bout de la portée | 0,35 | valeur de L-889 ; à surveiller, l'invite y est déjà utilisable |
| Objet trop grand | 24 studs | les stands font 21 studs |
| Marge d'écran / écart à l'anneau | 12 px / 8 px | lisibilité |
| Texte minimal | 11 px | skill sas-ui |

## Demande à Clément (prête à coller ; à présenter d'abord à Cantin)

> **L-… · Invite E dynamique (BB_Prompt)** · Référence visuelle : ton aperçu L-425 (`uifx_prompt`, `uifx_hold`), à confirmer · Contrat : `Contract/UI.luau`, bloc `BB_Prompt` · Racine : `ReplicatedStorage/Assets/UI/BB_Prompt` (BillboardGui, taille en Offset = taille au contact ; Roblox : 72 px de haut)
> **Enfants** : `Card` (Frame) avec `Action` (TextLabel, obligatoire), `Object` (TextLabel), `Key` (TextLabel, la lettre), `KeyIcon` (ImageLabel : bouton de manette, doigt, touche spéciale), `HoldBar` contenant `HoldFill`. Contenu en Scale. Les noms sont les tiens ; seul `KeyIcon` est nouveau.
> **Le code pilote** : textes, image de `KeyIcon`, largeur de `HoldFill` (0 à 1), `HoldBar` cachée sans maintien, taille et opacité de l'ensemble. État initial : textes d'exemple permis, ils sont remplacés.
> **Remplace** : l'invite de Roblox. Tant que le modèle n'est pas posé, le jeu en garde l'aspect.
> **Décision ouverte** : ton aperçu L-425 fait entrer la carte en grossissant (0,6 → 1 en 0,15 s), l'écrase à l'appui (× 0,92) et la fait sursauter à la fin (× 1,15). Le code suit aujourd'hui la barre de PV (fondu 0,10 / 0,18 s) et ne joue pas ces trois gestes. Tu les veux en plus ?

## Reste et réserves

- Les trois gestes de L-425 ne sont pas joués : la demande du 22/12 dit « comme les PV des magasins ». À trancher par Clément.
- Au-dessus de l'anneau du tuto, l'invite peut toucher l'étiquette de la caisse : à regarder.
- Pas de fiche T- : changement visuel. À observer en jouant.

## Ce que Cantin regarde en jeu (DEV)

1. Tourner autour d'une caisse : le E reste de son côté, glisse, grandit en approchant.
2. Tuto au clavier : « Open » se lit au-dessus de l'anneau HOLD.
3. Téléphone : appuyer et maintenir sur l'invite, de près et au bout de la portée.
4. Une seule invite à la fois au même endroit, jamais celle de Roblox en double.
