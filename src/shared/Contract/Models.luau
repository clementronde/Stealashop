--!strict
-- Contrat d'intégration des modèles (doc, section 10.4) et préfixes de nommage (10.3).
--
-- Règle de recherche (la même pour le code, voir Contract/Find) : un enfant obligatoire
-- est cherché parmi tous les descendants du modèle, pas seulement ses enfants directs
-- (un Attachment vit forcément dans une pièce). Un nom doit y être unique.
--
-- Part.Name est un nom exact, ou un format ("ShelfSlot_%02d") quand From et To sont
-- donnés : série numérotée de From à To. Min = nombre minimum de la série (défaut : To).
--
-- Les objets ITM_* suivent le catalogue (Config/Items, catalogue v2) : noms acceptés et nombre
-- attendu en sont tirés, comme les anciens noms du catalogue v1 que le ContractChecker refuse.

local Items = require(script.Parent.Parent:WaitForChild("Config"):WaitForChild("Items"))
local BoxModel = require(script.Parent.Parent:WaitForChild("BoxModel")) -- L-758 : noms des colis par zone

export type Part = {
	Name: string,
	From: number?,
	To: number?,
	Min: number?,
	Class: string?, -- classe attendue (IsA), seulement quand le doc la donne
	Invisible: boolean?, -- Transparency = 1
	Tag: string?, -- tag porté par l'élément ou un de ses descendants
	Inside: { Part }?, -- enfants obligatoires de cet élément
	Note: string?, -- précision du doc, ajoutée au message
	-- Élément facultatif : le code a un repli quand il manque. Absent, le ContractChecker écrit un
	-- avertissement (orange, pas compté comme un problème) ; mal nommé ou de la mauvaise classe, un
	-- problème, comme les autres.
	Optional: boolean?,
	-- L-086 (a46) : élément sur le départ, que le code ne lit plus. Absent (en tout ou en partie), rien
	-- n'est écrit ; présent, il est contrôlé comme les autres (classe, doublons). Pour une série, aucun
	-- numéro n'est obligatoire.
	Silent: boolean?,
	-- Vague 42 (a148) : l'élément (Attachment, pièce ou Model) doit être dans la boîte englobante du modèle ;
	-- dehors, un avertissement (orange). Seule vérification possible de « à l'intérieur » hors de Studio.
	InBounds: boolean?,
}

export type ModelSpec = {
	Key: string,
	Label: string, -- nom en clair, au pluriel, pour le rapport
	Category: string, -- catégorie du rapport
	Tag: string?, -- tag qui désigne ces modèles
	Prefix: string?, -- préfixe de nom (10.3) qui désigne ces modèles
	ExceptPrefix: string?, -- noms au préfixe Prefix qui relèvent d'un autre contrat (vague 73 : TOOL_Unbox_*)
	-- Noms exacts qui désignent ces modèles, quand ni un tag ni un préfixe ne suffisent (ENV_ et FX_
	-- sont les préfixes de tout le décor et de tous les effets).
	Names: { string }?,
	Class: string?,
	PrimaryPart: string?,
	Attributes: { string }?,
	BodyAttachment: boolean?, -- accessoire : un attachment de corps dans Handle
	Parts: { Part },
	-- Tous les éléments facultatifs, et un modèle qui n'en a aucun doit quand même être signalé
	-- (chaque élément absent = un avertissement) au lieu de compter comme un bloc de greybox « pas
	-- encore livré » : comptoirs du hub sans ShopPad (L-071). Les arches (InfoPoint seul) restent
	-- « pas encore livré » sans lui.
	WarnWhenEmpty: boolean?,
	Expected: { string }?, -- noms d'exemplaires attendus
	ExpectedCount: number?, -- nombre d'exemplaires attendus (noms différents)
	Known: { [string]: boolean }?, -- seuls noms acceptés ; un autre nom est signalé (objets ITM_)
	Renamed: { [string]: string }?, -- ancien nom → nom à prendre
	Retired: { [string]: boolean }?, -- anciens noms retirés du contrat
	Tolerated: { [string]: boolean }?, -- a429 : noms acceptés sans être attendus (modèles de l'autre catalogue d'objets)
	SpinPrefix: string?, -- préfixe des pièces qui tournent sans fin sur l'axe Y de leur pivot (objets ITM_)
	WavePrefix: string?, -- préfixe des pièces qui font un va-et-vient sur l'axe Y de leur pivot (objets ITM_)
}

-- Vitre pré-fracturée : 30 à 40 éclats (5.4 et MOD-010) ; le 10.4 écrit Shard_01 à
-- Shard_40, donc Shard_01 à Shard_30 obligatoires, jusqu'à Shard_40 permis.
local WINDOW_FRACTURED: Part = {
	Name = "WindowFractured",
	Class = "Model",
	Inside = {
		{ Name = "Shard_%02d", From = 1, To = 40, Min = 30, Note = "30 à 40 éclats, 5.4" },
	},
}

local Store: ModelSpec = {
	Key = "Store",
	Label = "magasins PNJ",
	Category = "Magasins PNJ",
	Tag = "NPCStore",
	Prefix = "STORE_",
	Class = "Model",
	Parts = {
		{ Name = "Window" },
		WINDOW_FRACTURED,
		{ Name = "Shutter" },
		{ Name = "Door" },
		{ Name = "Bounds", Class = "BasePart", Invisible = true },
		-- Plus d'attribut Tier exigé (L-033) ; vague 76 : plus de types de colis, chaque emplacement reçoit un colis
		-- dont la rareté est tirée dans celles de la zone (ShelfBoxes.ZoneOdds). Un Tier laissé sur un emplacement est ignoré.
		{ Name = "ShelfSlot_%02d", From = 1, To = 10, Class = "Attachment" },
		{ Name = "GuardSpawn", Class = "Attachment" },
		{ Name = "SignPart" },
		-- Point d'accroche du panneau d'approche BB_StoreInfo, au-dessus de la vitrine (5.3, point 1 ;
		-- L-044, nom accepté par Clément le 2026-11-07). Facultatif : sans lui, StoreInfoController
		-- pose le panneau au-dessus de Window.
		{
			Name = "InfoPoint",
			Class = "Attachment",
			Optional = true,
			Note = "facultatif : sans lui, le panneau BB_StoreInfo se pose au-dessus de Window, L-044",
		},
		-- Point de pose du panneau planté StoreReqSign devant le magasin (L-108 point 5), dans Bounds
		-- chez Clément. Facultatif : sans lui, pas de panneau (StoreReqSignController). L-772 : son attribut facultatif
		-- Flat (booléen, Attributes.Flat) = true couche le panneau au sol devant la vitre, face du dessus en haut, haut du
		-- texte vers la vitre ; le LookVector du point pointe vers la rue ; BB_StoreInfo se cache pour ce magasin.
		{
			Name = "ReqSignPoint",
			Class = "Attachment",
			Optional = true,
			Silent = true, -- rien d'écrit s'il manque : les copies de sauvegarde de Clément (ServerStorage) n'en ont pas
			Note = "facultatif : sans lui, pas de panneau StoreReqSign devant ce magasin, L-108",
		},
		-- Vague 62 (a204, L-198 ; noms proposés à Clément) : le plafond qui explose quand un gros objet sort d'un colis
		-- (classe Large ou Colossal ; attribut CeilingBroken du serveur ; RevealController, Config/Reveal.Ceiling).
		-- Ceiling (pièce ou Model) est caché en local tant que le plafond est cassé ; les copies locales des Shard_NN de
		-- CeilingFractured (laissés invisibles dans la map, comme une vitre pré-fracturée) partent au marqueur Explode.
		-- Facultatifs, et rien d'écrit s'ils manquent (greybox : sa pièce Ceiling et des morceaux V0 du code).
		{
			Name = "Ceiling",
			Optional = true,
			Silent = true,
			Note = "facultatif : sans lui, rien ne casse au-dessus d'un gros objet, L-198",
		},
		{
			Name = "CeilingFractured",
			Class = "Model",
			Optional = true,
			Silent = true,
			Inside = {
				{ Name = "Shard_%02d", From = 1, To = 40, Min = 1, Optional = true, Note = "éclats du plafond, L-198" },
			},
			Note = "facultatif : sans lui, des morceaux V0 de la couleur de Ceiling, L-198",
		},
		{ Name = "Hazards", Class = "Folder", Optional = true, Silent = true, Note = "facultatif : pièges des zones 7 à 12, Config/StoreHazards" },
	},
}

-- Le tag désigne la parcelle. Le préfixe PLOT_ n'est pas utilisé pour la trouver :
-- il sert aussi aux morceaux de boutique par niveau (PLOT_Shop_L2, 10.3).
-- Enfants d'une plaque CollectPad_xx (voir plus bas, L-091 et L-107). Liste typée à part : ses
-- éléments n'ont pas tous les mêmes champs.
local COLLECT_PAD_INSIDE: { Part } = {
	{
		Name = "AmountGui",
		Class = "LayerCollector",
		Note = "BillboardGui depuis L-107 (SurfaceGui encore accepté)",
	},
	{ Name = "Amount", Class = "TextLabel" },
	{ Name = "CollectLabel", Class = "TextLabel", Silent = true },
	{ Name = "OfflineLabel", Class = "TextLabel", Silent = true },
	{
		Name = "BurstPoint",
		Class = "Attachment",
		Optional = true,
		Note = "facultatif : sans lui, pas de gerbe au ramassage, L-091",
	},
}

