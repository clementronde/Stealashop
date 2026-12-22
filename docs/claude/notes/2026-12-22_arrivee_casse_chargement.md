# L-1004 : arrivée dans le jeu, l'écran de chargement cassé comme une vitre

**Validé par Clément sur le film final, le 22/12 à 19 h.** Tu peux coder. Les morceaux de vitre (`Root/Shards`) et l'animation `LoadingBreak` arrivent dans un second temps : publication par Clément, puis pose dans le DEV ; je complète la ligne L-1004 à ce moment-là.

Déroulé (première visite, environ 4 s à partir de 90 %)
- Le joueur est déjà à son point d'apparition, face à la caméra, à mi-hauteur de l'image ; derrière lui, le vrai jeu.
- LoadingBreak (agent animation, à publier au nom du groupe), lancée à 0,4 s et jouée à 1,25 : deux coups (fissure, puis trou),
  trois morceaux retirés, deux pas en arrière. Compter les Impact et les Grab / Release dans l'ordre.
- Les derniers éclats tombent, la caméra fait un demi-tour autour de lui en 1,2 s et se pose à la place de la caméra de jeu.
- Le HUD arrive une fois la caméra posée ; le joueur a la main.

À coder (LoadingScreen, derrière un interrupteur LoadingBreak / LoadingBreakDev)
1. La vitre : Root/Shards/Shard_01 à Shard_NN (ImageLabel posés par mon script, morceaux découpés de l'illustration, 2 ou 3 images avec ImageRectOffset).
   Attributs prévus : Coup (1, 2 ou 3 = quand il tombe), Saisi (1 à 3 pour les morceaux retirés). Le code les anime ; aucun script dans l'UI.
2. Le personnage : l'avatar du joueur TEL QUEL (corps, vêtements, visage, accessoires, ses mains Roblox), en copie LOCALE
   (les autres ne voient rien), au point d'apparition ; vrai personnage caché jusqu'à la fin. Jamais de perso de remplacement,
   ni gant ni doigt ajouté. L'avatar doit être chargé avant 90 % (Player:HasAppearanceLoaded / CharacterAppearanceLoaded) ;
   s'il n'est pas prêt à 90 %, pas de casse : on passe directement au jeu.
   La vitre est à 3,7 studs devant son centre ; un morceau saisi est plaqué contre la main (entre les deux mains pour le troisième) de Grab à Release
   (WorldToViewportPoint).
   Scène 3D, pas de ViewportFrame (ni ombres ni effets de Lighting : le raccord se verrait).
   L'animation le recule de 1,6 stud : à la fin, placer le vrai personnage là où la copie s'est arrêtée.
3. La caméra (Scriptable, champ vertical) : de face à 16,6 studs du personnage, tournée de 10 degrés sur le côté, champ 40 ; demi-tour de 1,2 s autour de lui,
   sa taille à l'écran passant en douceur jusqu'à 12,5 studs derrière, 4,5 au-dessus, champ 70 ; puis caméra de jeu.
   Formule : fonction placer() de tools/clement/ui_chargement_film_prep_2026-12-22.luau (DEPART = 10).
4. Carte : RequestStreamAroundAsync au point d'apparition avant de commencer (StreamingEnabled), derrière et devant lui.
5. SKIP visible et actif pendant toute la séquence, même avant 5 s : un toucher donne la main tout de suite (fondu 0,2 s).
   LoadingDone passe à vrai seulement quand le joueur a la main (le tuto attend).
6. Visites suivantes : seulement le demi-tour. Il faut un champ dans le profil (séquence déjà vue).
7. GuiService.ReducedMotionEnabled : ni casse ni demi-tour, fondu simple.

Durée : si tout est chargé avant 90 %, la première visite dure environ 4 s de plus ; SKIP l'annule. Clément a validé le film avec cette durée.
