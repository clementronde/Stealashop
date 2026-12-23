# Cartes Unlocked v5 : ce que le code doit remplir (L-1014)

Posées dans le DEV v2864. Le tableau et la liste sont dans le bloc ci-dessous. Corrigé le 23/12 : les icônes de tapis s'appellent `UI_Icon_Treadmill_<Variante>`, sans le préfixe `ICON_`, réservé aux objets.

```text
Clément → Cantin : cartes Unlocked v5, validées par Clément le 22/12. Aspect figé. Remplace les textes v2, v3 et v4.

Pose : tools/clement/ui_unlocked_v5_pose_2026-12-22_pret.luau (écrit par la publication des 7 images). Vise StarterGui.UI_NextPurchase.UnlockBounds.Column.Window.Banner (L-949). Les cadres autour restent. Le décalage de téléphone est plafonné à 18 px, sinon la carte couvre le bouton cadeau du HUD v3 sur un écran de 667. Sauvegarde MapBackups/2026-12-22_UI_unlocked_v5, REVERT disponible.

Taille : tout est dans Banner, ne pas la recalculer. 352 px sur un téléphone de 844, 318 sur 667, 609 sur un écran de 1920 (10 % de plus que la v4). Sur 1366 : 477 px, soit 6 % de plus.

Marche sans code : Title, ItemName, Price (dans BuyButton), Icon, BuyButton, GoButton, CloseButton, TimerBar.Fill, StyleTrail, StyleWeapon, StyleUpgrade, StyleZone. La ligne des valeurs reste cachée et le fond des trails reste bleu tant que ce n'est pas codé.

Selon la carte :
             fond            Icon                          ItemName            ValueAfter          ValueIcon
Trail        StyleTrail      ICON_Trail_<nom>              couleur du trail    couleur du trail    attribut IconSpeed
Arme         StyleWeapon     ICON_TOOL_<Id>                blanc (posé)        doré (posé)         attribut IconStrength
Tapis        StyleUpgrade    image posée dans l'écran      blanc (posé)        doré (posé)         attribut IconSpeed
Zone         StyleZone       image posée dans l'écran      blanc (posé)        sans objet          sans objet
Icon et le choix du Style sont déjà dans ton code : rien à changer là.

À coder :
1. ValueRow.Visible = true (trail, arme, tapis). Trail : « ×%g » de Cosmetics.Multiplier (porté, puis nouveau). Arme : Tools.Power avec Format.short. Tapis : Formulas.TreadmillGain(niveau), puis (niveau + 1), « +6/s ». ValueIcon.Image = l'attribut du tableau, lu sur ValueRow.
2. Plus de 5 caractères dans l'une des deux valeurs (« +192/s ») : cacher ValueBefore, Arrow et ValueAfter, montrer ValueOnly avec la nouvelle valeur seule.
3. Même écart partout. Après avoir écrit les textes, et quand Banner.AbsoluteSize change :
   local g, w = ValueRow:GetAttribute("Gap"), Banner.AbsoluteSize.X
   Arrow.Position.X.Scale = ValueBefore.Position.X.Scale + ValueBefore.TextBounds.X / w + g
   ValueAfter.Position.X.Scale = Arrow.Position.X.Scale + Arrow.Size.X.Scale + g
4. Trail, fond : StyleTrail.UIGradient.Color = StyleTrail:GetAttribute("Back_" .. id).
5. Trail, texte : UIGradient.Color de ItemName, ValueAfter et ValueOnly = StyleTrail:GetAttribute("Text_" .. id). Arme et tapis : remettre les dégradés posés.
   Ce sont des ColorSequence déjà calculées, une paire par trail. Trail absent de la liste : garder le bleu et le texte posés.
6. Achat réussi : Owned.Visible = true, BuyButton.Visible = false.
Facultatif : ItemName en capitales (string.upper) et « LEVEL 2 » pour le tapis, comme sur la planche. « Treadmill Lv 25 » et « MAGMA HAMMER » tiennent aussi.

Les 22 trails de Config/Cosmetics (origin/main, 22/12). Un trail ajouté ou une Color changée : prévenir, on relance le générateur.
Id              Nom          Bonus  Icône                    Attributs de StyleTrail
Sweat           Sweat        x1.5   ICON_Trail_Sueur         Back_Sweat / Text_Sweat   (couleur du milieu du nom : #93ceff)
Dust            Dust         x2     ICON_Trail_Poussiere     Back_Dust / Text_Dust   (couleur du milieu du nom : #ffdfa9)
Confetti        Confetti     x2.2   ICON_Trail_Confettis     Back_Confetti / Text_Confetti   (couleur du milieu du nom : #ff7373)
Foam            Foam         x2.3   ICON_Trail_Ecume         Back_Foam / Text_Foam   (couleur du milieu du nom : #4be8ff)
Ink             Ink          x2.5   ICON_Trail_Encre         Back_Ink / Text_Ink   (couleur du milieu du nom : #c393ff)
Coins           Coins        x2.6   ICON_Trail_Pieces        Back_Coins / Text_Coins   (couleur du milieu du nom : #ffd448)
Sand            Sand         x2.8   ICON_Trail_Sable         Back_Sand / Text_Sand   (couleur du milieu du nom : #ffd281)
Wind            Wind         x3     ICON_Trail_Vent          Back_Wind / Text_Wind   (couleur du milieu du nom : #9dffda)
Snow            Snow         x3.3   ICON_Trail_Neige         Back_Snow / Text_Snow   (couleur du milieu du nom : #e1f2ff)
Footprints      Footprints   x3.7   ICON_Trail_Empreintes    Back_Footprints / Text_Footprints   (couleur du milieu du nom : #6aff8c)
CandyCane       Candy Cane   x4     ICON_Trail_CanneSucre    Back_CandyCane / Text_CandyCane   (couleur du milieu du nom : #ff5f6f)
Aurora          Aurora       x4.5   ICON_Trail_Aurore        Back_Aurora / Text_Aurora   (couleur du milieu du nom : #43ff97)
Turbo           Turbo        x5     ICON_Trail_Turbo         Back_Turbo / Text_Turbo   (couleur du milieu du nom : #ff8e3c)
LightningTrail  Lightning    x6     ICON_Trail_Eclair        Back_LightningTrail / Text_LightningTrail   (couleur du milieu du nom : #ffea59)
Rainbow         Rainbow      x7     ICON_Trail_ArcEnCiel     Back_Rainbow / Text_Rainbow   (couleur du milieu du nom : #ff6ad0)
Comet           Comet        x8     ICON_Trail_Comete        Back_Comet / Text_Comet   (couleur du milieu du nom : #93daff)
Lava            Lava         x10    ICON_Trail_Lave          Back_Lava / Text_Lava   (couleur du milieu du nom : #ff8437)
Hyperspace      Hyperspace   x12    ICON_Trail_Hyperespace   Back_Hyperspace / Text_Hyperspace   (couleur du milieu du nom : #bd93ff)
GalaxyTrail     Galaxy       x16    ICON_Trail_Galaxie       Back_GalaxyTrail / Text_GalaxyTrail   (couleur du milieu du nom : #c593ff)
Phoenix         Phoenix      x20    ICON_Trail_Phenix        Back_Phoenix / Text_Phoenix   (couleur du milieu du nom : #ffa640)
BlackHole       Void         x25    ICON_Trail_TrouNoir      Back_BlackHole / Text_BlackHole   (couleur du milieu du nom : #c393ff)
Sakura          Sakura       x40    ICON_Trail_Sakura        Back_Sakura / Text_Sakura   (couleur du milieu du nom : #ffaed4)
ICON_Trail_Sakura n'est pas encore publiée (lot « Trail Sakura »).

Icônes (validées par Clément, 22/12 au soir ; PAS ENCORE dans le DEV, la pose sera annoncée dans L-1014)
Pose : tools/clement/poser_icones_unlocked_2026-12-22_pret.luau. Decals dans ReplicatedStorage/Assets/Icons : UI_Icon_Treadmill_<Variante> (Base, Silver, Gold, CashRegister, Police, LaserVault, Ice, Toxic, Candy, Fire, Void, Casino, Japan) et UI_Icon_Zone8 à UI_Icon_Zone12.
À coder dans UnlockBannerController, iconOf : tapis = Decal UI_Icon_Treadmill_<variante du niveau proposé>, cherché comme UI_Icon_Zone<n> (pas Icons.get : un nom ICON_ hors Config/Items ferait une ligne rouge au ContractChecker). Sans cela, la carte garde l’image de repli.
Zone = Decal UI_Icon_Zone<n>, le même que dans l'Index : une zone a une seule icône partout.
```
