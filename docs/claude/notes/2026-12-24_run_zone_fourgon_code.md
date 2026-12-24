# RUN!, entrée de zone et fourgon : tout en haut de l'écran (L-1045)

RUN!, ENTRÉE DE ZONE, FOURGON : CE QUE LE CODE DOIT CHANGER
Design validé par Clément le 24/12, avec une demande : « tout en haut de l'écran ». [Vidéo](../captures/2026-12-24_vision/17_run_zone_fourgon.mp4) · [image](../captures/2026-12-24_vision/17_run_zone_fourgon.jpg). Code lu dans origin/main le 24/12.
Aucun nom lu par le code ne change. Valeurs des mouvements : V0.

1. PLACE : TOUT EN HAUT
- Les 3 écrans ont IgnoreGuiInset : 0 = bord réel. Bandeau à 5 px, centré, entre les boutons de Roblox et cadeau / invitation / réglages.
- EventTop/Under.luau descend UI_ZoneBanner.Banner sous la rangée des événements : le retirer de PLACED. La rangée se cache pendant le bandeau.
- UI/TopSpace.luau : vérifier que les cartes comptent la nouvelle place de UI_ZoneBanner.

2. UN SEUL BANDEAU EN HAUT À LA FOIS (proposition, du plus fort au plus faible)
   1  RUN!                         danger immédiat ; coupe tout le reste
   2  Annonce admin                rare et courte, pour tout le serveur ; attend la fin de RUN!
   3  Entrée de zone               3 s ; perdue si RUN! ou une annonce est là (déjà ta règle)
   4  Fourgon                      long ; s'efface pour 1, 2 et 3, puis revient sans rejouer son entrée
   5  Barre vers la zone suivante  toujours là quand rien d'autre n'y est
- Une annonce qui arrive pendant une entrée de zone attend sa fin (déjà TopSlot).
- La rangée des événements et boosts est à la même place : elle se cache pour 1, 2 et 3. Avec le fourgon : à décider si on le rallume.
- L'alerte « on vole ta boutique » et le chrono HEIST gardent tes règles actuelles.

3. ENTRÉE DE ZONE, ZONES 1 À 12 (ZoneBannerController.display)
   local b = <UI_ZoneBanner.Banner>
   b.ZoneIcon.Image = b:GetAttribute("Icon_Zone" .. zoneIndex) ; b.ZoneIcon.Visible = true
   b.Band.Body.UIGradient.Color = b:GetAttribute("Back_Zone" .. zoneIndex)
- À écrire avant de lire les transparences du fondu. Sans ces lignes : bleu et sans emblème partout.
- Nom, vitesse, force : tes textes actuels (Config/Zones). Difficulté : ton calcul par joueur (AdvicePanel), inchangé.
- Entrée : UIScale passager 0 à 1,06 en 0,22 s (Back, Out), puis 1 en 0,12 s (Quad, Out), avec Motion.Center. Tenue 3 s. Sortie : fondu 0,6 s, sans mouvement.

4. RUN!
- UiMotion.RunBanner.Peak : 1,18 à 1,10, sinon le haut du bandeau est coupé un instant. Battement, inclinaison et bords : inchangés.
- Fin de la poursuite : bandeau et bords en fondu de 0,3 s.

5. FOURGON : LA FONCTION RESTE ÉTEINTE
- Clément l'a fait retirer le 02/12 (L-598) et n'a pas demandé de la rallumer : ArmoredVanBanner et ArmoredVanBannerDev restent à false. Seul le modèle est refait.
- Si on le rallume : même entrée que la zone, fondu 0,6 s ; ne pas rejouer l'entrée chaque seconde, ni entre « is coming » et « before it escapes ».