-- Vague 50 (a161, L-165 point 5) : enfants du grand socle RarestDisplay (plus bas), tous facultatifs.
local RAREST_DISPLAY_INSIDE: { Part } = {
	{ Name = "ItemPoint", Class = "Attachment", Optional = true, Note = "facultatif : sans lui, pas d'objet sur le socle, L-165" },
	{ Name = "LabelPoint", Class = "Attachment", Optional = true, Note = "facultatif : sans lui, le grand socle est ignoré, L-165" },
	-- Clément 14/12 (Features.ShopLikes, Config/ShopLikes) : like de la boutique. LikePrompt = Attachment ou BasePart (pas de
	-- classe imposée) où se pose l'invite « Like » ; LikeCount = TextLabel (BillboardGui ou SurfaceGui du socle) où le serveur
	-- écrit le nombre de likes.
	{ Name = "LikePrompt", Optional = true, Note = "facultatif (Attachment ou BasePart) : sans lui, l'invite « Like » se pose sur le socle" },
	{ Name = "LikeCount", Class = "TextLabel", Optional = true, Note = "facultatif : sans lui, le nombre de likes n'est pas affiché" },
}

local Plot: ModelSpec = {
	Key = "Plot",
	Label = "parcelles",
	Category = "Parcelles",
	Tag = "PlayerPlot",
	Class = "Model",
	Parts = {
		{ Name = "Window" },
		WINDOW_FRACTURED, -- même vitre que les magasins (WindowService commun, 9.3)
		{ Name = "Shutter" }, -- Partie 2, placé dès le MVP
		{ Name = "ShutterButton" }, -- Partie 2, placé dès le MVP
		-- a280 (L-294, Cantin le 2026-11-23) : 8 présentoirs au rez-de-chaussée, puis l'étage Floor_2 (Models.Floor2) ; _09 à
		-- _20 facultatifs le temps que Clément retire l'ancien gabarit.
		{ Name = "DisplaySlot_%02d", From = 1, To = 20, Min = 8, Note = "_09 à _20 : ancien gabarit, facultatifs depuis L-294" },
		-- L-086 (2026-11-08) : plus de coffre ni d'établis dans la boutique, le code ne lit plus ces noms
		-- (colis posés et ouverts sur les présentoirs). Facultatifs et muets en attendant que Clément les
		-- retire du modèle et des 6 boutiques du hub (L-086, point 4).
		{ Name = "VaultSlot_%02d", From = 1, To = 3, Silent = true },
		{ Name = "UnboxBench_%02d", From = 1, To = 4, Silent = true },
		{ Name = "TrapSlot_%02d", From = 1, To = 4 }, -- Partie 2
		-- L-082 point 4, L-091 points 4 et 5 (2026-11-10) : plus de tapis de caisse global CashPad (retiré
		-- du contrat et du code ; la pièce invisible laissée dans les boutiques n'est plus lue). L'argent
		-- se ramasse sur la plaque de chaque présentoir, CollectPad_xx (même numéro que DisplaySlot_xx).
		-- CollectPad_01 à _04 obligatoires (Rayon_01, toujours dans la boutique) ; _05 à _20 sont dans
		-- Assets/Plots/PLOT_Shop_Rayons et n'arrivent dans la parcelle qu'avec leur rayon (RayonService).
		-- Dedans : AmountGui et Amount (TextLabel), où le code écrit le montant ; BurstPoint
		-- (Attachment avec les ParticleEmitter de la gerbe) facultatif, l'effet seul en dépend.
		-- L-107 point 1 (2026-11-12) : AmountGui passe de SurfaceGui à BillboardGui (texte qui flotte
		-- au-dessus de la plaque). Pendant la pose de Clément, les deux sont acceptés (LayerCollector :
		-- le code ne lit que Enabled et Amount). Dans AmountGui, CollectLabel (« Collect », fixe) et
		-- OfflineLabel (caché, le code n'y écrit rien : les gains hors ligne ne passent pas par les
		-- plaques) : absents, rien n'est écrit (Silent) ; présents, leur classe est contrôlée.
		{
			Name = "CollectPad_%02d",
			From = 1,
			To = 20,
			Min = 4,
			Class = "BasePart",
			Note = "plaques de ramassage, _05 à _20 posées avec leur rayon, L-091",
			Inside = COLLECT_PAD_INSIDE,
		},
		{ Name = "DepositZone", Class = "BasePart" },
		{ Name = "Treadmill", Tag = "Treadmill" },
		-- Rééquilibrage v2 (Cantin, 2026-11-14) : plus de banc. Vague 56 (a181, L-168) : Clément l'a retiré des
		-- parcelles (L-149), l'enfant Bench sort du contrat.
		-- Le code écrit « <Pseudo>'s Shop » dans OwnerName (L-019, validé le 2026-11-07 ; en
		-- anglais depuis L-036).
		-- L-858 (Clément, 13/12) : la plaque est retirée des boutiques (le nom est dans BB_ShopInfo) ; facultative, le code
		-- (Features.PlotSignRemoved) ne la lit plus une fois l'interrupteur allumé.
		{
			Name = "NameSign",
			Optional = true,
			Note = "facultative depuis L-858 : le nom est dans BB_ShopInfo",
			Inside = { { Name = "OwnerName", Class = "TextLabel" } },
		},
		-- Point d'apparition du propriétaire, axe −Z tourné vers l'allée (L-019).
		{ Name = "SpawnPoint", Class = "Attachment" },
		{ Name = "Bounds", Class = "BasePart" },
		-- Vague 50 (a161, L-165 point 5) : grand socle de l'objet le plus rare, devant la boutique (remplace
		-- RarestPedestal). Facultatif : sans lui, l'ancien socle (VfxController).
		{
			Name = "RarestDisplay",
			Optional = true,
			Note = "facultatif : grand socle de l'objet le plus rare ; sans lui, RarestPedestal comme avant, L-165",
			Inside = RAREST_DISPLAY_INSIDE,
		},
		-- Clément (14/12, Features.ShopLockFloorButton) : bouton au sol du verrou. Le propriétaire qui le touche verrouille sa
		-- boutique (SkillTreeService, comme l'invite « Lock »). Timer (BillboardGui ou SurfaceGui) et son TextLabel Label :
		-- le code y écrit le temps du verrou ou de la recharge, puis remet le texte posé par Clément (ShopLockController).
		{
			Name = "LockButton",
			Class = "BasePart",
			Optional = true,
			Note = "facultatif : bouton au sol du verrou ; sans lui, l'invite « Lock » seule",
			Inside = {
				{
					Name = "Timer",
					Class = "LayerCollector",
					Optional = true,
					Note = "facultatif : BillboardGui ou SurfaceGui du temps restant",
					Inside = { { Name = "Label", Class = "TextLabel", Optional = true, Note = "texte du temps restant" } },
				},
				{ Name = "OutOfOrder", Class = "LayerCollector", Optional = true, Note = "facultatif : panneau du verrou en panne, L-1043" },
			} :: { Part },
		},
		{ Name = "AlarmLight_%02d", From = 1, To = 6, Class = "Attachment", Silent = true }, -- L-1043 : gyrophares
		{ Name = "RepairWorker_%02d", From = 1, To = 2, Class = "Attachment", Silent = true }, -- L-1043 : ouvriers
	},
}

local Treadmill: ModelSpec = {
	Key = "Treadmill",
	Label = "tapis de course",
	Category = "Parcelles",
	Tag = "Treadmill",
	Prefix = "PLOT_Treadmill_", -- L-1016 : les modèles d'Assets/Plots aussi (MachineVariantService), pas seulement celui des parcelles
	Parts = {
		{ Name = "UsePoint", Class = "Attachment" },
		{ Name = "Belt" },
		{
			Name = "UpgradePoint",
			Class = "Attachment",
			Optional = true,
			Note = "facultatif : sans lui, le panneau d'amélioration se pose au-dessus du tapis",
		},
	},
}

-- Noms de modèles des objets du catalogue v2, et anciens noms du catalogue v1 (Config/Items).
local itemNames: { [string]: boolean } = {}
for _, item in Items.List do
	itemNames[item.Asset] = true
end
local itemRenamed: { [string]: string } = {}
for old, new in Items.RenamedV1 do
	itemRenamed[`ITM_{old}`] = `ITM_{new}`
end
local itemRetired: { [string]: boolean } = {}
for old in Items.RetiredV1 do
	itemRetired[`ITM_{old}`] = true
end

local Item: ModelSpec = {
	Key = "Item",
	Label = "objets exposés",
	Category = "Objets",
	Prefix = "ITM_",
	Class = "Model",
	PrimaryPart = "Root",
	Attributes = { "ItemId" }, -- = nom du modèle sans ITM_ (10.3)
	Parts = {},
	-- Les 83 objets du catalogue v2 (liaisons L-045 et L-055) : 13 en zone 1, 16 en zone 2, 14 en
	-- zone 3, 15 en zone 4, 12 en zones 5 et 6, 1 Secret.
	ExpectedCount = #Items.List,
	Known = itemNames,
	Renamed = itemRenamed, -- Z4_Montre, Z5_Vase
	Retired = itemRetired, -- les 6 objets retirés du catalogue v1
	-- a429 (L-339) : les modèles de l'autre catalogue (v2 quand la v3 est allumée, et inversement), encore rangés dans
	-- Assets/Items : ni comptés dans ExpectedCount ni signalés « pas au catalogue ».
	Tolerated = Items.OtherAssets,
	-- Animation idle (L-045, proposition de Clément validée par Ironix le 2026-11-07 ; Wave_ : L-055),
	-- jouée côté client par ItemIdleController, aucun script dans le modèle :
	--   - attribut Idle du modèle (Contract/Attributes : Spin, Bob, SpinBob) ;
	--   - pièces Spin_<Nom> (BasePart ou Model) : rotation sans fin autour de l'axe Y de leur pivot
	--     (GetPivot, PivotOffset compris : Clément y règle l'axe, vertical pour l'anneau de la
	--     Figurine holographique, avant-arrière pour les ventilateurs du PC gamer) ;
	--   - pièces Wave_<Nom> (BasePart ou Model) : va-et-vient autour de l'axe Y de leur pivot, de part
	--     et d'autre de la pose de départ (patte du Chat porte-bonheur doré : Wave_Paw et
	--     Wave_PawPads, même pivot, à l'épaule). Toutes les pièces Wave_ d'un objet ont le même angle ;
	-- avec ou sans Idle. Une pièce rangée dans une autre bouge avec elle. Root n'est jamais une pièce
	-- Spin_ ou Wave_ ni dans l'une d'elles (le pivot du modèle bougerait).
	SpinPrefix = "Spin_",
	WavePrefix = "Wave_",
}

