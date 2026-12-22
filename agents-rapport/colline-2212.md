# Roi de la colline (Cantin 21/12, lancé le 22/12, lot `colline`)

Base `fa2a3c9f`, branche `worktree-agent-aed87b0e76aba555c`, rien poussé. Interrupteurs `HillEvent = false`, `HillEventDev = false` tant que
la zone de Clément manque. Statut : **Codé, Vérifié auto** (banc 66/66). Pas testé en jeu. Aucune valeur existante changée.

**L'événement n'existe pas tant que le chef n'a pas posé les deux blocs de `Config/LiveEvents` ci-dessous**, même interrupteur allumé.

## Ce que le joueur verra

1. Un admin lance « KING OF THE HILL ». La bannière et la pastille habituelles des événements s'affichent, 3 min, avec un message :
   « Stay ALONE at the flag to score. Bat the others out! ».
2. Il court au drapeau, près de la sortie du hub. Seul dedans, son temps monte. Un autre entre : contesté, personne ne marque.
3. Un coup de batte (celui du couloir, inchangé) projette l'autre à environ 9 studs, à terre 2 s. Il revient à pied, sans autre pénalité.
4. Tout le serveur voit les changements de tête (10 s d'écart au moins), un rappel à 30 s, puis le gagnant.
5. Le gagnant reçoit un objet dans son inventaire, avec un message qui le nomme.

## Règles V0 (toutes dans `Config/Hill`, à valider par Cantin)

| Sujet | V0 | Pourquoi |
| --- | --- | --- |
| Durée | 180 s | tient dans un jour de 8 min, laisse le temps de revenir plusieurs fois |
| Plusieurs dedans | contesté, personne ne marque | sinon la batte ne sert à rien, et des complices marqueraient ensemble |
| Égalité | le premier arrivé à ce temps | pas de prolongation, toujours un seul gagnant |
| Temps minimum | 10 s | traverser la zone ne gagne rien ; en dessous : aucun gagnant |
| Mort, à terre, étourdi, attrapé, colis en ouverture | ne marque pas, ne bloque pas ; temps gardé | un joueur battu ne doit pas bloquer en restant allongé |
| Départ | ne peut pas gagner, le suivant gagne ; revenu sur ce serveur, il retrouve son temps | |
| Seul sur le serveur | lancement refusé ; seul en route : plus personne ne marque | pas d'objet sans adversaire |
| Porteur d'un objet volé | ne marque pas, ne bloque pas, message | il garde son objet, la zone n'est pas un abri |
| Bouclier débutant, tuto | ne marque pas, ne bloque pas, message | la batte ne peut rien contre eux |
| Immobile | moins de 3 studs en 15 s : ne marque plus, ne bloque plus | contre l'AFK |
| Nuit | refusé à moins de 60 s de la nuit ; si elle tombe : fin et gagnant désigné | le couloir ferme |
| Autre événement | un seul événement live à la fois, règle existante | |
| Arrêt par un admin | aucun lot | |
| Objet gagné | un colis de la plus haute zone braquée par le gagnant, chances des rayons, plus haute rareté × 1,5 | même lot que le cadeau de 15 min et la case BOX de la roue |
| Inventaire plein | objet dû, nouvel essai toutes les 2 s | perdu s'il quitte le serveur (rien dans le profil) |

« Retour rapide » : obtenu par le lieu (près du hub) et le relevé en 2 s. Pas de téléportation. À confirmer avec Cantin.

Complices : l'un laisse l'autre gagner, au plus un colis par événement. Sans lancement par les joueurs, le gain est borné par le
nombre d'événements. À revoir si on le met au planning souvent.

## Lignes à poser par le chef

**1. `src/shared/Config/LiveEvents.luau`**, juste avant le commentaire `-- Le rendez-vous du samedi, 16 h à Paris` (texte exact :
`tools/ironix/bancs/colline-banc/format.luau`) :

```lua
-- Roi de la colline (Cantin 21/12 ; HillService, Config/Hill) : le format n'existe qu'avec Features.HillEvent (ou HillEventDev
-- dans le jeu DEV), lu au chargement. Shared/LiveFeatures absent (bancs à liste de modules fixe) : coupé.
local HILL_EVENT: boolean = (function(): boolean
	local ok, on = pcall(function(): any
		return (require(script.Parent.Parent.LiveFeatures) :: any).On("HillEvent")
	end)
	return ok and on == true
end)()
if HILL_EVENT then
	table.insert(Formats, { Id = "HillKing", DisplayName = "KING OF THE HILL", Effect = "Stay alone at the flag the longest to win an item", Duration = 3 * 60, Effects = {} } :: Format)
end

```

**2. Même fichier**, juste avant `for id in Pills do` (`pastille.luau`) :

```lua
if HILL_EVENT then
	Pills.HillKing = { Short = "KING OF THE HILL", Color = "#FFD23F", Glyph = "👑" }
end
```

Le banc pose lui-même ces deux blocs dans sa copie ; une fois dans le fichier, il saute cette étape. Coupé, la liste des formats, la
pastille et le panneau admin ne changent pas.

**3. `src/shared/Contract/Tags.luau`**, dans `Tags.List`, après la ligne `WheelZone` :

```lua
	{ Tag = "HillZone", For = "zone du Roi de la colline, dans le couloir (facultatif : sans elle, événement impossible)" },
```

**4. `src/shared/Contract/UI.luau`**, après le bloc `UI_Wanted` :

```lua
-- « Roi de la colline » (Cantin 21/12 ; Features.HillEvent, HillController) : classement de la manche, une copie de List.Template
-- par joueur qui a marqué. Écran demandé à Clément, pas encore livré : facultatif (absent : rien). Enabled = false au repos.
table.insert(UI.Screens, {
	Name = "UI_Hill",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Timer", Class = "TextLabel" },
		{ Path = "Status", Class = "TextLabel" },
		{ Path = "List", Class = "GuiObject" },
		{ Path = "List.Template", Class = "GuiObject", Template = true },
		{ Path = "List.Template.Rank", Class = "TextLabel" },
		{ Path = "List.Template.Avatar", Class = "ImageLabel" },
		{ Path = "List.Template.PlayerName", Class = "TextLabel" },
		{ Path = "List.Template.Score", Class = "TextLabel" },
		{ Path = "List.Template.Crown", Class = "GuiObject" },
		{ Path = "List.Template.You", Class = "GuiObject" },
	} :: { Element },
})
```

**5. Lanceur commun des bancs** (hors dépôt) : `"colline2212:$REPO/tools/ironix/bancs/colline-banc/run.sh:$REPO"`

**6. `docs/claude/RESERVE-prochaines-MAJ.md`**, ligne « Roi de la colline » : remplacer `rien` par `HillEvent : false / false`.

Rien à ajouter à `Net/Definitions`, `Types/Profile`, `Config/Monetization` ni `Config/LiveFeatures`.

## Lancer l'événement (rien à coder dans le panneau)

- Ce serveur : `StartEvent`, texte `HillKing` (« KING OF THE HILL » apparaît dans la liste des événements). Arrêt : `StopLive`.
- Tous les serveurs : `StartEventAll`, texte `HillKing`. Un serveur où c'est impossible le refuse.
- Temporaire : une ligne au planning de `Config/LiveEvents`, par exemple
  `{ Event = "HillKing", Weekday = 0, Time = "16:00", Zone = "Paris" }` dans `Weekly`. Limite : si ce serveur est alors en pleine nuit ou n'a
  qu'un joueur, l'événement s'arrête aussitôt, sans report.
- Refus possibles, dits à l'admin : pas de zone, zone mal placée, batte libre coupée, moins de 2 joueurs, trop près de la nuit.

## Fiche pour Clément

1. **Lieu** : dans le couloir, zone 1, à 30 studs environ après le mur de nuit (x ≈ 60 dans la map), au milieu de la chaussée. Jamais en
   zone safe : la batte n'y projette personne, le code refuse alors l'événement. Rien devant les vitres. Emplacement à vérifier
   dans la map, je ne l'ai pas relu dans Studio.
2. **Modèle** : `ENV_Z1_Hill`, tag **`HillZone`**, un seul dans la map. Il reste posé toute l'année : le code ne le cache pas.
3. **`Bounds`** (Part, enfant direct ou plus bas) : **18 × 12 × 18 studs**, posée au sol, invisible, ancrée, `CanCollide`, `CanTouch` et
   `CanQuery` coupés. C'est elle qui compte les points. 18 studs : un coup donné au centre (environ 9 studs) sort la cible.
4. **Sol** : un disque ou un carré de 18 studs qui montre exactement le bord de `Bounds`, 1 stud de haut au plus, montable de partout sans
   sauter, sans mur ni rebord (la projection s'arrête à 2 studs d'un mur).
5. **Drapeau** : `Flag`, au centre, 14 à 16 studs de haut pour se voir depuis la sortie du hub, mât fin, `CanCollide` coupé. Le code
   ne l'anime pas.
6. **Écran `UI_Hill`** (ScreenGui, `Enabled = false`), petit, sur un côté, visible au téléphone, sans bouton :
   - `Timer` (TextLabel, « 2:41 ») ; `Status` (TextLabel, « CONTESTED! », « THE HILL IS FREE », « Nom HOLDS THE HILL ») ;
   - `List` avec un `UIListLayout` trié par `LayoutOrder`, et `List.Template` (invisible), 6 lignes au plus :
     `Rank` (« 1 »), `Avatar` (ImageLabel), `PlayerName`, `Score` (« 24s »), `Crown` (celui qui marque), `You` (ma ligne).
   Facultatif : sans lui, l'événement se joue avec la bannière, la pastille et les messages, mais le joueur ne voit pas son temps.

## Preuves

- Banc `tools/ironix/bancs/colline-banc/run.sh` : `on` 51 contrôles, `off` 7, 8 mutants sur 8 attrapés. Vrais HillService, EventService,
  BatService, CarryService, DisplayService, UnboxService, Prize/Grant, HillController. Bouchons : nuit, tuto, vigiles, Robux,
  potions, tapis, télémétrie.
- 1 joueur : refus. 2 : temps, contestation, vrai coup de batte, départ, égalité, arrêt admin, 9 s insuffisantes, bouclier, tuto,
  porteur, immobile, mort, nuit, inventaire plein. 6 : contestation, classement, meneur parti, un seul objet pour tout le serveur.
- Don unique : `mut-du` (lot resté dû) et `mut-manche` (manche réglée plusieurs fois) cassent « un objet pour Ada seule » (2 et 9 objets).
- Coupé : ni format, ni pastille, ni accroche ; attributs forcés à la main : aucun effet.
- Typecheck, blocs 1 et 2 posés : ancien solveur 28, nouveau 1, comme la base. Suite complète des bancs pas lancée.
- Le don est retiré du dû avant d'être fait : une erreur du chemin commun peut perdre l'objet (ligne WARN), jamais le doubler.

## Risque et ce que seul un humain peut juger

- Risque pour le joueur : lot perdu s'il quitte le serveur avec un inventaire plein, avant d'avoir libéré une place.
- À sentir en jeu : durée, taille de la zone face à la projection, longueur du retour, gêne pour ceux qui braquent la zone 1.
- Le gain est une récompense : un passage humain court avant la PROD, une fois la zone posée (2 joueurs, 3 min).
