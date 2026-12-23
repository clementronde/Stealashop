# Objet convoité (L-1007), 22/12

Statut : `Codé`, `Vérifié auto` ; reste le test de Cantin (sauvegardes : DEV seul jusque-là). Base 5539d340.

## Ce qui est fait

- Chaque objet garde le nombre de vols réussis entre joueurs : `Items[uid].Coveted = { Count, Day?, By? }`, champ facultatif de `Types/Profile`, sans changement de version. Absent = 0 ; un ancien profil n'est pas réécrit.
- `CovetedService` compte au dépôt chez le voleur, par l'accroche `PvPService.AfterSteal` (vrai joueur volé seulement : ni magasin PNJ, ni bot, ni objet rendu). Elle n'a qu'une place et RevengeService l'occupe : le service la prend dans `Start`, après tous les `Init`, compte, puis rappelle RevengeService.
- Un vol par voleur, par objet et par jour UTC. La mémoire voyage avec l'objet : elle tient après un changement de serveur, un départ ou un aller-retour. Elle est effacée au premier vol d'un autre jour, ou au chargement du profil.
- Attributs `StolenCount` et `StolenTier` (0 à 3) sur l'objet exposé, au sol, tenu en main et porté par un voleur. Jamais volé ou interrupteur coupé : aucun attribut.
- Précision de Clément (22 h 45), dans `CovetedFxController` (client, neuf) :
  - texte `StolenLabel` de l'étiquette : « STOLEN x{N} », montré dès le palier 1, caché en dessous. DisplayService remplit le reste de cette étiquette ; il n'a pas eu besoin de changer pour ça ;
  - aura `FX_Coveted_1` à `_3` : une seule copie par objet, retirée quand l'objet part ou change de palier. Règle de distance déjà en place pour les halos (`Config/DisplayHalo` : posée à moins de 50 studs de la caméra, retirée au-delà de 55). Rien avec VISUAL EFFECTS sur OFF ;
  - élément ou modèle absent : rien, aucun visuel construit par le code.
- Interrupteur `CovetedItems = false`, `CovetedItemsDev = true`, lu à chaque vol. Coupé : rien n'est compté, montré ni nettoyé ; une marque existante reste et suit l'objet.

## Accroches posées hors de mes fichiers (2 lignes)

- `PvPService.deposit`, dans l'objet donné au voleur : `Coveted = if entry then entry.Coveted else nil,`
- `DisplayService.buildItemModel`, avant `return display, income` : `if entry.Coveted ~= nil then (require(ReplicatedStorage.Shared.Config.Coveted) :: any).Mark(display, entry) end`

À la fusion :
- Tout autre service qui prend `PvPService.AfterSteal` doit le faire dans `Init`, ou rappeler le précédent.
- L'en-tête de PvPService dit « entry : à copier, jamais à changer ». CovetedService y ajoute son champ exprès, avant d'appeler RevengeService.

## V0 à annoncer à Cantin

- Jour = jour UTC.
- 20 voleurs notés au plus par objet et par jour ; au-delà, un nouveau voleur ne compte plus ce jour-là. Borne de la taille du profil.
- Un ancien propriétaire qui revole son objet après le dépôt compte comme un voleur. Deux amis en boucle font donc 2 par jour au plus, pas plus.

## Limites

- Objet tombé au sol pendant un portage : pas d'attribut tant qu'il est par terre ; ils reviennent dès qu'il est repris.
- Interrupteur coupé en direct : les modèles déjà construits gardent leurs attributs jusqu'à leur prochaine construction.
- Restauration admin : l'objet revient avec le nombre de la copie.
- Le vol d'un objet sous antivol au sol passe par le même dépôt, mais n'est pas joué par ce banc.