local Box: ModelSpec = {
	Key = "Box",
	Label = "colis",
	Category = "Objets",
	Prefix = "BOX_",
	Parts = {
		{ Name = "CarryAttachment", Class = "Attachment" },
		{ Name = "Lid" },
		{ Name = "Tint", Class = "BasePart" },
		-- Où s'accroche l'étiquette du colis (L-023, livré par Clément le 2026-11-07, L-031).
		{ Name = "LabelPoint", Class = "Attachment" },
		-- Contour du colis (L-031 ; #040435 depuis le 24/11, L-344) : ShelfBoxController le retrouve par ce nom et
		-- n'en garde que Config/ShelfBoxes.MaxOutlines actifs à la fois. a446 : avec les contours « façon BD »
		-- (Config/Outlines.Enabled), OutlineController le retire côté client et pose FX_Outline (Models.Outline).
		{ Name = "OutlineHighlight", Class = "Highlight" },
		-- L-758 (livrés par Clément dans les colis de zone BOX_Z<n>_<Rareté>, 11/12), facultatifs : Lid d'un seul tenant (pas de
		-- FlapL ni FlapR : ShelfOpen/Logic.lidPlan l'ouvre alors comme un tout, mode Lid), Body (PrimaryPart), Inside, Lid/Ribbon.
		{ Name = "Body", Optional = true, Note = "colis de zone : PrimaryPart (L-758)" },
		{ Name = "Inside", Optional = true, Note = "colis de zone : l'intérieur sous le couvercle (L-758)" },
		{ Name = "Ribbon", Optional = true, Silent = true, Note = "colis de zone : ruban du couvercle, ancien Lid/Tint (L-758) ; L-772 : rien d'écrit s'il manque, 5 colis seulement l'ont" },
	},
	-- L-758 (BOX-001) : les 20 colis par zone BOX_Z<n>_<Rareté> (Shared/BoxModel), facultatifs : orange s'il en manque, le
	-- code retombe sur BOX_<Rareté>. Contrôlés comme les autres BOX_ (même préfixe).
	-- Vague 76 (Cantin et Clément, 19/11) : plus de types de colis au contrat. Les colis par rareté (BOX_<Rareté>,
	-- L-049, L-097 point 3, a79) sont pris en premier par le code ; les anciens BOX_Standard, BOX_Premium et BOX_Luxe
	-- (MOD-013) restent des replis facultatifs (rayons : selon le temps de prise du colis ; camion, tour de la
	-- fortune, colis offerts, qui gardent leur type). Tous contrôlés par le préfixe quand ils sont là.
	Expected = BoxModel.Names(),
}

local Tool: ModelSpec = {
	Key = "Tool",
	Label = "outils",
	Category = "Objets",
	Prefix = "TOOL_",
	ExceptPrefix = "TOOL_Unbox_", -- outils de l'ouverture du colis (UnboxTool, plus bas) : ni HitPoint, ni icône
	Parts = {
		{ Name = "Handle", Class = "MeshPart" },
		{ Name = "HitPoint", Class = "Attachment" },
	},
}

local Accessory: ModelSpec = {
	Key = "Accessory",
	Label = "accessoires de vigile",
	Category = "Objets",
	Prefix = "ACC_",
	Class = "Accessory",
	BodyAttachment = true,
	Parts = {
		{ Name = "Handle", Class = "BasePart" },
	},
}

-- Camion de l'événement (liaison L-049, livré par Clément le 2026-11-07, noms à valider) : rangé dans
-- ReplicatedStorage/Assets (Events). TruckEventService en pose une copie dans le couloir, qu'il
-- renomme EventTruck. Le camion intact, ce sont les pièces de Pieces assemblées : à l'explosion, ce
-- sont elles qui partent depuis BlastPoint ; Root (invisible) reste sur place.
-- Camion de base et un par rareté (a79, L-097 point 3) : TruckEventService prend celui de la rareté la
-- plus haute du chargement, sinon ENV_Event_Truck. Contrôlés quand ils sont là, pas attendus.
-- ENV_Event_Truck_Divine : lu depuis l'ajout de la rareté Divine (L-106 point 1).
local TRUCK_NAMES = {
	"ENV_Event_Truck",
	"ENV_Event_Truck_Common",
	"ENV_Event_Truck_Uncommon",
	"ENV_Event_Truck_Rare",
	"ENV_Event_Truck_Epic",
	"ENV_Event_Truck_Legendary",
	"ENV_Event_Truck_Mythic",
	"ENV_Event_Truck_Secret",
	"ENV_Event_Truck_Divine",
}
local Truck: ModelSpec = {
	Key = "Truck",
	Label = "modèles du camion de l'événement",
	Category = "Événements",
	Names = TRUCK_NAMES,
	Class = "Model",
	PrimaryPart = "Root", -- pivot en bas au centre (10.1), long dans l'axe Z
	Parts = {
		{ Name = "Root", Class = "BasePart", Invisible = true, Note = "elle reste en place quand les pièces partent" },
		{
			Name = "Pieces",
			Class = "Model",
			Inside = { { Name = "Piece_%02d", From = 1, To = 20, Note = "Model ou pièce, la version en pièces" } },
		},
		-- Attachments (dans Root chez Clément) : d'où sortent les 12 colis, centre de l'explosion,
		-- point de la barre de vie.
		{ Name = "BoxSpawn_%02d", From = 1, To = 12, Class = "Attachment" },
		{ Name = "BlastPoint", Class = "Attachment" },
		{ Name = "HealthBarPoint", Class = "Attachment" },
		{ Name = "OutlineHighlight", Class = "Highlight" },
	},
	Expected = { "ENV_Event_Truck" }, -- les camions par rareté sont facultatifs (repli sur celui-ci)
}

-- Traînée des colis du camion qui volent (L-049) : TruckController copie le Trail et ses deux
-- Attachments sur chaque colis, le temps du vol.
local BoxTrail: ModelSpec = {
	Key = "BoxTrail",
	Label = "traînées des colis du camion",
	Category = "Événements",
	Names = { "FX_BoxTrail" },
	Parts = {
		{ Name = "Trail", Class = "Trail" },
		{ Name = "TrailTop", Class = "Attachment" },
		{ Name = "TrailBottom", Class = "Attachment" },
	},
	Expected = { "FX_BoxTrail" },
}

-- Arches de zone (tag ZoneGate, attribut Zone ; liaison L-071, point 9, a42) : point d'accroche
-- facultatif du panneau BB_ZoneGate, comme celui des magasins. Sans lui, ZoneGateController pose le
-- panneau au-dessus de SignPart (le bandeau des arches du greybox).
-- Depuis L-110 (2026-11-12) : BB_ZoneGate est retiré, plus rien ne s'accroche à InfoPoint ; il reste facultatif.
local ZoneGate: ModelSpec = {
	Key = "ZoneGate",
	Label = "arches de zone",
	Category = "Magasins PNJ",
	Tag = "ZoneGate",
	Parts = {
		{
			Name = "InfoPoint",
			Class = "Attachment",
			Optional = true,
			Note = "facultatif : sans lui, le panneau BB_ZoneGate se pose au-dessus de SignPart, L-071",
		},
	},
}

local Models = {}

Models.Store = Store
Models.Plot = Plot
Models.Treadmill = Treadmill
Models.Item = Item
Models.Box = Box
Models.Tool = Tool
Models.Accessory = Accessory
Models.Truck = Truck
Models.BoxTrail = BoxTrail
Models.ZoneGate = ZoneGate

-- Ordre du rapport.
Models.List = { Store, Plot, Treadmill, Item, Box, Tool, Accessory, Truck, BoxTrail, ZoneGate } :: { ModelSpec }

-- Comptoirs des boutiques d'achat du hub (tags WeaponShop, AuraShop, RobuxShop, 2.1 et 5.9) et leur
-- plaque ShopPad (nom proposé par Clément le 2026-11-08, L-071) : une pièce sous et devant le stand ;
-- marcher dessus ouvre l'écran du comptoir (ShopPadController). Facultative : sans elle, l'invite
-- « Shop » du comptoir ouvre l'écran comme avant. Le reste du comptoir (vendeur, décor) est libre.
local SHOP_PAD: Part = {
	Name = "ShopPad",
	Class = "BasePart",
	Optional = true,
	Note = "facultative : marcher dessus ouvre l'écran du comptoir ; sans elle, seule l'invite « Shop » l'ouvre, L-071",
}
local WeaponShopCounter: ModelSpec = {
	Key = "WeaponShopCounter",
	Label = "comptoirs de la boutique d'armes",
	Category = "Boutiques d'achat",
	Tag = "WeaponShop",
	Parts = { SHOP_PAD },
	WarnWhenEmpty = true,
}
local AuraShopCounter: ModelSpec = {
	Key = "AuraShopCounter",
	Label = "comptoirs de la boutique d'auras",
	Category = "Boutiques d'achat",
	Tag = "AuraShop",
	Parts = { SHOP_PAD },
	WarnWhenEmpty = true,
}
local RobuxShopCounter: ModelSpec = {
	Key = "RobuxShopCounter",
	Label = "comptoirs de la boutique Robux",
	Category = "Boutiques d'achat",
	Tag = "RobuxShop",
	Parts = { SHOP_PAD },
	WarnWhenEmpty = true,
}
Models.WeaponShopCounter = WeaponShopCounter
Models.AuraShopCounter = AuraShopCounter
Models.RobuxShopCounter = RobuxShopCounter
for _, spec in { WeaponShopCounter, AuraShopCounter, RobuxShopCounter } do
	table.insert(Models.List, spec) -- à la fin du rapport
end

-- Stand du receleur (vague 29, DEV-034 ; L-106 point 4, L-107 point 2 ; relevé de Studio du 2026-11-12) :
-- ENV_Hub_PawnStall, taggé PawnShop. Sa plaque ShopPad ouvre UI_PawnShop (ShopPadController, PawnShopController ;
-- le serveur mesure la distance du joueur à cette plaque, PawnShopService) ; la bulle BB_PawnTalk se pose sur la
-- Head du vendeur Vendor_Pawn. Pas d'invite de repli ici : la plaque est obligatoire.
local PawnShopStall: ModelSpec = {
	Key = "PawnShopStall",
	Label = "stands du receleur",
	Category = "Boutiques d'achat",
	Tag = "PawnShop",
	Parts = {
		{
			Name = "ShopPad",
			Class = "BasePart",
			Note = "marcher dessus ouvre le dialogue du receleur (UI_PawnShop)",
		},
		{
			Name = "Vendor_Pawn",
			Inside = { { Name = "Head", Class = "BasePart", Note = "la bulle BB_PawnTalk s'y pose" } },
		},
	},
}
Models.PawnShopStall = PawnShopStall
table.insert(Models.List, PawnShopStall) -- à la fin du rapport
-- Panneau planté devant chaque magasin PNJ (L-108 point 5), modèle de Clément dans
-- ReplicatedStorage/Assets/UI, copié sur chaque ReqSignPoint par StoreReqSignController. Facultatif :
-- absent, une ligne « pas encore livré » ; ses textes manquants sont ignorés par le code.
local StoreReqSign: ModelSpec = {
	Key = "StoreReqSign",
	Label = "panneaux des exigences des magasins (StoreReqSign)",
	Category = "Magasins PNJ",
	Names = { "StoreReqSign" },
	Class = "Model",
	PrimaryPart = "Foot", -- même pied et même pivot qu'UpgradeSign (L-108)
	Parts = {
		{ Name = "Foot", Class = "BasePart" },
		{ Name = "Board", Class = "BasePart" },
		{ Name = "SignGui", Class = "SurfaceGui" },
		{ Name = "StoreName", Class = "TextLabel", Optional = true },
		{ Name = "SpeedReq", Class = "TextLabel", Optional = true },
		{ Name = "StrengthReq", Class = "TextLabel", Optional = true },
	},
}
Models.StoreReqSign = StoreReqSign
-- Avant les comptoirs du hub, qui restent à la fin du rapport.
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, StoreReqSign)

