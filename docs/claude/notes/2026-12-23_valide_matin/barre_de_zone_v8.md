BARRE DE ZONE V8 (validée par Clément le 23/12) : texte pour la liaison, sans numéro. Remplace la partie « panneau de zone v5 » de TEXTE_CANTIN_ZONE_V5_ET_UNLOCKED.txt.

Image : A_VOIR_AU_REVEIL_2026-12-22/_pas_encore/hud_appareils/zone_barre_monuments.jpg
Lisibilité retouchée après l'essai au LAB (textes plus grands, violet plus clair, contour plus net) : zone_barre_lisible.jpg, même dossier. Aucun nom ne change.
Modèle : ReplicatedStorage/Assets/UI/BB_TreadmillGoal (352 x 107 px), copié dans UI_HUD.NextZoneGoal comme aujourd'hui. Aucun nom du contrat ne change.

CE QUI MARCHE SANS NOUVEAU CODE, une fois posé
- Title : « ZONE 2 ». Panel.Goal : « 3K SPEED ». Panel.Progress.Fill : la barre verte. La chaussure est fixe.
- BandOpen : la barre pleine avec « OPEN! », dès que le code l'affiche.
- Panel.Hint : le compte à rebours quand toutes les zones sont ouvertes.
- Pas encore visibles : la tête, la vitesse actuelle et le monument. Rien de faux ne s'affiche en attendant.

CE QUE LE CODE DOIT REMPLIR (TreadmillGoalController)
1. Vitesse actuelle : Panel.Current.Text = Format.short(vitesse) .. " /", puis Visible = true. Panel.Progress.Label reste caché : il sert seulement à garder le style actuel.
2. Grands nombres : Panel.GoalRow.RowScale.Scale = min(1, largeur de GoalRow / largeur du contenu de sa UIListLayout), les deux mesurées à Scale 1. À recalculer à chaque changement de texte : sert surtout pour « 899Qa / 900Qa SPEED » (0,87) et « 59.9Qa / 60Qa SPEED » (0,91).
3. Tête du joueur : Panel.Progress.PlayerHead. Image = GetUserThumbnailAsync(UserId, HeadShot, Size150x150), puis Visible = true.
   Position.X.Scale = math.clamp(ratio, attribut MinX, attribut MaxX). Garder Position.Y. La faire glisser avec la barre.
4. Monument : Monuments.Zone2 à Monuments.Zone12. Un seul visible : « Zone » .. zone.Index. Aucun si tout est ouvert.
5. Arrivée : BandOpen visible, monument de la zone ouverte. Title reste « ZONE 2 » (aujourd'hui le code écrit « ZONE 2 OPEN »). Cacher Panel.Current et laisser la tête au bout (MaxX).

À CHANGER
- Clément veut la barre seulement sur le tapis. Aujourd'hui NextZoneAlways et NextZoneAlwaysDev sont à true : elle reste aussi hors du tapis, en petit (L-977).
  Attention : les éteindre retire aussi l'annonce d'arrivée, que seul ce chemin affiche. Proposition : garder l'annonce, et cacher la barre hors du tapis (« Hidden » au lieu de « Small » dans Place).
- Ordinateur : l'image validée est à l'échelle 1,57. DEVICE_SCALE.Pc vaut 1,27 : la barre serait plus petite que sur l'image.

À SAVOIR
- Les vitesses de l'image viennent de Config. Zones 7 à 12 : codées mais éteintes.
- Les textes écrits par le code ont le contour, mais pas l'ombre dure de la maquette.
- La vraie tête du joueur n'aura pas le contour sombre de la maquette.

TEST À FAIRE (Clément), quand la pose et le code sont dans le DEV
Monter sur le tapis : la barre descend, la tête avance vers le navire, « 3K SPEED » se lit d'un coup d'oeil. À 3K : « OPEN! », puis la zone 3 avec le traîneau. Descendre du tapis : la barre disparaît. Refaire sur téléphone.
