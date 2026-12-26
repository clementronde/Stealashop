# Coup de batte : ce que Cantin code (validé par Clément le 26/12, « batte de baseball, nice »)
Film : `StealAShop-Art/A_VOIR_AU_REVEIL_2026-12-22/_pas_encore/batte_ce_qui_manque/film.mp4`. Lignes lues sur origin/main 46c9f8d2. Valeurs du film, à mettre dans `Config` ; « V0 » : ma proposition, jamais essayée en jeu.
**Interrupteur** `BatImpactFeel` / `…Dev` (nom proposé), DEV d'abord ; coupé : tout comme avant. **Où** : 1, 2 et 4 seulement si `eject` est vrai (BatService 1026 : PvP libre, hors zone safe, ni intrus ni démasqué). La zone safe garde L-986. Scène de home run (`SceneAfterHit`, 1194) : elle passe devant, rien de tout ça.
**À publier avant** : `BatLaunchShort` n'a pas d'identifiant (Clément lance `Guards/Anims_Batte_Cible_2026-12-26/publier_batte_cible.ps1 -Publier`). 0,933 s, sans boucle, Action, corps entier, marqueur `Land` à 0,5 s. Déjà publiées : `SwingBat` 139976434081020, `SwingBat_Full` 76594864131240.
**Contrat** (`Animations.luau`, 83) : ajouter `BatLaunchShort` (marqueur `Land`) et `SwingBat_Full` (marqueur `Impact`), facultatives.

## 1. La cible encaisse (ce qui change le plus)
Existe : `knockDown` (BatService 954) la met en ragdoll dès l'accord du serveur, et `BatStun` lui fait jouer `Knockback` (BatController 699), que le ragdoll cache.
Le piège : `Ragdoll.Apply` coupe les articulations, donc aucune animation ne se voit pendant l'envol. Dans ce mode, **ne pas l'appeler** ; garder le reste.
- **Contact** : quand la batte touche sur l'écran du frappeur. Avec `BatSeenHit`, le coup part souvent dès le clic (BatController 536 à 541), et la cible peut s'envoler avant la batte. Le serveur attend donc `max(0, 0,167 s - ping du frappeur)` ; rien si le coup est parti à l'`Impact`. Le client doit dire lequel des deux (booléen borné, seulement pour l'image). `task.delay`, jamais d'attente dans `applyHit`.
- **Serveur** : étourdissement et objet lâché tout de suite, comme avant. Au contact, attribut `BatLaunch` = `GetServerTimeNow()`. 0,12 s plus tard, l'envol : même `ejectVelocity` (20 studs/s, 0,45 s en l'air), même `SetOwner(nil)`, même `RagdollCap`, même autorisation anti-triche, même fin à 2 s.
- **V0, sans ragdoll** : pas de `PlatformStand` ni d'état `Physics` (l'animation compte sur la hauteur de hanches) ; corps tourné vers le frappeur ; vitesse à plat tenue 0,45 s par une `LinearVelocity` en mode `Plane`, sinon le Humanoid freine.
- **Client de la cible** : à `BatLaunch`, joue `BatLaunchShort`, fondu 0, à la place de `Knockback`. Vitesse 0,556 pendant 0,12 s (images 0 à 2 : elle se plie), puis 1. Encore en l'air à `Land` : vitesse 0 jusqu'au sol, comme `holdDown` (ChaseController). Ensuite `Stunned`, déjà enchaînée (BatController 699 à 705) : la dernière image est sa pose de départ.
- **Les autres joueurs** : rien à coder, ils voient l'animation de la cible par la réplication.
- **Le frappeur** : si `sureHit` et `streetHit` (BatController 473 et 493), il joue tout de suite `BatLaunchShort` en local sur la cible et la tient à l'image 2. Il la coupe quand celle de la cible arrive, ou si le serveur refuse (`SeenHit.AnswerSeconds`).
- Animation absente ou pas chargée : ragdoll d'aujourd'hui.

## 2. Arrêt de 0,12 s pour les deux
Existe : 0,07 s, frappeur seul, même dans le vide (AnimFeel 144, BatController 603). À faire : 0,12 s si le coup touche, 0,07 s dans le vide. Cible : c'est le pli du point 1. Passer par `StrikeFeel.hold` sur la **seule** piste du coup, jamais `HoldPlayer` (il figerait les jambes en course). Ni serveur, ni caméra, ni déplacement ne s'arrêtent.

## 3. Départ plus franc (tous les coups de batte)
N'existe pas. `AdjustPlayer` : 0,8 au clic, 1,6 au marqueur `SwingStart`, 1 après l'`Impact`. L'`Impact` reste à 0,167 s. Attention : `hold` rend la vitesse d'avant (1,6) ; appeler `StrikeFeel.setSpeed(piste, 1)` pendant l'arrêt.

## 4. Secousse, frappeur seul, au contact, si ça touche
Existe : `UI/CameraShake`, pas pour la batte. `Add("BatHit", { Duration = 0.2, Amplitude = 0.22, Angle = math.rad(0.8), Frequency = 22, Roll = true, Depth = false })` (valeurs de `GlassThrow.ShakeHitter*`) et `Scope.BatHit = true`, pour que CAMERA SHAKE la coupe.

## 5. Traînée (tous les coups de batte)
N'existe pas : aucun code ne lit `SwingStart` ni `SwingEnd` (L-580). Un `Trail` nommé `SwingTrail`, allumé de `SwingStart` à `SwingEnd` : `Lifetime` 0,09 ; couleur 255, 250, 241 ; transparence 0,58 à la tête, 1 à la queue ; deux `Attachment` à 1,45 et 2,3 studs de la prise, vers le bout. **Nous le posons éteint dans `TOOL_Batte`** ; absent : rien.

## 6. Corps entier à l'arrêt
`SwingBat_Full` seulement si le perso ne bouge pas (`MovingKick.MoveThreshold`) ; en mouvement, `SwingBat`. S'il part pendant le coup : `SwapPlayer`, comme les coups de vitrine. Le nom est figé à BatController 137, 588 et 603 ; mêmes réglages pour `_Full` dans `AnimFeel.Hitstop` et `MarkerSounds` (195).

**Tests, à deux joueurs** : cible pliée puis envolée, vue des trois côtés ; avec 100 ms de ping ; contre un mur, au bord d'un trou ; frapper en courant (les jambes courent) ; zone safe inchangée ; CAMERA SHAKE sur OFF.