-- Témoins et police (vague 30, liaison L-111 ; relevé de Studio du 2026-11-12, agents/wave30-studio.md).
-- Témoins NPC_Witness_Z<n>_0<k>, posés dans la map (Map/Zone_<n>/Witnesses) : WitnessService les anime sur
-- place (balade, Look, CallPolice). Leurs animations sont contrôlées à part (Contract/Animations.Witness).
-- L'attribut WatchedStore (nom du magasin regardé) n'est pas exigé ici : s'il manque ou s'il est faux,
-- WitnessService l'écrit en orange au démarrage et le témoin se balade seulement.
local WitnessNpc: ModelSpec = {
	Key = "Witness",
	Label = "témoins",
	Category = "Magasins PNJ",
	Prefix = "NPC_Witness",
	Class = "Model",
	Parts = {
		{ Name = "HumanoidRootPart", Class = "BasePart", Note = "non ancré : le code le fait marcher" },
		{
			Name = "WitnessHead",
			Class = "Attachment",
			Optional = true,
			Note = "facultatif : sans lui, la bulle BB_Witness se pose au-dessus de la Head, L-111",
		},
		{
			Name = "FlashPoint",
			Class = "Attachment",
			Optional = true,
			Note = "facultatif : dans le Handle de ACC_Temoin_Telephone ; le flash des photos en part (sans lui, 0,4 stud devant le Handle), L-172",
		},
	},
}
-- Policier appelé par les témoins : ReplicatedStorage/Assets/Guards/NPC_Police, copié en jeu par
-- GuardService (StartDriverChase). Mêmes animations que les vigiles (Contract/Animations.Guard).
local Police: ModelSpec = {
	Key = "Police",
	Label = "policiers",
	Category = "Magasins PNJ",
	Names = { "NPC_Police" },
	Class = "Model",
	Parts = {
		{ Name = "HumanoidRootPart", Class = "BasePart" },
	},
	Expected = { "NPC_Police" },
}
-- Circuit de balade des témoins d'une zone (Map/Zone_<n>/WitnessPaths) : des Attachments au sol,
-- WitnessPath_01, _02… (28 en zone 1), suivis dans l'ordre des numéros, en boucle. Deux au moins ; sans
-- circuit, les témoins restent sur place.
local WitnessPaths: ModelSpec = {
	Key = "WitnessPaths",
	Label = "circuits de balade des témoins",
	Category = "Magasins PNJ",
	Names = { "WitnessPaths" },
	Parts = {
		{
			Name = "WitnessPath_%02d",
			From = 1,
			To = 60,
			Min = 2,
			Class = "Attachment",
			Note = "points du circuit, au sol, dans l'ordre de la balade, L-111",
		},
	},
	Expected = { "WitnessPaths" },
}
Models.Witness = WitnessNpc
Models.Police = Police
Models.WitnessPaths = WitnessPaths
for _, spec in { WitnessNpc, Police, WitnessPaths } do
	-- Avant les comptoirs du hub, qui restent à la fin du rapport.
	table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, spec)
end

-- Design des mutations (vague 34, L-127 point 5, a119), joué par MutationFxController (client).
-- Styles du texte : ReplicatedStorage/Assets/UI/MutationStyles/<Id> (Folder ; Id = un effet de Config/Mutations, ou
-- « Size » pour une taille seule) : TagGradient (étiquette MutationTag de l'inventaire), TextGradient (ligne Mutation
-- de BB_Item), attributs LabelColor, StrokeColor, Motion (None, Shine, Pulse, Glitch, Scan, Spin), MotionPeriod.
local MUTATION_STYLE_IDS = { "Shiny", "Gold", "Neon", "Diamond", "Glitch", "Hacked", "Rainbow", "Size" }
local mutationStyleParts: { Part } = {}
for _, id in MUTATION_STYLE_IDS do
	table.insert(mutationStyleParts, {
		Name = id,
		Class = "Folder",
		Optional = true,
		Note = "sans lui, le texte de cette mutation garde son style, L-127",
		Inside = {
			{ Name = "TagGradient", Class = "UIGradient" },
			{ Name = "TextGradient", Class = "UIGradient" },
		},
	})
end
local MutationStyles: ModelSpec = {
	Key = "MutationStyles",
	Label = "styles du texte des mutations",
	Category = "Objets",
	Names = { "MutationStyles" },
	Class = "Folder",
	Parts = mutationStyleParts,
	Expected = { "MutationStyles" },
}
-- Effets des mutations sur les objets : ReplicatedStorage/Assets/FX/Mutations/FX_Mutation_<Id> (Folder ; attributs
-- ColorMode, TintColor, ShadeMin, Material, Reflectance, Motion, MotionPeriod, EmitterBoxScale, LightBrightness,
-- LightRange, GlitchJump, GlitchSpread ; enfants Emitters, Ghosts, Extras facultatifs). Un FX absent : l'objet reste
-- normal (avertissement unique du client).
local mutationFxNames: { string } = {}
for _, id in { "Shiny", "Gold", "Neon", "Diamond", "Glitch", "Hacked", "Rainbow" } do
	table.insert(mutationFxNames, "FX_Mutation_" .. id)
end
local MutationFxSpec: ModelSpec = {
	Key = "MutationFx",
	Label = "effets des mutations sur les objets",
	Category = "Objets",
	Names = mutationFxNames,
	Class = "Folder",
	Parts = {
		{ Name = "Emitters", Class = "Folder", Note = "particules (vide permis), L-127" },
		-- Facultatifs selon l'effet : absents, rien n'est écrit (Silent) ; présents, contrôlés.
		{ Name = "Ghosts", Class = "Folder", Silent = true, Note = "doubles Ghost_NN et coques Glow_NN, L-127" },
		{ Name = "Extras", Class = "Folder", Silent = true, Note = "RainbowArc, L-127" },
	},
	Expected = mutationFxNames,
}
Models.MutationStyles = MutationStyles
Models.MutationFx = MutationFxSpec
for _, spec in { MutationStyles, MutationFxSpec } do
	-- Avant les comptoirs du hub, qui restent à la fin du rapport.
	table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, spec)
