# Révélation VFX-005 : branchement des 9 effets `FX_Unbox_*` (détail de la ligne L-706)

Texte du chef VFX, validé par Clément le 10/12 (essai 4 du LAB). La ligne L-706 de la liaison en donne le résumé ; ce fichier fait foi pour le détail et les valeurs proposées.

**Titre** : Révélation VFX-005 validée par Clément (10/12) : 9 effets `FX_Unbox_*` à brancher sur la révélation et la croissance, par marqueurs et par noms (Clément, 2026-12-10 ; chef VFX, essai 4 du LAB)

**Ce que c'est.** Après l'ouverture du colis (marqueur `Reveal`, puis `Grow` → `Top`), la révélation suit la référence des œufs :
- la rareté monte avec des colonnes de couleur ;
- le poids monte par étapes, et l'objet fait le ressort à chaque étape ;
- le compteur bute sur 99 et 999, puis 100 et 1 000 claquent ;
- un halo or reste derrière l'objet entre les frappes ;
- la classe de taille tombe (COLOSSAL!) et LEGENDARY! se réduit.

Ce n'est pas l'« ouverture v5 » des actions du perso (L-573) : ça vient **après**.

Vidéo de l'essai validé : `StealAShop-Art/References/VFX/Apercus/2026-12-10_ouverture_v5/essai4/v5_essai4.mp4`.
Détails et valeurs : `_Vault/VFX/FX_Unbox_VFX005.md`.

**Dépend de** :
- les 17 textures publiées par Clément ;
- les 9 `FX_Unbox_*` rangés dans `Assets/FX` du DEV par l'exécutant. Leurs noms sont ci-dessous ; tous sont facultatifs (absent = rien).

Interrupteur proposé : `UnboxRevealGrowDev` (DEV allumé, PROD éteint jusqu'au test).

**Où brancher**
1. **`FX_Unbox_Ambient`** :
   - posé quand `BB_UnboxOdds` apparaît, retiré à `Land` ;
   - effet continu : chaque émetteur garde son débit dans l'attribut `RateBase`, et le code règle `Rate = RateBase × rythme` (`Enabled` à true si rythme > 0) ;
   - rythme : 0,5 à l'apparition de la cote, 0,8 à la 1re montée de rareté, 1,4 au marqueur `Reveal`, 2 à la classe de taille, 0 à `Land`.
2. **`FX_Unbox_TierColumn`** :
   - à chaque montée de la rareté montrée, là où `FX_Unbox_Tier` se joue déjà ;
   - comme aujourd'hui, les émetteurs marqués `RarityColor` prennent la couleur de la rareté ;
   - **nouveau** : les **Beams** marqués `RarityColor` aussi. L'enveloppe (`Envelope`) prend la couleur ; le cœur (`Core`) prend la couleur mêlée à 70 % de blanc.
3. **`FX_Unbox_RevealColumn`** : au marqueur `Reveal`, avec `FX_Unbox_Reveal`. Couleur or fixe, comme validé.
4. **Étapes du poids** :
   - entre `Grow` et `Top`, le texte `BB_Reveal.Weight` monte de la valeur de départ jusqu'au poids final, en étapes ;
   - chaque étape est une rafale sur une courbe en S sur le logarithme, comme dans la v4 ;
   - les instants viennent d'un **marqueur `Step`** à proposer à Clément dans `GrowSmall`, `GrowLarge` et `GrowColossal` ; sans marqueur, les étapes sont réparties également entre `Grow` et `Top` ;
   - à chaque étape :
     - l'objet fait le ressort ;
     - la ligne du poids fait le sien ;
     - on joue `FX_Unbox_WeightFlash` (1re, 3e, 5e… étape ; ses éclairs marqués `WeightColor` prennent la couleur de la ligne du poids) ou `FX_Unbox_WeightStep` (les autres) ;
     - le halo or pulse.
   - Couleurs de la ligne du poids (dégradé haut / milieu / bas), à partir de :

     | À partir de | Haut | Milieu | Bas |
     | --- | --- | --- | --- |
     | 0 kg | F6F1FF | E9EAFB | E0E4F8 |
     | 10 kg | CDFFB1 | B8FB9B | 9EF888 |
     | 100 kg | F6F396 | F8EA80 | F3E16C |
     | 250 kg | FFD098 | F4B474 | E99750 |
     | 1 000 kg | F59E86 | F38270 | F2625E |
     | 2 500 kg | F993DF | F874D1 | FB56C3 |

     Au changement de couleur, la ligne pulse de +31 % (100 kg), +27 % (250 kg), +35 % (1 000 kg) et +43 % (2 500 kg).
5. **Paliers 99 → 100 et 999 → 1 000**, seulement si la montée les franchit :
   - la rafale de l'étape finit sur 99 (999) ;
   - le compteur bute 0,25 s (0,375 s) ;
   - pendant ce temps, l'objet vibre de gauche à droite en **sinus piloté par le temps** (pas de tirage au hasard), de 50 à 100 % de l'amplitude ;
   - il s'écrase juste avant le bam, puis sa pose se fige au bam, taille comprise ;
   - au bam, au temps de l'étape : 100 (1 000) s'affiche, avec `FX_Unbox_WeightFlash` **et** `FX_Unbox_WeightMilestone` ;
   - le chiffre rond reste affiché, puis la montée reprend ;
   - **le texte ne vibre pas** (les chiffres restent lisibles).
6. **Halo or** : `FX_Unbox_RadialGlow` derrière l'objet, de la 1re étape à la classe de taille.
   - La face Front est tournée vers la caméra, et la plaque fait 1,9 fois la largeur de l'objet.
   - Couleur FFD25A ; opacité au centre : fond 0,35, +0,30 à chaque étape, qui retombe en 0,5 s ; apparition en 0,3 s.
   - Opacité o → chaque disque `Ring_NN` : BackgroundTransparency = (1 − o)^(1/14), avec o ≤ 0,97.
7. **`FX_Unbox_SideColumns`** : accent des dernières étapes, un peu après le bam de 1 000 kg (ou de la 5e étape sans palier).
8. **Dernier accent** : un peu après la dernière étape, `FX_Unbox_TierColumn` rejoué en violet-rose (enveloppe DF69FF, cœur FFD6F5).
9. **Classe de taille** : au marqueur `Top`.
   - On joue `FX_Unbox_SizeClass`. Sa très large colonne part après l'attribut `Delay` de ses Beams.
   - Le mot de la classe s'affiche dans un **nouvel élément facultatif `BB_Reveal.SizeClass`** (TextLabel, à ajouter à `Contract/UI` ; Clément l'habille).
   - `Rarity` passe à 78 % en 0,15 s (Quad Out) et se rapproche du mot ; `ItemName` suit.
   - Si l'objet a un remplissage clair, il s'efface en 0,55 s.
