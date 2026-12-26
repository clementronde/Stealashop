# Bouclier de base : le dôme (texte pour Cantin, VFX, 22/12)

Dôme validé par Clément dans Studio. Aspect figé. État au 26/12 : modèles publiés, pose dans le DEV en attente ; la version arrive dans L-981.
Les collisions, l'entrée et la règle de vol sont à toi : je n'y touche pas.

## Le modèle (après publication, rangé par bouclier_dome_build.luau, ACTION="RANGER" ; RETOUR annule, VERIFIER contrôle)
- ReplicatedStorage/Assets/FX/FX_Shield_1 (cyan, 1 h et les 10 minutes offertes), FX_Shield_2 (or, 24 h), FX_Shield_3 (violet rose, 72 h, éclats qui montent).
- Le numéro est BaseShieldTier : trois modèles, rien à recolorer par code (plus simple qu'un modèle à trois jeux de couleurs : voile, lignes, halo, anneau, tuiles et particules changent).
- PrimaryPart "Root" (invisible) = centre du dôme au sol. Tout est ancré, CanCollide, CanQuery, CanTouch et ombres coupés.
- Attributs du modèle : Tier (1, 2, 3), Hours (1, 24, 72), Radius (48,2), OffsetZ (-18,5).
- Demi-sphère de rayon 48,2 : 96,4 studs de large, 48,2 de haut. Aucun script dedans.
- Pièces : Veil, Lines, LinesInside, Glow, Ring, RingGlow, TileFace, TileRim.

## Allumer et éteindre
- La parcelle porte BaseShieldUntil (heure serveur de fin) et BaseShieldTier (1, 2, 3 , déjà dans ton code).
- Allumer tant que BaseShieldUntil > workspace:GetServerTimeNow() : cloner Assets.FX["FX_Shield_" .. BaseShieldTier], puis
  PivotTo(boutique:GetPivot() * CFrame.new(0, 0, -18.5)). À la fin : disparition, puis détruire le clone. Palier qui change : remplacer le clone.
- Côté client : LinesInside est invisible. La montrer (Transparency = attribut ShownTransparency, 0,05) seulement quand la
  caméra est à moins de 48,2 studs de Root ; sinon Transparency = 1. Sans cela, de dedans on ne voit pas les lignes.
- Boutique agrandie (fond à +40) : ScaleTo(57 / 48.2) et pivot à z = 0. Avec l'étage : rayon 66.
- Voisines 3 et 4 : les deux voiles se croisent sur 16 studs (80 studs entre boutiques). Agrandi ou étage, le voile
  traverse le bâtiment voisin (visuel seulement).

## Temps restant
- Temps restant = BaseShieldUntil - workspace:GetServerTimeNow(). Attache Root/TimerPoint (devant, à 24 de haut) : y accrocher le BillboardGui du compte à rebours (UI à fournir, pas faite).

## Apparition, repos, coup, disparition (à brancher sur tes événements)
- Root porte 277 attaches C001 à C277, du sol au sommet (UpVector vers l'extérieur, attribut CellRadius).
- Tuiles modèles invisibles TileFace et TileRim : cloner sur une attache, taille (2r, 0.3, 1.73r), r = CellRadius.
- Apparition (environ 1 s) : Lines, Veil et Glow cachés, tuiles posées de C001 à C277, puis on remet le dôme.
- Repos : de temps en temps, une bande de tuiles TileRim très transparentes qui monte.
- Coup reçu : tuiles TileFace sur les attaches proches du point d'impact, puis l'anneau s'éloigne. Il me faut ce point.
- Disparition : dôme caché, tuiles TileRim qui tombent une par une puis disparaissent.

## Coût (mesuré sur les fichiers)
- 5 190 triangles par dôme (6 730 avec les lignes intérieures, seulement pour qui est dedans) ; six dômes : 31 140.
  Avant allègement : 16 144 par dôme.
- 4 pièces transparentes par dôme ; 24 petits émetteurs pour le 72 h (palier 3).
