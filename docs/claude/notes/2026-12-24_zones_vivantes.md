# Pour Cantin : la règle « quand il ne se passe rien » (L-1038, 24/12)

**Ce que c'est.** De temps en temps, un petit objet 3D qui bouge, un par zone. **Validés par Clément à ce jour : le parapluie de la zone 1, la boule d'herbes de la zone 10 et la petite pluie du Château (zone 11).** Les autres zones arrivent une par une. Deux zones ont un temps à elles : neige à Noël (zone 3), petite pluie rare au Château. Rien chez les Vikings (choix de Clément). Visuel seulement, chez chaque joueur : aucun remote, rien côté serveur, aucune récompense, aucune collision, aucun effet sur le vigile, la vitesse ou les coups.

**Un moment peut partir seulement si tout est vrai :**
1. le joueur est dans la zone depuis 8 s, dans la rue, pas dans un magasin ni dans sa boutique ;
2. il n'est pas poursuivi (`ChaseController.IsChased()` faux) et aucun vigile n'en poursuit un autre à moins de 90 studs ;
3. aucun événement (`EventThemeController`), aucun camion ni fourgon dans la zone ;
4. aucune ouverture de colis, aucune scène, aucune fenêtre ouverte ;
5. le dernier moment date d'au moins 60 s (hasard entre 60 et 100 s).

**Si ça change en route.** Le moment finit vite et proprement : l'objet continue tout droit et rapetisse en 0,5 s. Il ne disparaît jamais d'un coup. La neige baisse en 1,5 s pendant un événement ou une scène, puis revient ; pendant une poursuite, elle reste à moitié. La pluie, elle, s'arrête en 1,5 s et ne reprend pas.

**La petite pluie (zone 11)** suit les mêmes conditions qu'un moment. Elle dure 25 à 30 s (3 s pour arriver, 3 s pour partir) ; la première après 3 minutes au plus tôt, puis une toutes les 8 à 12 minutes. Pas de moment pendant la pluie. Ces durées sont une proposition à régler en jeu.

**Où ça vit.** Un seul contrôleur côté client, dans la zone du joueur seulement. Il reprend tel quel le bloc MODULE de `tools/clement/ambiances_vivantes_lab_2026-12-24.luau` : `AV.herbe`, `AV.couches` (pluie et neige), `AV.couronnes`, `AV.mouille`, `AV.ondes`, `AV.vent`. La pluie et la neige sont des ParticleEmitter natifs dans des boîtes invisibles placées devant la caméra ; les réglages sont dans la fonction `couche` du même fichier. Les autres objets viennent du bloc MODULE MOMENTS de `moments_vivants_lab_2026-12-24.luau` et `…_lot2.luau` : `M.ZONES[zone].fait(t, …)` donne la place de chaque pièce au temps `t`, puis un seul `BulkMoveTo` ; repère = milieu des deux `Bounds` de la zone, au sol. Aucun os, aucun Animator. Les pièces 3D sont créées à l'entrée de la zone, réutilisées, puis rangées.

**La lumière de la pluie** passe par le système des thèmes, comme un thème léger de priorité plus basse que les événements et la nuit. Sinon deux systèmes se battent pour la même lumière. La pluie est calme : le ciel est seulement un peu voilé, son fond ne change pas.

**Réglage allégé** (téléphone ou qualité basse) : un peu moins de la moitié des particules et des éclaboussures, 5 flaques au lieu de 8. En qualité 1 à 3 : pas de pluie ni de neige, seulement les moments.

**Interrupteurs** : `ZoneAmbience` et `ZoneCalmMoments`, éteints en PROD, avec leur variante `…Dev`.

**La nuit** : la neige reste ; pas de pluie et pas de moment.
