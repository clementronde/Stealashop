# Console, manette et tactile : contrôle du 24/12 (L-980)

**Console et manette, contrôle du 24/12 (DEV v2970, 96 écrans mesurés ; code lu sur origin/main, jamais essayé avec une vraie manette)** | Clément → Ironix

1. **`UI_Feedback` : aucun chemin manette.** Pas de `Motion.SetCloser`, pas dans `Config/Gamepad.Popups` : ni bouton choisi à l'ouverture, ni fermeture par B. À ajouter ; essayer aussi le clavier à l'écran dans `MessageBox`.
2. **`UI_CashOffer` : même manque** (`CashShortController` : `Motion.Open` et `Motion.Close` sans `SetCloser`). À brancher avant d'allumer `CashShortOffer`.
3. **Pastilles de boost** (`EventPillsController`) : la bulle s'ouvre au survol ou au toucher, jamais à la manette. L'ouvrir quand la pastille est choisie.
4. **Aide des touches** : L1 / R1 changent d'objet, B ferme les fenêtres, rien ne le dit à l'écran. Montrer l'image de la touche (`GetImageForKeyCode`), sur manette seulement.
5. **Textes trop petits sur télé.** Seuil conseillé : 26 px à 1080p (Microsoft, Xbox Accessibility Guideline 101). Mesuré à 1920 x 1080 : aides des Réglages 16, récompenses Daily 16, chiffres du vendeur 14, compteur Displayed 19, Rebirth 19 à 25, alerte de vol 20, « Inventory » 21, VIP 21, inventaire 22, Revenge 18 à 23, Feedback 23, revenu du HUD 24, chances de la roue 24. Proposition : sur console seulement (`HudDevice`), agrandir les fenêtres par un `UIScale`, sans sortir de 96 / 54 px. Un texte de 16 px demande x 1,6 : pour Réglages et Daily, l'agrandissement seul ne suffira sans doute pas, Clément revoit ces deux écrans.
6. **À voir en jeu** : `UI_EventTop` et `UI_Announce` (tailles et places faites par le code, non mesurables en Edit) : rester à 54 px du haut sur télé.

Côté Clément : `TvPosition` sur `LeftRail`, `RightRail`, `RunBanner`, `UI_ZoneBanner.Banner`, `UI_EventBanner.Banner`, pose prête, pas encore lancée.
