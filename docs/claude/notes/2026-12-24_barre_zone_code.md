# Barre vers la zone suivante, version 2 (L-1005)

[Vidéo, seconde partie](../captures/2026-12-24_vision/02_barre_zone_speed_qui_vole.mp4) · [les onze zones](../captures/2026-12-24_vision/02_barre_zone_toutes.jpg)

Le modèle se pose dans le DEV dès que ses deux images sont publiées.

BARRE DE ZONE, VERSION 2 (validée par Clément le 24/12, 16 h 57) : CE QUE LE CODE DOIT CHANGER
Vidéo : bandeau_zone_speed_qui_vole.mp4, seconde partie (numéro 2). Code lu dans origin/main le 24/12. Valeurs mesurées dans la vidéo.
Repère : le modèle posé porte l'attribut Design = "v9" (BB_TreadmillGoal). Sans lui, tout reste comme aujourd'hui.

1. TEXTE ET THÈME (TreadmillGoalController)
- Panel.Goal : « 3K », sans le mot SPEED (la chaussure le dit). Panel.Current ne change pas (« 1.8K / »).
- Couleurs de la zone : attribut Theme (ColorSequence) de Monuments.Zone<n>, à copier dans le Color du UIGradient de
  Panel.Progress.Fill.Art et de BandOpen.OpenBar.OpenArt. Sans cela, toutes les zones restent bleues.
- PC_SCALE_V8 : 1,75 pour ce modèle (560 x 101 px), au lieu de 1,57. Téléphone : 1 (320 x 58). Haut : inchangé (8 px).
- Panel.Progress.PlayerHead n'existe plus dans le modèle (il est facultatif dans le contrat).

2. LES « + » QUI VOLENT (GainController.onTraining, TreadmillRhythmController.Deliver, flyGain)
- Bandeau visible : la cible est le bout de la partie remplie (bord droit de Panel.Progress.Fill, milieu de la hauteur),
  relue pendant le vol. Bandeau caché : la cible reste le compteur Speed, comme aujourd'hui.
- 5 vols par seconde au plus : les gains sont regroupés, la somme affichée ne change pas.
- Départ : autour du joueur, une fois à gauche, une fois à droite, à 38 à 104 px de lui, hauteur + ou - 24 px.
- Modèle : GainFly (caché, dans NextZoneGoal) : copie dans UI_HUD, Amount.Text = « +55 ».
- Apparition 0,16 s : taille 0 à 1,28 en 0,10 s (Back, Out), puis 1 en 0,06 s (Linear).
- Pause 0,24 s ; il monte de 10 px entre le départ et la fin de la pause (0,40 s).
- Vol 0,36 s (Quad, In) : taille 1 à 0,38, trajet courbé de 40 px au plus sur le côté (c x sin(pi x u), u de 0 à 1).

3. L'ARRIVÉE
- Fill et le nombre avancent en 0,12 s (Linear). Les deux au même moment, avec le compteur Speed (HoldSpeed).
- Poussée : tout le bandeau, depuis son centre, 100 % à 104,5 % puis 100 % en 0,18 s (demi-sinus). Plusieurs arrivées
  ensemble : une seule poussée, jamais additionnées. L'AnchorPoint actuel est (0,5 ; 0) : compenser en Y pour rester centré.
- Petit éclat blanc au bout du remplissage.
- Entrée du bandeau : depuis son centre, 0 à 100 % en 0,35 s (Back, Out, dépassement 1,9), au lieu de glisser du haut.

4. ZONE ATTEINTE, 0,10 s après la dernière arrivée
- BandOpen visible (thème de la zone atteinte). BandOpen.OpenFull : « ZONE %d UNLOCKED! », visible ; Title et
  BandOpen.OpenLabel cachés, puis remis après. (Sans ce code : « ZONE 2 » et « UNLOCKED! » côte à côte.)
- Flash : BackgroundTransparency 0 à 1 en 0,16 s (Linear).
- Taille : 100 % à 120 % puis 100 % en 0,30 s (demi-sinus), puis respiration de + ou - 1,2 % (période 0,9 s).
- 46 étoiles, copies de Star (cachée) placées derrière le bandeau, ImageColor3 au choix (255,214,60), blanc, (255,150,40) :
  départ sur une ellipse de 130 x 20 px autour du centre, vitesse 90 à 300 px/s, vie 0,5 à 1,15 s,
  distance = vitesse x vie x 0,75 x (1 - (1 - u)^2,2), hauteur x 0,8, chute 60 x u² px,
  taille 14 px x (0,6 à 1,1) x (2,6 - 1,6 u), opacité min(1, 2 (1 - u)).
  Star a 10 % de marge de chaque côté. Téléphone modeste : 20 étoiles suffisent.
- Durée à l'écran : OPEN_TIME (4 s) reste.
- Zone suivante : le bandeau revient sur la nouvelle zone (thème, monument, objectif), avec la même entrée de 0,35 s.

5. TOUTES LES ZONES OUVERTES, OU ZONE SUIVANTE PAS ENCORE SORTIE
- BandOpen.OpenFull : « NEW ZONE: 2d 04h 12m » (NextZoneUnix), sinon « NEW ZONE SOON ». Title, OpenLabel, Panel.Hint et les
  monuments cachés. Aucun « + » ne vole vers le bandeau : ils vont au compteur Speed.
  Sans ce code, ce cas affiche « SOON / ALL ZONES OPEN / UNLOCKED! » : pas joli, à faire avant la PROD.

6. PRIORITÉS INCHANGÉES : blocked() (poursuite, objet porté, fenêtres, tuto) et la carte Unlocked passent avant le bandeau.
Pas concernés : SpendFx, TreadmillFxController. Aucun son dans la vidéo : à choisir à part.

NOMS GARDÉS : NextZoneGoal, Title, Panel.Goal, Panel.Current, Panel.Hint, Panel.GoalRow.RowScale, Panel.Progress, .Fill, .Label,
BandOpen, BandOpen.OpenLabel, Monuments.Zone2 à Zone12. NOUVEAUX : Panel.Progress.Fill.Art, BandOpen.OpenBar.OpenArt,
BandOpen.OpenFull, Flash, Star, GainFly (Amount, Icon).