10. **Colonnes (tous les `FX_`)** :
    - les Beams sont livrés invisibles ;
    - à la pose (après `Delay` s'il existe), la transparence vaut `BaseTransparency`, et le haut est toujours fondu (clés 0 : max(t ; 0,9), 0,55 : t, 1 : t ; `Attachment0` = `BeamTop`) ;
    - on la tient 1/30 s, puis on l'efface en `FadeTime` ;
    - chaque ancre de colonne porte `BehindObject` = 0,75 : on la recule de 0,75 largeur d'objet derrière l'objet, à l'opposé de la caméra.
11. **Échelle** :
    - les modèles sont réglés pour une caméra à `RefCameraDistance` = 6,77 studs ;
    - pose au pied de l'objet (pivot), −Z vers la caméra (en lacet seulement), puis `ScaleTo(distance caméra-objet / 6,77)`, recalculé quand l'objet grandit ;
    - pour un spectateur : la même règle avec la taille montrée de l'objet ;
    - la pièce `Ground` reste au ras du sol ;
    - à vérifier : que `ScaleTo` change bien `Speed` et `Acceleration` des émetteurs et la largeur des Beams. Le prototype les multipliait lui-même.
12. **Rappel** :
    - `BB_UnboxOdds` et `BB_Reveal` restent `AlwaysOnTop`. Sinon, les contours « façon BD » (Highlight de l'OutlineController, en `Occluded`) passent sur le texte : vu dans le LAB.
    - Crédit obligatoire dans les crédits du jeu : « Crisp Juice Free by Anipixels », https://github.com/Anipixels/crisp-juice-free (licence CC BY ; 3 textures).

**Valeurs proposées pour `Config/Unbox`** (à placer où tu veux) :
```lua
RevealVfx = {
	AmbientRhythm = { Odds = 0.5, Tier = 0.8, Reveal = 1.4, SizeClass = 2, Land = 0 },
	StepBurst = 0.45, -- durée d'une rafale du compteur (s)
	Spring = { -- ressort de l'objet : { s depuis l'étape, écart hauteur/largeur } ; hauteur gardée, largeur / (1 + écart)
		{ 0, 0 }, { 0.03, 0.10 }, { 0.07, 0.16 }, { 0.13, 0.19 }, { 0.20, 0.23 }, { 0.27, 0.22 }, { 0.33, 0.16 }, { 0.40, 0.06 },
		{ 0.45, 0 }, { 0.50, -0.09 }, { 0.57, -0.14 }, { 0.60, -0.15 }, { 0.65, -0.11 }, { 0.70, -0.04 }, { 0.77, -0.02 }, { 0.85, 0 },
	},
	WeightSpring = { { 0, 1 }, { 1 / 24, 1.25 }, { 0.23, 1 }, { 0.54, 1.10 }, { 0.83, 1 } }, -- attaque linéaire, puis cosinus
	Milestones = {
		{ At = 100, Hold = 0.25, Hz = 9, Amp = 0.022, Crush = 2 / 24, CrushY = 0.05, CrushX = 0.03, Freeze = 1 / 24, Show = 0.17 },
		{ At = 1000, Hold = 0.375, Hz = 7, Amp = 0.028, Crush = 3 / 24, CrushY = 0.09, CrushX = 0.06, Freeze = 2 / 24, Show = 0.25 },
	}, -- Amp : fraction de la hauteur de l'écran (18 et 23 px sur 816)
	Halo = { Width = 1.9, Color = Color3.fromHex("FFD25A"), Base = 0.35, Pulse = 0.30, PulseTime = 0.5, FadeIn = 0.3 },
	SideColumnsAfter = 0.46, -- s après le bam de 1 000 kg
	LastAccent = { After = 0.24, Color = Color3.fromHex("DF69FF"), Core = Color3.fromHex("FFD6F5"), Bolts = 2 },
	SizeClass = { RarityScale = 0.78, RarityTime = 0.15, FillFade = { { 0, 0.9 }, { 0.1, 0.55 }, { 0.2, 0.3 }, { 0.35, 0.12 }, { 0.55, 0 } } },
	RefCameraDistance = 6.77,
}
```

Gardé de la v4 par Clément, pour mémoire (calque d'écran, côté UI) : les flashs d'écran teintés à chaque coup (`FLASHS`) et les secousses (`SECOUSSES`) sont dans `tools/clement/ouverture_lab_v4.luau`. Ce n'est pas dans cette ligne. À voir avec le domaine UI si tu les veux.
