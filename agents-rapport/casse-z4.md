# L-953 · casse F27 des façades Mammoth Mart et RexCo (raccord Z4 de Clément), 17/12 tard

Base ea59835c. Statut : **Codé · Vérifié auto** (banc l953casse 609/0, typecheck A/B 27/0 → 27/0, nouveau solveur 0/0). Rien poussé, aucun Play, place non modifiée ni sauvegardée.

## Écart avec le brief (important)
Le brief parle du « comportement R2 actuel » : **F27-R2 n'était pas raccordé** (src = F27 du 7d24343a ; ni Decoupe, ni Decor, ni forceFull). Or NavireZ4 est le Navire de R2 plus le Z4 (il appelle `fragments(...)` à deux retours, `cloud()` sans argument, `scan(cf,size,false)`) : Z4 sans R2 ne marche pas, et Clément demande « raccorder le lot avec R2 avant activation ». J'ai donc raccordé **R2 (modules) + Z4** dans le même commit. Conséquence : avec `StoreSmash`/`StoreSmashDev` déjà à true, **la casse du DEV change de rendu (R2) dès la fusion**, même Z4 coupé.

## Fait
- Modules de Clément tels quels (empreintes LF dans compare.pl) : client `Navire` = F27-Z4/NavireZ4 ; `Fragments`, `Nuage`, `Son`, `Decoupe` = F27-R2 ; `FacadeZ4`, `SurfaceZ4` = F27-Z4 ; `Ouvriers`, `Cadence` = F27 inchangés. Partagés : `Shared/StoreSmash/Decor` (R2), `PanneauxZ4` (Z4).
- `Shared/StoreSmash/Contacts` (blocs ADAPT déclarés) : Decor appelé après les tags (bloc 4) ; nouvelle catégorie (6) : `scan(cf,size,forceFull)` + `if forceFull~=nil then full=forceFull end` ; retour final = bloc de Clément `PanneauxZ4(shop, SurfacesZ4, scan, total, all, seen)` (six retours) **seulement si** `StoreSmashZ4` allumé, magasin sous `Zone_4`, module de données présent et **chaque MeshPart visible de `Maillages` a ses données** ; sinon, ou si PanneauxZ4 échoue (pcall), les quatre retours R2. Le relais client renvoie tous les retours.
- Interrupteur neuf en fin de `Config/Features` : `StoreSmashZ4 = false`, `StoreSmashZ4Dev = true`.
- `StoreSmashController` : Son (R2, spatialisé) créé pour l'ouvreur **et tous les témoins** (plus de filtre HearDistance au départ) ; magasin incomplet chez un témoin (modèle, Bounds ou Window absent) : session, impacts et sortie gardés, rendu lancé dès que le magasin est là (RaccordZ4 point 3).
- `StoreSmashService` : **aucun balayage avant `Lead`** (révélation : celle du film V29 si allumé, sinon de la courbe F27) ; `NextSweep` démarre à 0 (vérifié : premier balayage à la première image après Lead).
- Commentaire HearDistance de `Config/StoreSmash` mis à jour (son spatialisé).

## Données SurfacesZ4 (pas dans le dépôt)
- Module généré `src/shared/StoreSmash/SurfacesZ4.luau` (30 entrées, 1 984 cellules, 348 K caractères), **mis dans .gitignore** (souhait de Clément de ne pas diffuser la géométrie). Copie prête : `C:\StealAShop\agents\casse-z4\SurfacesZ4.luau` → **à copier dans `C:\StealAShop\src\shared\StoreSmash\` pour que Script Sync le pose** ; absent = casse R2 partout (sûr).
- Produit en lecture seule par `tools/ironix/casse-z4/` (preparer.sh → PreparerZ4 de Clément recopié tel quel, lire-mcp.luau, assembler.py). Le DEV était en Play : préparé dans la place **PROD ouverte en Edit**, mêmes 30 maillages, découpés aux **tailles exactes du DEV** lues dans le serveur du Play (tailles-dev.txt) ; le contrôle de Clément 30 / 1 984 passe (la PROD seule donne 2 015 : ses façades sont plus larges). Transfert par le journal de Studio, empreintes des 30 chaînes vérifiées. À refaire après tout changement de maillage ou de taille en Zone_4.

## Bancs
- l953casse 609/0 : comparaison (11 modules + Volume/Contacts, mutants rouges), on (Z4 : six retours, cellule gauche puis droite du même maillage, pas de doublon, maillage sans données = R2, hors Zone_4 = R2, session Z4 serveur+client avec repli graphique et restauration, témoin sans Window puis rendu, forceFull, pas de balayage avant Lead), film, off, **z4off** (nouvelle passe : coupé = R2). Mutants vérifiés rouges : interrupteur Z4 changé ; garde Lead retirée.
- Corrigé au passage dans run.sh (rouge dès la base depuis f0cd3ef2) : passes non-film coupent aussi `UnboxV29`, passe off coupe aussi `StoreSmash`.
- l953film (25 échecs) et telephone (arrêté) **déjà rouges à la base ea59835c** (même cause f0cd3ef2), non touchés.

## Demande du 17/12 tard (V29-QTE)
- (1) NextSweep = 0 : oui ; (2) aucune casse avant la révélation : garde Lead côté serveur ; gain chez les spectateurs : NavireZ4 ne montre l'objet qu'à `t >= shape.lead` (même révélation) ; tuto : jamais de session StoreSmash (accroche.pl).
- (3) **Aucun interrupteur de plus** : StoreSmash lit déjà la durée et la révélation par `Rendu.timeline(result)` (Shared/StoreSmash/Film), sans constante 1,74 / 2,85. Module attendu : **le même nom, `StarterPlayerScripts/Client/Controllers/ShelfOpen/V29/Rendu`** (src/client/Controllers/ShelfOpen/V29/Rendu.luau). Essai avec le Rendu V29-QTE d'origin/main substitué : passe film verte, 10 000 kg à 12,65 s, révélation 2,64 s partout ; la passe film reconnaît maintenant les deux révisions par empreinte (629d3470 / f6e567d1) et prend leurs repères.

## Non fait, à décider
- R2 « Synchronisation » : PoseV29 et la Base exacte du film au serveur et aux témoins, origine temporelle commune avec la préparation du client : demande RevealController / StoreHeistService (hors périmètre).
- Coût supposé non mesuré : PanneauxZ4 décode les données de la boutique à chaque `Contacts(shop)` (serveur au début de session, chaque client à la création de Navire).
- À jouer (Cantin, rendu Clément) : casse d'une façade Mammoth Mart / RexCo vue par l'ouvreur et un témoin jusqu'à la fin des 5 s, repli en plaquettes.
