# Texte de liaison pour Cantin (sans numéro ; à pousser par le Chef de projet après validation et pose)
**Zone 11, toit de DRAGON'S ROOST : bébé dragon animé.** Modèle `ENV_Z11_OeufDragon`, dans `STORE_Z11_DragonsRoost`. Décor seul : aucune collision, aucun tag, aucun script.
- À jouer côté client : `ENV_Z11_OeufDragon/Animations/Boucle` par son `AnimationController` (`Animator` déjà dedans), en boucle, 6 s. Comme le samouraï de la zone 7.
- 7 pièces reliées par des `Motor6D`, aucun maillage à os. `Nid` et les six rondins `Cale_01` à `Cale_06` sont ancrés, les autres suivent.
- Marqueur **`Souffle`** (à 2,9 s, une fois par boucle). À ce moment, pour chaque `ParticleEmitter` du modèle : attendre son attribut `Delai`, puis `Emit(EmitCount)` si l'attribut existe, sinon `Enabled = true` pendant `Duree` secondes. 152 particules par souffle, rond de fumée compris.
- Lumière `Lueur` (`PointLight`) : au marqueur, `Enabled = true`, monter `Brightness` à l'attribut `Eclat`, revenir à 0 en `Duree` secondes, puis `Enabled = false`.
- Tout est éteint au repos. Si le joueur est loin (plus de 250 studs, à toi de régler), ne pas jouer la boucle.
- Exemple qui marche hors du jeu : fonction `souffle` de `tools/clement/oeuf_dragon_anime_z11_LAB.luau`.
