# Texte pour Cantin : les ailes de nuit (récompense de la 2e nuit)

Statut : validé par Clément le 26/12, à publier puis à poser dans le DEV.

**Le modèle** : `ReplicatedStorage/Assets/FX/FX_AilesNuit`, icône `Assets/Icons/ICON_FX_AilesNuit`. Neuf MeshPart : `Attache` (PrimaryPart), `AD BD CD DD` (aile droite), `AG BG CG DG` (gauche), reliées par huit Motor6D qui portent le nom de la pièce qu'ils bougent. Ni os, ni script, ni collision. 2 944 triangles.

**Où l'attacher** : au buste, `UpperTorso`. Aujourd'hui `CosmeticService` (`WeldTo`) ne connaît que `Head` et `HumanoidRootPart` : il faut y ajouter `UpperTorso`, sinon les ailes ne suivent pas le buste penché en course.
- taille : `e = math.clamp(UpperTorso.Size.X / 1.94, 0.75, 1.1)`, puis `ScaleTo(e)` ;
- place de l'Attachment `Dos` : `UpperTorso.CFrame * CFrame.new(0, 0.1 * e, UpperTorso.Size.Z / 2 + 0.05)`.

**Le mouvement** : visuel seulement, sur chaque client, en réglant `Motor6D.Transform` à chaque image (module ci-dessous). `course` va de 0 (arrêt : ailes à demi repliées, respiration lente) à 1 (il court : elles s'ouvrent et battent, le bout en retard) ; le faire glisser en 0,25 s environ, jamais d'un coup. Pour un joueur loin ou hors de l'écran, ne rien calculer.

**Accessoires de dos** : la règle la plus simple. Tant que les ailes sont portées, cacher les accessoires dont `AccessoryType` est `Back` ; les remettre quand elles sont retirées. Ne rien supprimer de l'avatar, et refaire le passage à chaque réapparition.

**Cheveux longs** : ne rien cacher et ne rien déplacer. Les cheveux passent par-dessus l'attache, comme avec tout accessoire de dos, et les ailes dépassent de chaque côté (1,8 à 2,6 studs du milieu du dos, contre 1 pour le buste).

**Objet volé sur la tête** : rien à prévoir. En portant, les ailes restent toujours sous le dessus du crâne (au plus près 0,07 stud, en course), donc sous l'objet, quel que soit son poids.

**Rien d'autre autour** : ni étoile au sol, ni particules.

**Où l'afficher** : Night Quests, 2e récompense, et l'annonce de l'alarme en panne, nuit 2.

**Contrôlé par calcul** sur nos animations : les ailes ne touchent ni la tête, ni les bras. Au plus serré 0,10 stud, bras droit, quand il porte un objet en courant. BAT BAT, pendant tout le coup et à l'épaule : 1,18 stud au plus près. 84 vrais objets des zones 2 à 8 posés sur la tête, de leur taille normale à 100 kg : aucun contact.

**Le module** (à mettre côté client, par exemple `NightWings`) :
```lua
-- AILES DE NUIT, mouvement. ANGLES(t, course) rend cinq angles en degres ; course va de 0 (a l'arret) a 1 (il court).
local sin, rad = math.sin, math.rad
local function angles(t: number, course: number)
	local r, c = 1.3 * t, 7.5 * t
	local function m(a: number, b: number) return a + (b - a) * course end
	return m(60 + 2.5 * sin(r + 0), 52 + -10 * sin(c + 0)), m(-14 + 1.5 * sin(r + 0.6), -3 + 8 * sin(c + 0.8)), m(34 + 3 * sin(r + 0), 10 + 12 * sin(c + -0.6)), m(-58 + -4 * sin(r + 0), -18 + -18 * sin(c + -0.6)), m(32 + 3 * sin(r + 0), 8 + 16 * sin(c + -1.1))
end
-- Transform de chaque Motor6D ; cote = 1 pour l'aile droite (…D), -1 pour la gauche (…G)
local function transforms(t: number, course: number, cote: number)
	local arr, lev, b, c, d = angles(t, course)
	return {
		A = CFrame.Angles(0, rad(-arr * cote), 0) * CFrame.Angles(0, 0, rad(lev * cote)),
		B = CFrame.Angles(rad(b), 0, 0), C = CFrame.Angles(rad(c), 0, 0), D = CFrame.Angles(rad(d), 0, 0),
	}
end

-- pour chaque aile : cote 1 = pièces en D, cote -1 = pièces en G
-- for cote, lettre in { [1] = "D", [-1] = "G" } do
--     for piece, tr in transforms(os.clock(), course, cote) do modele[piece .. lettre][piece .. lettre].Transform = tr end
-- end
```
