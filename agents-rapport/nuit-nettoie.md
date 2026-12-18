# La nuit vide le couloir des objets abandonnés (NightClearsCorridor, Cantin 18/12)

Statut : Codé · Vérifié auto (banc neuf vert, mutants rouges) · Validé T- sans objet · En PROD sans objet.
Base `e9d6bfc2`, commit `Code : la nuit vide le couloir des objets abandonnés (NightClearsCorridor, Cantin 18/12)`, rien poussé.

## Inventaire : ce qui pouvait rester au sol dans le couloir à la tombée de la nuit (avant)

| Cas | Où il vit | Durée de vie | Survivait à la nuit ? |
| --- | --- | --- | --- |
| Objet tombé à une capture par un vigile (`CarryService.Fail` « Caught ») | `Workspace/CarryDrops` | **sans limite** (`GuardDropForever` = true depuis le 14/12) | **Oui, pour toujours** (seul un ramassage l'enlevait) : c'est le cas signalé par Cantin |
| Objet tombé d'un coup de batte (`CarryService.Drop`), objet volé lâché (`DropStolen`) | `CarryDrops` | `Bat.DroppedLifetime` 15 s | Oui, ≤ 15 s |
| Pluie d'objets (`ItemRainService` → `PlaceItemDrop`) | `CarryDrops` | `ItemRain.Lifetime` 60 s (nouvelles chutes en pause la nuit) | Oui, ≤ 60 s |
| Objet d'un joueur poursuivi passé à la police (`Transfer`, repli `PlaceItemDrop`) | `CarryDrops` | 15 s | Oui, ≤ 15 s |
| Caisses du camion explosé (rayon d'événement `Truck_<n>`) | `EventShelf_…` | `FlightTime + BoxLifetime` (60 s) ; le départ à l'alerte ne les retire pas | Oui, jusqu'à ~1 min |
| Caisses de la Fortune Tower ouverte | `EventShelf_Truck_Fortune_<n>` | 60 s ; l'alerte ne referme qu'une vitrine pas encore cassée | Oui, jusqu'à ~1 min |
| Caisses du fourgon blindé cassé | `EventShelf_Truck_ArmoredVan_…` | `ArmoredVan.DropLifetime` 60 s ; l'alerte ne fait fuir qu'un fourgon intact | Oui, jusqu'à ~1 min |
| Objet sorti d'une caisse d'événement et pas pris | dans son rayon d'événement | même durée que le rayon | Oui (avec le rayon) |
| Objet sorti d'une caisse d'un magasin PNJ et pas pris, caisses des rayons | rayon du magasin | nouveau tirage `RefillAll` à chaque tombée de la nuit | Non, déjà nettoyé : pas retouché |
| Colis posé sous antivol (`UnboxService.PlaceBox`) | boutique du joueur (zone safe) | — | Hors périmètre (boutique) : pas touché |
| Potions au sol (`PotionService`) | couloir | 180 s | Oui, mais `Features.Potions = false` : hors service, pas touché |

## Ce qui change (V0)

À la tombée de la nuit (`NightCycleService.nightfall`), après le passage, le mur et la téléportation, avant le nouveau tirage des rayons, si `NightClearsCorridor` (ou `NightClearsCorridorDev` en DEV) :
- `CarryService.ExpireDropsWhere(côté couloir)` : chaque objet au sol côté couloir expire tout de suite par le chemin normal `expire` (minuteur annulé, modèle retiré, `OnDropExpired` : retour au rayon par StoreHeistService, objet volé rendu à sa victime par PvPService, vigile et invite de batte relâchés ; la pluie se recompte seule).
- `StoreHeistService.RemoveEventShelvesWhere(côté couloir)` : chaque rayon d'événement côté couloir est retiré par `removeEventStore` (caisses, ouvertures, objets sortis non pris), comme à la fin de sa durée de vie ; le minuteur d'origine trouve ensuite le rayon déjà retiré et ne fait rien.
- « Côté couloir » = même règle que `IsInCorridor` (pas côté safe du mur ; sans mur, hors volumes SafeZone).
- Objets portés, zone safe, boutiques : rien ne bouge. Aucune sauvegarde touchée. Journal de la nuit : « couloir vidé : N objet(s) au sol, M rayon(s) d'événement ».
- Fichiers : `NightCycleService.luau`, `CarryService.luau` (+ `ExpireDropsWhere`), `StoreHeistService.luau` (+ `RemoveEventShelvesWhere`), `Config/Features.luau` (`NightClearsCorridor = true`, `NightClearsCorridorDev = true`, lus à chaque tombée de la nuit). Coupé = exactement comme avant.

## Vérifié automatiquement

- Banc neuf `nuitnettoie` (inscrit au lanceur) : on 30, off 25, noteleport 31 vérifications, 0 échec ; lancement `.lancements-bancs/20261218-142149-fbb3f504`, SUCCES sur l'arbre du commit. Couvre : objet de pluie, objet de capture sans limite, objet de batte, rayon d'événement côté couloir retirés (OnDropExpired une seule fois, plus de modèle, plus « tenu ») ; objet au sol en zone safe et dans une boutique, rayon d'événement côté safe, objet porté en zone safe et dans le couloir (sans téléportation) gardés ; profil inchangé ; coupé : rien ne disparaît.
- Mutants (copie de `src`) : appel du nettoyage retiré → 13 échecs ; filtre « tout » au lieu du côté couloir → 4 échecs.
- Bancs voisins : nuitmaison, murnuit, tutonight, a27 (camion), a188 (pluie), a21-night, fourgon1412, vandecompte, fourgonannonce verts ; a30 (T26), a426 (7) et carrynotlost (vol : 13 + 10) rouges **à l'identique sur la base** `e9d6bfc2` (relancés sur un worktree de la base).
- Typecheck A/B : ancien solveur 28 → 28, nouveau 1 → 1 (Audio61, déjà là), aucune différence.

## Supposé / à voir

- Un objet lâché **pendant** la nuit (vigiles de nuit coupés, tout le monde téléporté : pas de cas aujourd'hui) n'est retiré qu'à la nuit suivante.
- Aucune fiche de test humain : changement ordinaire hors catégories critiques (l'objet nettoyé retourne à son rayon ou à sa victime, rien de sauvegardé n'est perdu). Cantin peut l'observer en jouant : laisser un objet au sol dans le couloir (capture), attendre la nuit, il disparaît.
