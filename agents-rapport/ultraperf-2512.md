# ULTRA PERFORMANCE (Cantin 25/12)

Base `8b0dda89`. Statut : **Codé · Vérifié auto**, pas joué. Rien poussé, place seulement lue (Édition, `UI_Settings`).
Interrupteur : `UltraPerf = true`, `UltraPerfDev = true`, avec `SettingsFix`. Coupé : ni rangée, ni attribut, ni écoute, ni proposition.

## Ce que chaque mode coupe

| | PERFORMANCE MODE (inchangé) | ULTRA PERFORMANCE |
| --- | --- | --- |
| Ombres, flous | coupés | coupés |
| Auras | débit au quart | coupées |
| Tout ce que coupe VISUAL EFFECTS sur OFF | non | oui (casse allégée, traînées, halos, gerbes, zones vivantes, vent, effets d'interface) |
| Particules, faisceaux, traînées, lumières de toute la map | non | coupés |
| Contours, halo et rayons du ciel, nuages, fumées | non | coupés |
| Verdure du jardin du hub (buissons, fleurs, herbes) et passants | non | cachés ; les arbres et toute pièce solide restent |
| Foule des braquages | non | ne se forme plus (celle déjà là finit) |
| Vitre | non | 4 éclats au lieu de 10, plus creusée à chaque coup |
| Objets exposés, mutations, cadeaux et caisse du hub, geste de l'invite E | non | immobiles |
| Secousses, zoom de poursuite, éclair d'écran | non | coupés, toutes sources |
| Animations des personnages loin ou hors de l'écran | non | allégées par le moteur (`ClientAnimatorThrottling`) |

**Jamais coupé** : vigiles, leur lampe et leur cône ; pièges armés ; flèche et contour du tuto ; contours du voleur, de l'intrus et du casseur ; témoins (leur « ? » annonce la police) ; textes, prix, raretés, barres de PV, invites ; collisions et portées.

## Comment
- **Exclusif** : allumer l'un éteint l'autre, à l'écran (`SettingsController`) et au serveur (`SettingsService`). Les autres choix du joueur (VISUAL EFFECTS, CAMERA SHAKE…) gardent leur état et reviennent à la sortie.
- **Sauvegarde** : champ facultatif `Settings.Ultra`, sans changement de version. Ancien profil : éteint. Profil abîmé avec les deux : ULTRA seul. Un ancien serveur qui réenregistre les réglages perd ce champ (retour à éteint).
- **Rangée** : copie de `PerfRow` faite à l'exécution, juste après elle ; la liste s'allonge seule. Rien dans StarterGui. Si Clément pose `UltraPerfRow` (enfants de `PerfRow`), elle est prise à la place. Pas mise au contrat : le ContractChecker la dirait absente à chaque Play.
- **`UltraPerfController`** (neuf) : 150 éléments et 2 ms par image au plus, le plus lourd d'abord ; aucune boucle une fois la file vide. Il prend des propriétés que les autres contrôleurs n'écrivent presque jamais (`Lifetime`, `Range`, `LocalTransparencyModifier`), donc la nuit, les auras et les scènes continuent de piloter `Enabled` et `Rate`.
- **Proposition** : « Game running slow? Try ULTRA PERFORMANCE in Settings! », une fois par session, sous 20 images par seconde en moyenne sur 30 s (`Stats.FrameTime`, le relevé de `FrictionController`). Jamais pendant le chargement, le tuto ou en arrière-plan. Jamais allumé seul.

## Vérifié automatiquement
- Banc `ultraperf2512` : voir la fin. Vrais fichiers, attentes écrites à la main, 30 mutants attrapés.
- Typecheck : 28 / 1, aucune différence avec la base.
- Bancs voisins : liste à la fin.

## Pas prouvé
- **Le gain en images par seconde** : aucune mesure, il faut un vrai téléphone faible.
- Que `Range = 0` et `LocalTransparencyModifier = 1` enlèvent tout le coût (et pas seulement l'image) : le moteur ne le dit pas. Pour les particules, la doc de Roblox le dit : une durée de vie de 0 empêche toute émission.
- L'aspect de la rangée copiée et du jardin sans verdure.

## Limites
- Un contour qu'un autre code voudrait éteindre pendant le mode peut revenir allumé à la sortie, jusqu'au tri suivant de ce code.
- Une lumière agrandie par le serveur pendant le mode se rallume chez ce joueur.
- **Pas fait** : matière `SmoothPlastic` (environ 45 000 pièces à réécrire puis à remettre, trop cher pour ces téléphones) ; la carte « SECURED », qui tourne quelques secondes ; l'animation des passants, cachés mais pas arrêtés.

## V0
Textes de la rangée et du message, 4 éclats, 150 éléments et 2 ms par image, 20 images par seconde sur 30 s, verdure cachée sauf arbres, les deux dans le même envoi = ULTRA.

## À poser par le chef
1. Lanceur des bancs, fin de `BANCS=(` : `"ultraperf2512:$REPO/tools/ironix/bancs/ultraperf2512-banc/run.sh:$REPO"`
2. Réserve : la ligne `UltraPerf`.
3. Rien à écrire dans les fichiers réservés (batte, scènes, boutique Robux, vol, magasins, événements).

## De Clément (facultatif)
Une rangée `UltraPerfRow` à lui, avec son icône : la copie porte celle de PERFORMANCE MODE. Son avis sur le jardin sans fleurs ni buissons.

## Ce que Cantin regarde (DEV, téléphone)
Réglages, ULTRA PERFORMANCE sur ON : PERFORMANCE MODE s'éteint tout seul. Traverser le hub, braquer un magasin, semer le vigile : sa lampe et son cône se voient toujours. Remettre sur OFF : tout revient.

## Bancs
- `ultraperf2512`, lancé directement (pas encore dans le lanceur) sur l'arbre `src` `8d56ac00` : 197 vérifications, 0 échec, dont 30 mutants tous attrapés. Effets 90, réglages allumé 26, coupé 8, rangée de Clément 6, lecteurs 37.
- Sur le même arbre, par le lanceur, tous SUCCÈS : `reglages`, `hud1612`, `petitssons`, `animaux`, `boutone2212`, `petitsmonde`, `fideliteb1`, `lotl1612`, `perfclient2212`, `mobileperf`, `caisse5`, `caisseraccords`, `vitrine1712`, `l843ferme`, `fidelitemonde`, `vitrecoups`, `a225`, `a542`, `a281`, `a269`, `streakdef`, `tapisneufs`, `effetsarmes`.
- Sur un arbre un peu plus ancien (les fichiers qu'ils jouent n'ont pas changé depuis), SUCCÈS : `portes`, `a459`, `a99`, `a316`. `a429` : sauté par le banc lui-même.
- Rouges en route, dus à ce lot et réglés : `a225`, `a542`, `a281` (faux Roblox sans `Config/Settings` complet : ces lecteurs lisent maintenant l'attribut directement) ; `perfclient2212` (son faux `Config` a reçu un `Settings`, aucune attente changée).
