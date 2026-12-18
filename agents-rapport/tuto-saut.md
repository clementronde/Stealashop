# Tuto : saute pour sortir du tapis (TutoJumpHint, Cantin 18/12)

Codé, vérifié auto. Base 7908231e. Interrupteur `TutoJumpHint` / `TutoJumpHintDev` = true (coupé : exactement comme avant).

- Étape 6 (sur le tapis) : titre inchangé « RUN ON THE TREADMILL », sous-ligne « THEN JUMP TO GET OFF » (même en nuit de vol).
- Étape 7 atteinte et joueur encore sur le tapis : titre « JUMP TO GET OFF THE TREADMILL » (sans geste, flèche, barre), jusqu'à la descente, puis la consigne d'avant (COLLECT MORE, plaque, boutique) reprend. Y compris plaque prête ou boutique proche mais joueur encore dessus.
- Ajout : rang de coche JumpOff = 12 (la coche de fin d'étape tombe à l'apparition du titre saut ; une 2e à la reprise, négligeable).
- Fichiers : Config/Tutorial (V7.Texts.JumpOff, V7.JumpSub, Order), Config/Features, Shared/TutorialV4 (ctx.jumpHint, v7Train, étape 7), TutorialV4Controller (ctx.jumpHint), banc neuf tools/ironix/bancs/tutojump-banc (50 vérifs, 3 mutants dont 2 tués sur 3 testés ; le 3e mutant sans effet réel), UI de Clément inchangée.
- Bancs tuto voisins rouges à l'identique de la base (tutov7 5, tutoguide 5, tutov5 22, tutov4 44, tutohotbar 1, tutoaudit 7, tutogift 5, tutoguard 5 ; tutoarrows et tutonight verts). Typecheck A/B : 28 / 1, aucune différence.
- À jouer (Cantin, sans fiche) : rester sur le tapis après l'étape 6, voir le titre saut, sauter, voir la suite.