end

-- Vitrine de l'événement de la Fortune Tower (L-108 point 8, vague 37, a123 ; noms proposés à Clément, pas
-- encore validés) : rangée dans ReplicatedStorage/Assets (Events), pivot en bas au centre, face avant vers
-- la rue. FortuneTowerService en pose une copie en zone 6, qu'il renomme FortuneVault. Pas encore livrée :
-- « pas encore livré » (vague 42) ; livrée, chaque élément absent est un avertissement (orange), jamais un
-- problème : le code a un repli pour chacun.
local FortuneVault: ModelSpec = {
	Key = "FortuneVault",
	Label = "vitrines de l'événement de la Fortune Tower",
	Category = "Événements",
	Names = { "ENV_Event_FortuneVault" },
	Class = "Model",
	Parts = {
		{
			Name = "Window",
			Class = "BasePart",
			Optional = true,
			Note = "facultative : la vitre géante, cachée à la casse ; sans elle, rien n'est caché, L-108",
		},
		{
			Name = "HealthBarPoint",
			Class = "Attachment",
			Optional = true,
			Note = "facultatif : point de la barre de PV ; sans lui, la barre se pose sur Window, L-108",
		},
		{
			Name = "OutlineHighlight",
			Class = "Highlight",
			Optional = true,
			Note = "facultatif : contour éteint à la casse, L-108",
		},
		-- Vague 42 (L-145 (c) et (d), 2026-11-14 : on entre dans le coffre) : points du butin (LootCount colis de Config/FortuneTower : 6 depuis a286 ; 07 et 08 restent permis, inutilisés), à
		-- l'intérieur, chacun posé sur le sol du coffre sous lui ; Attachment ou pièce. Facultatifs (orange) :
		-- sans eux, une rangée devant la face avant. InBounds : un point hors de la boîte du modèle = orange.
		{
			Name = "LootSpawn_%02d",
			From = 1,
			To = 8,
			Optional = true,
			InBounds = true,
			Note = "facultatifs : points du butin dans le coffre, Attachment ou pièce ; sans eux, une rangée devant, L-145",
		},
		-- L-796 point 7 (Clément, 13/12 ; posés dans le DEV v2403) : le coffre qui se casse en entier (FortuneVaultBreak).
		{
			Name = "WindowFractured",
			Class = "Model",
			Optional = true,
			Note = "facultatif : éclats du coffre ; sans lui, la porte se cache sans se briser, L-796",
			Inside = {
				{
					Name = "Shard_%02d",
					From = 1,
					To = 40,
					Optional = true,
					Note = "facultatifs : éclats du coffre qui se casse, L-796",
				},
			},
		},
		{
			Name = "BreaksAway",
			Class = "Folder",
			Optional = true,
			Note = "facultatif : murs, plafond et portes cachés à la casse ; sans lui, ils restent debout, L-796",
		},
	},
	-- Vague 42 (L-145 (d)) : Clément le livre ; pas encore livré, une ligne « pas encore livré » (jamais un
	-- problème) : le code a un repli (bloc V0 en Studio, rien en jeu publié).
	Expected = { "ENV_Event_FortuneVault" },
}
Models.FortuneVault = FortuneVault
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, FortuneVault)

-- Panneaux de classement du hub (vague 50, a161, L-165 point 4 ; noms proposés par Clément, pas encore livrés) :
-- ENV_Hub_Leaderboard, deux copies taggées Leaderboard, attribut texte Stat = Income ou Speed. LeaderboardService
-- écrit Title et clone List.Template (Rank, Avatar, PlayerName, Value). Tout est facultatif (orange).
local LeaderboardBoard: ModelSpec = {
	Key = "Leaderboard",
	Label = "panneaux de classement du hub",
	Category = "Hub",
	Tag = "Leaderboard",
	Parts = {
		{
			Name = "Board",
			Class = "SurfaceGui",
			Optional = true,
			Note = "facultatif : sans lui, le panneau reste vide, L-165",
			Inside = {
				{ Name = "Title", Class = "TextLabel", Optional = true },
				{ Name = "List", Class = "GuiObject", Optional = true, Note = "facultatif : sans lui, aucune ligne" },
				{
					Name = "Template",
					Class = "GuiObject",
					Optional = true,
					Note = "facultatif : List.Template invisible, cloné par ligne, L-165",
					Inside = {
						{ Name = "Rank", Class = "TextLabel", Optional = true },
						{ Name = "Avatar", Class = "ImageLabel", Optional = true },
						{ Name = "PlayerName", Class = "TextLabel", Optional = true },
						{ Name = "Value", Class = "TextLabel", Optional = true },
					},
				},
			},
		},
	},
	WarnWhenEmpty = true,
}
Models.Leaderboard = LeaderboardBoard
-- Avant les comptoirs du hub, qui restent à la fin du rapport.
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, LeaderboardBoard)
-- Hub façon « Steal a … » (L-165 points 1 et 2, vague 50, a160 ; noms proposés par Clément, V0) : cadeau
-- gratuit et noob « invite un ami ». Tout est facultatif (orange) : le code ne fait rien sans eux. Pas encore
-- livrés : « pas encore livré », jamais un problème.
local HubFreeGift: ModelSpec = {
	Key = "HubFreeGift",
	Label = "cadeaux gratuits du hub",
	Category = "Hub",
	Names = { "ENV_Hub_FreeGift" },
	Class = "Model",
	Parts = {
		{ Name = "Gift", Optional = true, Note = "facultatif : le cadeau qui flotte et tourne (Model ou pièce), L-165" },
		{
			Name = "Zone",
			Class = "BasePart",
			Tag = "RewardsZone",
			Optional = true,
			Note = "facultative : pièce invisible sans collision ; y entrer ouvre UI_Rewards, L-165",
		},
	},
	Expected = { "ENV_Hub_FreeGift" },
}
local HubInviteNoob: ModelSpec = {
	Key = "HubInviteNoob",
	Label = "noobs « invite un ami » du hub",
	Category = "Hub",
	Names = { "ENV_Hub_InviteNoob" },
	Class = "Model",
	Parts = {
		{
			Name = "Noob",
			Class = "Model",
			Optional = true,
			Note = "facultatif : rig R15 avec Animations/Idle et Wave (Contract/Animations.Vendor), L-165",
		},
		{
			Name = "Zone",
			Class = "BasePart",
			Tag = "InviteZone",
			Optional = true,
			Note = "facultative : pièce invisible sans collision ; y entrer ouvre l'invitation de Roblox, L-165",
		},
	},
	Expected = { "ENV_Hub_InviteNoob" },
}
Models.HubFreeGift = HubFreeGift
Models.HubInviteNoob = HubInviteNoob
-- Cantin (11/12, Features.FeedbackBox) : boîte aux lettres du hub (FeedbackController pose le prompt « Send feedback » sur
-- l'objet taggé FeedbackBox, Model ou pièce). Tout est facultatif : sans elle, repli du code en DEV seulement.
local HubMailbox: ModelSpec = {
	Key = "HubMailbox",
	Label = "boîte aux lettres du hub",
	Category = "Hub",
	Tag = "FeedbackBox",
	Parts = {},
	Expected = { "ENV_Hub_Mailbox" },
}
Models.HubMailbox = HubMailbox
for _, spec in { HubFreeGift, HubInviteNoob, HubMailbox } do
	table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, spec)
end
-- Vague 80 (a266, L-165 point 3) : roue de la fortune du hub, posée par Clément le 2026-11-14. Tout est facultatif :
-- WheelController ne lit que la zone (UI_Wheel tourne à l'écran) ; la roue 3D (Wheel) n'est pas encore animée par le code.
local HubWheel: ModelSpec = {
	Key = "HubWheel",
	Label = "roue de la fortune du hub",
	Category = "Hub",
	Names = { "ENV_Hub_Wheel" },
	Class = "Model",
	Parts = {
		{ Name = "Wheel", Class = "Model", Optional = true, Note = "facultative : la roue 3D, pivot au centre, tourne autour du Z local, L-165" },
		{
			Name = "Zone",
			Class = "BasePart",
			Tag = "WheelZone",
			Optional = true,
			Note = "facultative : pièce invisible sans collision ; y entrer ouvre UI_Wheel, L-165",
		},
	},
	Expected = { "ENV_Hub_Wheel" },
}
Models.HubWheel = HubWheel
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, HubWheel)

-- Flash des photos du témoin (Clément, L-172, posé et validé le 2026-11-15) : ReplicatedStorage/Assets/FX/
-- FX_Witness_Flash : son Attachment Flash (PointLight Light, ParticleEmitter Glare, Glint, Specks à Rate 0 avec leur
-- attribut EmitCount ; attributs LightTime et Duration du modèle). WitnessController copie les enfants de Flash dans
-- le FlashPoint du téléphone de chaque témoin ; la Part Root ne sert pas au code. Absent : pas de flash.
local WitnessFlash: ModelSpec = {
	Key = "WitnessFlash",
	Label = "flash des photos des témoins",
	Category = "Magasins PNJ",
	Names = { "FX_Witness_Flash" },
	Class = "Model",
	Parts = {
		{
			Name = "Flash",
			Class = "Attachment",
			Note = "ses enfants sont copiés dans le FlashPoint du téléphone de chaque témoin, L-172",
		},
	},
}
Models.WitnessFlash = WitnessFlash
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, WitnessFlash)