- Objet tenu en main : l'aura suit, mais `StolenLabel` n'est pas rempli (son étiquette est dans l'outil, pas dans le modèle). D'où la demande à Clément de livrer ce texte caché.

## Lignes à poser par le chef

`Config/LiveFeatures.Hot` (lecture à chaque appel vérifiée) :

```lua
		CovetedItems = true, -- L-1007 : CovetedService et Config/Coveted, à chaque vol et à chaque modèle construit
		CovetedItemsDev = true,
```

`Contract/Attributes`, liste `Read` :

```lua
		{ Name = "ReferenceSize", On = "modèle FX_Coveted_1 à _3 (studs, facultatif, L-1007)", By = "CovetedFxController" },
```

`StolenCount` et `StolenTier` sont posés par le code, pas par Clément : rien à vérifier au contrat.

`Contract/UI`, après la boucle des `Weight` (même forme) :

```lua
for _, billboardDef in UI.Billboards do
	if billboardDef.Name == "BB_Item" or billboardDef.Name == "BB_Carry" then
		table.insert(billboardDef.Elements, { Path = "StolenLabel", Class = "TextLabel", Optional = true, Note = "le nombre de vols n'est pas affiché (L-1007)" })
	end
end
```

`Contract/Models`, après `WitnessFlash` :

```lua
local CovetedFx: ModelSpec = {
	Key = "CovetedFx",
	Label = "effets des objets convoités (FX_Coveted)",
	Category = "Objets",
	Names = { "FX_Coveted_1", "FX_Coveted_2", "FX_Coveted_3" },
	Class = "Model",
	Parts = {},
}
Models.CovetedFx = CovetedFx
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, CovetedFx)
```

Lignes de contrat non essayées : à passer au typecheck et au banc du contrat à la pose.

Lanceur, fin du tableau `BANCS` :

```
	"convoite:$REPO/tools/ironix/bancs/convoite-banc/run.sh:$REPO" # 22/12 (L-1007) : vols comptés sur l objet
```

## Pour Clément (prêt à coller)

> **L-1007, objets convoités : le code est prêt, il manque tes visuels.** Un objet volé entre joueurs garde son nombre de vols, même quand il change de propriétaire. Palier 1 dès 3 vols, 2 dès 5, 3 dès 10. Sur le modèle de l'objet, le code pose deux attributs : `StolenCount` (le nombre, absent = 0) et `StolenTier` (0 à 3).
>
> **Texte** : dans `BB_Item` (et `BB_Carry` si tu le veux aussi quand l'objet est porté), un TextLabel `StolenLabel`, livré caché (`Visible` décoché). Le code y écrit « STOLEN x3 » avec le vrai nombre et le montre dès 3 vols.
>
> **Auras** : trois Model dans `ReplicatedStorage/Assets/FX`, `FX_Coveted_1` (flammes), `FX_Coveted_2` (grand feu), `FX_Coveted_3` (void). Dans chacun, une pièce `Root`, et directement dessous des `Attachment` qui portent tes particules, lumières et Beam. Seuls ces `Attachment` sont copiés sur l'objet, `Root` tombant au centre de l'objet et orienté comme lui ; une pièce ou un maillage ne serait pas copié, dis-le si ton void en a besoin. Facultatif : l'attribut `ReferenceSize` sur le Model (en studs, plus grand côté de l'objet qui t'a servi de modèle) pour que l'aura suive la taille de l'objet ; sans lui, elle garde la sienne. Comme les halos, elle n'est montrée qu'à moins de 50 studs de la caméra.
>
> Aucun script. Tant qu'un élément manque, rien ne s'affiche à sa place. Noms proposés : si tu en préfères d'autres, dis-le avant de les poser.

## Vérifié automatiquement (commit b3f5ca6a, arbre src 334ab9e9)

- **Banc neuf `convoite`** : 258 vérifications, 0 échec, dont 28 mutants tous rouges sur la vérification attendue. Trois passes : dépôt tel quel en jeu DEV (105), interrupteurs coupés (65), dépôt tel quel en jeu PROD (60). Lancé directement (`bash run.sh`), pas encore inscrit au lanceur.
  - Vrais services de vol, d'exposition et de sauvegarde (PvP, Carry, Display, HeldItem, Revenge, Rebirth, PawnShop, Admin, Data, ProfileStore) sur le faux Roblox à plusieurs serveurs d'`ancienprofil`.
  - Joué : deux amis en boucle, 3e voleur, objet rendu en route, départ de la victime en plein vol, vol au bot, changement de serveur, jour suivant (même serveur puis rechargement), ancien profil, champ abîmé, horloge en avance, borne à 20, vente, revenu, renaissance, remise à zéro et restauration admin (DEV), objet exclusif, copie Revenge, aucun UserId envoyé au client.
  - Réglé dans la copie du banc seulement : Rebirth et RebirthBT allumés, Revenge prêt avec des Ids de banc.
- **Bancs voisins** (lanceur, 16) : 13 SUCCES : pvp2112, correctifsvol, revenge2212, prodreset, prodresetcoupe, ancienprofil, coteobjet, carrynotlost, depotdedans, topitems2212, vitrepresentoir, wanted2212, displaybestfloor. 3 rouges, avec exactement les mêmes échecs sur la base 5539d340 : volsimple (20), pc1712jeuvol (1), volsave (2 par passe). La ligne « Validation » du lanceur dit donc NON à cause d'eux. Aucun nouvel échec. (volsave avait d'abord dépassé le délai ; relancé seul avec un délai plus long.)
- **Typecheck A/B** : 28 / 1 des deux côtés, 0 require inconnu, aucune différence.

## Pas vérifié

- Rendu réel des auras et du texte : rien n'est livré. À juger par Clément une fois les modèles posés.
- Aucun Play ni appel à Studio.
- Test de Cantin avant la PROD (sauvegardes) : dans le DEV, deux comptes, se voler un objet, le revoler le même jour après un changement de serveur : le nombre ne monte pas une deuxième fois pour le même voleur. À lire sur l'attribut `StolenCount` de l'objet tant que `StolenLabel` n'est pas posé.