-- L-1007 : seuls les Attachment enfants directs de Root sont copiés (CovetedFxController : attributs SurEtiquette et Hauteur, ou
-- CoteObjet et HauteurObjet) ; attributs du modèle pour le texte : TexteHaut, TexteMilieu, TexteBas, TexteContour, Grandeur.
local CovetedFx: ModelSpec = {
	Key = "CovetedFx",
	Label = "effets des objets convoités (FX_Coveted)", -- L-1007
	Category = "Objets",
	Names = { "FX_Coveted_1", "FX_Coveted_2", "FX_Coveted_3" },
	Class = "Model",
	Parts = {
		{ Name = "Root", Class = "BasePart", Optional = true, Note = "sans elle, le feu de ce palier n'est pas montré, L-1007" },
	},
}
Models.CovetedFx = CovetedFx
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, CovetedFx)

-- L-1054 : ReplicatedStorage/Assets/FX/AurasObjets/FX_AuraObjet_<ItemId>, facultatif (ObjectAuraController, Config/ObjectAuras). PrimaryPart
-- Root, pivot en bas au centre, attribut HauteurObjet. Le code bouge les pièces à attribut Orbite, Oeil_…, Signe<n>…, la Gerbe et les
-- lumières LumiereOeil et LumiereFeu ; les autres suivent l'objet.
local ObjectAuraFx: ModelSpec = {
	Key = "ObjectAuraFx",
	Label = "auras propres à un objet (FX_AuraObjet)",
	Category = "Objets",
	Names = { "FX_AuraObjet_Z11_Grimoire", "FX_AuraObjet_Z11_Graal" },
	Class = "Model",
	Parts = {
		{ Name = "Root", Class = "BasePart", Optional = true, Note = "sans elle (PrimaryPart), l'aura n'est pas montrée, L-1054" },
	},
}
Models.ObjectAuraFx = ObjectAuraFx
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, ObjectAuraFx)

-- L-993, L-1016 (23/12) : effet de coup propre à une arme, ReplicatedStorage/Assets/FX/FX_Hit_<ToolId> (Id de Config/Tools),
-- lu par WeaponFx/WeaponHitFx. Facultatif : sans lui, l'arme garde l'effet commun, et rien n'est écrit.
local WeaponHitFx: ModelSpec = {
	Key = "WeaponHitFx",
	Label = "effets de coup des armes (FX_Hit_)",
	Category = "Objets",
	Prefix = "FX_Hit_",
	Class = "Model",
	Parts = {},
}
Models.WeaponHitFx = WeaponHitFx
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, WeaponHitFx)

-- L-1043 (Clément, 24/12) : Bat Bat, l'arme de la 3e nuit (Config/Tools.NightWeapon), en plus de ce que tout TOOL_ doit avoir.
local NightWeapon: ModelSpec = {
	Key = "NightWeapon",
	Label = "arme de la 3e nuit",
	Category = "Objets",
	Names = { "TOOL_BatBat" },
	Parts = {
		{ Name = "OeilOuvert", Class = "BasePart", Optional = true, Note = "sans lui, l'œil ne s'ouvre pas à l'impact, L-1043" },
	},
	Expected = { "TOOL_BatBat" },
}
Models.NightWeapon = NightWeapon
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, NightWeapon)

-- a446 (L-305 point 2, livrés par Clément le 2026-11-23) : contours « façon BD », ReplicatedStorage/Assets/FX/FX_Outline
-- (contour #040435) et FX_OutlineFocus (blanc), deux Highlight sans Adornee. OutlineController (Config/Outlines) en copie
-- l'aspect (OutlineColor, OutlineTransparency, FillColor, FillTransparency, DepthMode) sur sa réserve fixe. Absents :
-- l'aspect de secours de Config/Outlines (« pas encore livré », jamais un problème) ; un autre objet que Highlight sous
-- ce nom : un problème (le code ne le lirait pas).
local Outline: ModelSpec = {
	Key = "Outline",
	Label = "contours « façon BD » (FX_Outline)",
	Category = "Objets", -- les colis et les objets en premier (CATEGORIES du ContractChecker)
	Names = { "FX_Outline", "FX_OutlineFocus" },
	Class = "Highlight",
	Parts = {},
	Expected = { "FX_Outline", "FX_OutlineFocus" },
}
Models.Outline = Outline
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, Outline)

-- Fonds des cartes des boutiques par palier (vague 58, a186, L-176 ; Shared/ShopCardTier) : ReplicatedStorage/Assets/UI/
-- ShopCardBg/<Rareté> (Frame ; attributs RarityColor, BorderColor, BorderThickness, IconScale, IconGrey, StudsTransparency,
-- RaysSpin, GlowPulse, et Motion avec Period ou Speed pour Mythic, Secret, Divine). Tout facultatif : un palier absent,
-- ses cartes gardent le fond du Template.
local shopCardBgParts: { Part } = {}
for _, id in { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine" } do
	table.insert(shopCardBgParts, {
		Name = id,
		Class = "Frame",
		Optional = true,
		Note = "sans lui, les cartes de ce palier gardent le fond du Template, L-176",
		Inside = {
			{ Name = "Colors", Class = "UIGradient", Optional = true, Note = "dégradé du fond, L-176" },
			{ Name = "IconDecor", Class = "Folder", Optional = true, Note = "Rays, Glow, Star1 à Star5 autour du visuel, L-176" },
		},
	})
end
local ShopCardBg: ModelSpec = {
	Key = "ShopCardBg",
	Label = "fonds des cartes des boutiques par palier",
	Category = "Hub",
	Names = { "ShopCardBg" },
	Class = "Folder",
	Parts = shopCardBgParts,
	Expected = { "ShopCardBg" },
}
Models.ShopCardBg = ShopCardBg
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, ShopCardBg)

-- Pièges de boutique (vague 72, a243 ; Clément, L-218 : préfixe TRAP_ accepté par Cantin le 2026-11-17, L-231) :
-- ReplicatedStorage/Assets/Traps/TRAP_<Id>, posés par TrapService sur les TrapSlot_0n de la boutique (Config/Traps).
-- Base = PrimaryPart (pivot en bas au centre) ; TriggerZone = volume invisible où le voleur déclenche ; Armed visible,
-- Triggered caché, montrés tour à tour par TrapController. Un modèle absent : TrapService construit un repli.
local Trap: ModelSpec = {
	Key = "Trap",
	Label = "pièges de boutique",
	Category = "Parcelles",
	Prefix = "TRAP_",
	Class = "Model",
	PrimaryPart = "Base",
	Attributes = { "TrapId" },
	Parts = {
		{ Name = "Base", Class = "BasePart" },
		{ Name = "TriggerZone", Class = "BasePart", Invisible = true, Note = "volume où un voleur déclenche le piège, L-218" },
		{ Name = "Armed", Class = "Model" },
		{ Name = "Triggered", Class = "Model", Note = "livré caché, montré au déclenchement, L-218" },
	},
	Expected = { "TRAP_GlueMat", "TRAP_NetBox", "TRAP_AlarmGate", "TRAP_BananaPeel", "TRAP_TrapDoor" }, -- a286 : les deux derniers, L-268
}
Models.Trap = Trap
table.insert(Models.List, Trap)

-- Nouvelle ouverture du colis (vague 73, a251 ; Clément, L-236, L-237, L-246 ; Config/Unbox.New ; Controllers/Reveal/
-- Unbox). Tout est facultatif : un modèle absent, rien ne se joue à sa place.
--   Outils tenus en main pendant une action : ReplicatedStorage/Assets/Unbox/TOOL_Unbox_<Nom>, modèle sans script, sa
--   poignée Handle à l'endroit de la main (posée sur RightGripAttachment de la main droite, comme un Tool à Grip
--   neutre, L-257) ; vague 74 : l'Attachment HitPoint de Handle, facultatif, est le point où les effets de l'Impact
--   sont posés (L-255).
--   Objets jetés pendant la fouille : ReplicatedStorage/Assets/Unbox/ENV_Unbox_Junk_<Nom> (aucun élément imposé).
--   Effets : ReplicatedStorage/Assets/FX/FX_Unbox_<Nom> et FX_RevealSmash, construits comme FX_ShelfReveal (Root
--   invisible et ancré, Attachments, émetteurs à Rate 0 avec l'attribut EmitCount, Duration sur le modèle ; un émetteur
--   qui porte l'attribut RarityColor prend la couleur de la rareté ; les Attachments Top et Contact sont posés au point
--   touché ; EmitEvery sur FX_Unbox_Chips).
local UnboxTool: ModelSpec = {
	Key = "UnboxTool",
	Label = "outils de l'ouverture du colis",
	Category = "Objets",
	Prefix = "TOOL_Unbox_",
	Parts = {
		{ Name = "Handle", Class = "BasePart", Note = "la poignée, à l'endroit de la main, L-237" },
	},
	Expected = { "TOOL_Unbox_Sledgehammer", "TOOL_Unbox_Saw", "TOOL_Unbox_Crowbar", "TOOL_Unbox_Drill", "TOOL_Unbox_Magnifier" },
}
Models.UnboxTool = UnboxTool
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, UnboxTool) -- avant les comptoirs, comme WitnessFlash

local UnboxFx: ModelSpec = {
	Key = "UnboxFx",
	Label = "effets de l'ouverture du colis",
	Category = "Magasins PNJ",
	Names = {
		"FX_Unbox_Hit",
		"FX_Unbox_Sawdust",
		"FX_Unbox_Chips",
		"FX_Unbox_Burst",
		"FX_Unbox_Tier",
		"FX_Unbox_Silhouette",
		"FX_Unbox_Puff",
		"FX_Unbox_Overexpose",
		"FX_Unbox_Reveal",
		"FX_RevealSmash",
	},
	Parts = {
		{ Name = "Root", Class = "BasePart", Optional = true, Silent = true, Note = "pièce invisible et ancrée qui porte les Attachments, L-246" },
	},
	-- L-707 (10/12) : FX_Unbox_Silhouette et FX_Unbox_Overexpose ne sont plus attendus (facultatifs, gardés dans Names) :
	-- jamais posés (deux Highlight, retirés du DEV v2081) ; le code fait déjà le noir, le blanc et le nuage.
	Expected = {
		"FX_Unbox_Hit",
		"FX_Unbox_Sawdust",
		"FX_Unbox_Chips",
		"FX_Unbox_Burst",
		"FX_Unbox_Tier",
		"FX_Unbox_Puff",
		"FX_Unbox_Reveal",
		"FX_RevealSmash",
	},
}
-- L-706 (VFX-005, Features.UnboxRevealGrow / UnboxRevealGrowDev ; Reveal/RevealGrow) : les 9 effets de la révélation qui
-- suit l'ouverture, tous facultatifs (contrôlés s'ils sont là, jamais attendus ; absent : rien).
for _, name in { "FX_Unbox_Ambient", "FX_Unbox_TierColumn", "FX_Unbox_RevealColumn", "FX_Unbox_WeightStep", "FX_Unbox_WeightFlash", "FX_Unbox_WeightMilestone", "FX_Unbox_SideColumns", "FX_Unbox_SizeClass", "FX_Unbox_RadialGlow" } do
	table.insert(UnboxFx.Names :: { string }, name)
end
Models.UnboxFx = UnboxFx
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, UnboxFx)

-- 2e étage de la boutique (a280, vague GC2, lot C ; L-217, L-277, règle de L-294) : un Model `Floor_2` dans le gabarit
-- ReplicatedStorage/Assets/Plots/PLOT_Shop (ShopStageService en pose une copie dans la boutique), ou déjà dans une
-- boutique. Facultatif : sans lui, pas d'étage (pas encore livré). Dedans : ses places DisplaySlot_31 à _38 (Attachments,
-- FitSize comme en bas ; une place qui manque arrête la série), leurs plaques CollectPad_31 à _38 (facultatives : sans
-- elles, l'argent va sur la plaque au plus petit numéro), les présentoirs bonus du gamepass DisplaySlot_21 à _24
-- (facultatifs, L-294 point 3) et les looks Look_0 à Look_5 de l'étage (facultatifs). _39 et _40 ne sont plus lus :
-- contrôlés à part par le ContractChecker (checkFloor2), avec l'attribut HideFromSkill.
local Floor2: ModelSpec = {
	Key = "Floor2",
	Label = "2e étage de la boutique",
	Category = "Parcelles",
	Names = { "Floor_2" },
	Class = "Model",
	Parts = {
		{ Name = "DisplaySlot_%02d", From = 31, To = 38, Class = "Attachment", Note = "places de l'étage, L-294" },
		{
			Name = "CollectPad_%02d",
			From = 31,
			To = 38,
			Class = "BasePart",
			Optional = true,
			Note = "facultatives : sans elles, l'argent va sur la plaque au plus petit numéro, L-277",
			Inside = COLLECT_PAD_INSIDE,
		},
		{
			Name = "DisplaySlot_%02d",
			From = 21,
			To = 24,
			Class = "Attachment",
			Optional = true,
			Note = "facultatifs : présentoirs bonus du gamepass, ouverts avec l'étage, L-294",
		},
		{ Name = "Look_%d", From = 0, To = 5, Optional = true, Note = "facultatifs : looks de résistance de l'étage, L-294" },
	},
	Expected = { "Floor_2" },
}
Models.Floor2 = Floor2
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, Floor2)
-- a406 (L-297, Clément, 2026-11-23) : effet de la construction « en mode Lego » de la boutique, joué par
-- ShopBuildController (client). Tout est facultatif : sans lui, la construction a lieu sans particules et avec les
-- réglages de repli de Config/ShopBuild (attributs StartDelay, PieceDelay… du modèle).
local ShopBuildFx: ModelSpec = {
	Key = "ShopBuildFx",
	Label = "effet de construction de la boutique",
	Category = "Parcelles",
	Names = { "FX_ShopUpgrade_Build" },
	Parts = {
		{ Name = "Root", Class = "BasePart", Optional = true, Note = "PrimaryPart invisible, L-297" },
		{ Name = "Burst", Class = "Attachment", Optional = true, Note = "porte Bills, Puff et Sparks, L-297" },
		{ Name = "Bills", Class = "ParticleEmitter", Optional = true, Note = "fontaine de billets au pied, L-297" },
		{ Name = "Puff", Class = "ParticleEmitter", Optional = true, Note = "bouffée sous chaque pièce posée, L-297" },
		{ Name = "Sparks", Class = "ParticleEmitter", Optional = true, Note = "étincelles à la dernière pièce, L-297" },
	},
	Expected = { "FX_ShopUpgrade_Build" },
}
Models.ShopBuildFx = ShopBuildFx
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, ShopBuildFx) -- avant les comptoirs, comme UnboxFx
-- GC6 (a409, MAJ 6, MOD-132) : fourgon blindé de la casse du siècle, nom proposé à Clément. ArmoredVanService en pose
-- une copie qui traverse le couloir (renommée ArmoredVan) ; absent : un fourgon en blocs construit par le code.
-- Contrôlé quand il est là, pas attendu.
local ArmoredVanModel: ModelSpec = {
	Key = "ArmoredVan",
	Label = "fourgons blindés de la casse du siècle",
	Category = "Événements",
	Names = { "ENV_Event_ArmoredVan" },
	Class = "Model",
	Parts = {
		{ Name = "Root", Class = "BasePart", Optional = true, Note = "pivot en bas au centre, avant vers −Z (sens du trajet)" },
		{ Name = "HealthBarPoint", Class = "Attachment", Optional = true, Note = "point de la barre de vie BB_ArmoredVanHP" },
	},
}
Models.ArmoredVan = ArmoredVanModel
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, ArmoredVanModel) -- avant les comptoirs, comme UnboxFx
-- a408 (vague GC6, MAJ 5 « Défense de la boutique » ; noms proposés à Clément, facultatifs) : les agents des tuiles
-- Bodyguards et DoorGuard de l'arbre, dans ReplicatedStorage/Assets/Guards, copiés en jeu par ShopDefenseService
-- (Config/ShopDefense). Rig R15 sans script, avec Humanoid, HumanoidRootPart et Animations Idle, Run, Catch (marqueur
-- Impact), comme les vigiles (Contract/Animations.Guard). Pas livrés : le vigile commun Guard, sinon un avatar R15.
local ShopGuards: ModelSpec = {
	Key = "ShopGuards",
	Label = "agents de sécurité des boutiques",
	Category = "Parcelles",
	Names = { "NPC_Bodyguard", "NPC_DoorGuard" },
	Class = "Model",
	Parts = {
		{ Name = "HumanoidRootPart", Class = "BasePart" },
	},
	Expected = { "NPC_Bodyguard", "NPC_DoorGuard" },
}
Models.ShopGuards = ShopGuards
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, ShopGuards)
-- L-606 (Clément, 03/12 ; nom proposé à Clément, facultatif) : grille de fer (ou porte en fer) qui tombe devant la porte d'une
-- boutique verrouillée, ReplicatedStorage/Assets (n'importe quel sous-dossier). ShopLockGateController (client) en pose une
-- copie locale, vidée de ses scripts, sans collision, mise à la largeur de la porte (PlotDoor/Window) : pivot en bas au
-- centre, face avant (−Z) vers la rue (10.1). Absente : une grille V0 en barres construite par le code. Contrôlée quand
-- elle est là, pas attendue.
local PlotLockGate: ModelSpec = {
	Key = "PlotLockGate",
	Label = "grille de la boutique verrouillée",
	Category = "Parcelles",
	Names = { "WIN_Plot_LockGate" },
	Class = "Model",
	Parts = {},
}
Models.PlotLockGate = PlotLockGate
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, PlotLockGate)

-- Vitre d'un présentoir (Cantin 21/12, Features.DisplayGlass ; Config/DisplayGlass) : un seul modèle, ReplicatedStorage/Assets
-- (n'importe quel sous-dossier). DisplayGlassService en pose une copie autour de chaque objet protégé, étirée axe par axe de
-- Root à la boîte de l'objet. Facultatif : absent, une bulle du code.
local PlotDisplayGlass: ModelSpec = {
	Key = "PlotDisplayGlass",
	Label = "vitre d'un présentoir",
	Category = "Parcelles",
	Names = { "WIN_Plot_DisplayGlass" },
	Class = "Model",
	PrimaryPart = "Root",
	Parts = {
		{ Name = "Root", Class = "BasePart", Invisible = true },
		{ Name = "Intact", Class = "Model" },
		{ Name = "Cracks", Class = "Model", Optional = true },
		{ Name = "Shards", Class = "Model", Optional = true },
	},
}
Models.PlotDisplayGlass = PlotDisplayGlass
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, PlotDisplayGlass)
-- Cabine d'essayage (a411, vague GC6, L-113 ; noms proposés à Clément, pas encore livrés) : tout est facultatif, rien
-- n'est contrôlé tant que le modèle n'existe pas.
--   Cabine : un Model (ou une pièce) nommé FittingRoom (Config/Disguise.Cabin.ModelName), n'importe où dans la parcelle
--   PLOT_Shop. Le joueur s'y déguise à Config/Disguise.Cabin.Range studs au plus de son pivot ; l'invite « Fitting
--   Room » est posée sur sa première pièce. Pour ne la montrer qu'une fois la tuile achetée : attribut ShowFromSkill =
--   "FittingRoom" sur le modèle (Config/SkillTree.PlotVisuals, ShopWallsService). Sans modèle : invite sur la porte.
--   Effet de démasquage : pas encore branché (nom proposé : ReplicatedStorage/Assets/FX/FX_Disguise_Unmask).
Models.FittingRoomName = "FittingRoom"
-- Vitres des boutiques de joueurs (a315, L-291 ; posées par Clément dans Studio, L-298, pas encore publiées) : chaque
-- vitre est une Part de la parcelle PLOT_*, taguée ShopGlass, avec l'attribut GlassSide (Front, Left, Right, Back) et
-- un nom unique : Stage_1/Frame/Pane_FL et Pane_FR (façade), Pane_L_01… et Pane_R_01… (côtés, de l'avant vers le
-- fond : _01 à _05 dans Stage_1/Frame, _06 à _09 dans Stage_2/Frame), Pane_B (fond : Stage_1/Frame/Back_L1, puis
-- Stage_2/Frame).
-- Lues par GlassThrowService (Shared/ShopGlass) : l'intrus frappé dans la boutique est projeté à travers l'une
-- d'elles. Pas un ModelSpec (hors de Models.List) : ContractChecker les vérifie à part (catégorie Parcelles), en orange
-- seulement tant qu'elles ne sont pas livrées ; sans tag, repli par nom (toute BasePart Pane_* de la boutique).
Models.ShopGlass = {
	Tag = "ShopGlass",
	SideAttribute = "GlassSide",
	Sides = { "Front", "Left", "Right", "Back" },
	NamePrefix = "Pane_",
}
-- a425 (L-324, 24/11) : ENV_Event_ArmoredVan livré par Clément (DEV, version 1030), découpé comme le camion. Éléments lus
-- par le code (ArmoredVanService, ArmoredVanController), tous facultatifs (repli ou effet coupé) : Root en PrimaryPart ;
-- Pieces/Piece_01 à _20 volent depuis BlastPoint à la casse (Piece_12 : la porte du coffre ; Piece_15 à _20 : les
-- roues) ; Cargo (le trésor) reste visible ; CashPoint : jet de billets vers l'arrière ; gyrophares en Neon qui
-- clignotent (gauche et droite en alternance) ; OutlineHighlight éteint à la casse.
ArmoredVanModel.PrimaryPart = "Root"
for _, part: Part in {
	{ Name = "Pieces", Optional = true, Inside = { { Name = "Piece_%02d", From = 1, To = 20, Note = "Model ou pièce, volent à la casse" } } },
	{ Name = "BlastPoint", Class = "Attachment", Optional = true, Note = "centre de l'explosion (dans l'arrière du coffre)" },
	{ Name = "CashPoint", Class = "Attachment", Optional = true, Note = "jet de billets vers l'arrière à la casse" },
	{ Name = "Cargo", Optional = true, Note = "trésor visible après la casse, hors de Pieces" },
	{ Name = "OutlineHighlight", Class = "Highlight", Optional = true },
	{ Name = "Beacon_L", Optional = true, Note = "gyrophare (Neon), clignote" },
	{ Name = "Beacon_R", Optional = true, Note = "gyrophare (Neon), clignote" },
	{ Name = "LightBar_L", Optional = true, Note = "rampe (Neon), clignote" },
	{ Name = "LightBar_R", Optional = true, Note = "rampe (Neon), clignote" },
} :: { Part } do
	table.insert(ArmoredVanModel.Parts, part)
end

-- Statues du n° 1 des classements de la semaine (a430, L-331 ; noms proposés par Clément) : deux Models
-- ENV_Hub_LeaderboardStatue dans Map/Hub/Zones, taggés LeaderboardStatue, attribut texte Stat = WeeklyIncome ou
-- WeeklySteals (comme les panneaux). Rig : mannequin R15 doré (Humanoid avec Animator, HumanoidRootPart seul ancré),
-- habillé par LeaderboardStatueService avec l'avatar du n° 1 ; PlayerName : TextLabel de Pedestal/Body/Plate, nom du
-- n° 1 (« ??? » sans n° 1). Tout est facultatif : sans eux, aucune statue (Config/WeeklyLeaderboard.Statue).
local LeaderboardStatue: ModelSpec = {
	Key = "LeaderboardStatue",
	Label = "statues du n° 1 des classements de la semaine",
	Category = "Hub",
	Tag = "LeaderboardStatue",
	Attributes = { "Stat" },
	Parts = {
		{
			Name = "Rig",
			Class = "Model",
			Optional = true,
			Note = "facultatif : sans lui, pas d'avatar du n° 1, L-331",
			Inside = {
				{ Name = "Humanoid", Class = "Humanoid" },
				{ Name = "HumanoidRootPart", Class = "BasePart" },
			},
		},
		{ Name = "PlayerName", Class = "TextLabel", Optional = true, Note = "facultatif : nom du n° 1 sur la plaque du socle, L-331" },
	},
	WarnWhenEmpty = true,
}
Models.LeaderboardStatue = LeaderboardStatue
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, LeaderboardStatue)
-- L-721 (10/12) : mur de fin de la zone 6, Part grise NextZoneWall (Workspace/Map/Zone_6), SurfaceGui SG_NextZone, deux
-- TextLabel Title et Countdown, posés par Clément. Trouvé par son nom (pas de tag). NextZoneController (Config/NextZone)
-- y écrit le compte à rebours de la prochaine zone ; tout est facultatif : sans lui, aucun texte, jamais une erreur.
local NextZoneWall: ModelSpec = {
	Key = "NextZoneWall",
	Label = "mur de la prochaine zone (NextZoneWall)",
	Category = "Magasins PNJ",
	Names = { "NextZoneWall" },
	Class = "BasePart",
	Parts = {
		{
			Name = "SG_NextZone",
			Class = "SurfaceGui",
			Optional = true,
			Note = "facultatif : sans lui, pas de compte à rebours, L-721",
			Inside = {
				{ Name = "Title", Class = "TextLabel", Optional = true, Note = "facultatif : « NEW ZONE IN », L-721" },
				{ Name = "Countdown", Class = "TextLabel", Optional = true, Note = "facultatif : « 7d 00h 00m », L-721" },
			},
		},
	},
	WarnWhenEmpty = true,
}
Models.NextZoneWall = NextZoneWall
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, NextZoneWall)

-- a524 (L-466, livré par Clément, v1263) : étoiles de la pose d'un objet sur un présentoir, clonées par GainController
-- sur le centre de l'objet (Features.DisplayPlaceMoment). Tout est facultatif : sans lui, la pose se fait sans étoiles.
local DisplayPlaceFx: ModelSpec = {
	Key = "DisplayPlaceFx",
	Label = "étoiles de la pose sur un présentoir",
	Category = "Parcelles",
	Names = { "FX_DisplayPlace" },
	Parts = {
		{ Name = "Root", Class = "BasePart", Optional = true, Note = "PrimaryPart invisible, L-466" },
		{ Name = "Burst", Class = "Attachment", Optional = true, Note = "porte Stars et Glint, L-466" },
		{ Name = "Stars", Class = "ParticleEmitter", Optional = true, Note = "étoiles (attribut EmitCount), L-466" },
		{ Name = "Glint", Class = "ParticleEmitter", Optional = true, Note = "éclat (attribut EmitCount), L-466" },
	},
	Expected = { "FX_DisplayPlace" },
}
Models.DisplayPlaceFx = DisplayPlaceFx
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, DisplayPlaceFx)

-- a523 (L-462, L-442) : éclat du SUPER LUCK! (FX_Unbox_SuperLuck, chef VFX v1263) et éclats des paliers du compteur
-- « ×N LUCK » (FX_LuckTier_1 à _6) : mêmes règles que les autres effets de l'ouverture (Root facultatif).
for _, name in { "FX_Unbox_SuperLuck", "FX_LuckTier_1", "FX_LuckTier_2", "FX_LuckTier_3", "FX_LuckTier_4", "FX_LuckTier_5", "FX_LuckTier_6" } do
	table.insert(UnboxFx.Names :: { string }, name)
	table.insert(UnboxFx.Expected :: { string }, name)
end

-- L-454 (livré par Clément, v1356) : contour jaune de la cible du tutoriel, ReplicatedStorage/Assets/FX/
-- FX_Tutorial_Highlight (Highlight sans Adornee, DepthMode AlwaysOnTop). TutorialController (Features.TutorialArrowModel)
-- le clone et règle son Adornee sur l'objet de l'étape. Absent : pas de contour, jamais une erreur.
local TutorialHighlight: ModelSpec = {
	Key = "TutorialHighlight",
	Label = "contour jaune de la cible du tutoriel (FX_Tutorial_Highlight)",
	Category = "Objets",
	Names = { "FX_Tutorial_Highlight" },
	Class = "Highlight",
	Parts = {},
	Expected = { "FX_Tutorial_Highlight" },
}
Models.TutorialHighlight = TutorialHighlight
table.insert(Models.List, table.find(Models.List, WeaponShopCounter) or #Models.List + 1, TutorialHighlight)

return Models
