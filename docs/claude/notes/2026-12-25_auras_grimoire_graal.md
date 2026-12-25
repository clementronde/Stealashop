# Auras d'objets : grimoire et Graal. VALIDÉES par Clément le 23/12 (version v4, planche grimoire_graal.jpg).
Publiées et posées dans le DEV v3007 le 25/12. Rien ne se voit en jeu avant ton code.

Où : ReplicatedStorage/Assets/FX/AurasObjets/FX_AuraObjet_Z11_Grimoire et FX_AuraObjet_Z11_Graal. Nom = « FX_AuraObjet_ » + ItemId. Pas de modèle = pas d'aura.
Chaque modèle : PrimaryPart « Root » (boîte de l'objet, pivot en bas au centre), attribut HauteurObjet, tout ancré, sans collision, aucun script.

Ce que le code doit faire (un contrôleur client, objets EXPOSÉS seulement, jamais portés)
- Cloner le modèle, ScaleTo(hauteur réelle de l'objet / HauteurObjet), le caler sur le pivot de l'objet et suivre son flottement. Le garder HORS du modèle ITM_ : sinon ses pièces changent la taille de l'objet et tournent avec Spin_.
- Couper HaloSparkles (RarityHalo, AddDisplayed) sur ces deux objets. Le halo et le nom restent.
- Grimoire, orbite : Pierre1, Page1, Pierre2, Page2 ont l'attribut Orbite (0 à 3, un quart de tour chacun). Un tour en 12 s, sur le cercle penché du prototype (basses devant, hautes derrière). Signe1Devant, Signe1Derriere, Signe2Devant, Signe2Derriere suivent leur pierre.
- Grimoire, œil : toutes les 4,5 s. Les trois pièces Oeil_ passent de transparence 1 à 0 en 0,12 s, tiennent jusqu'à 0,45 s, s'effacent à 1,1 s. En même temps : GerbeOeil.Gerbe allumé 0,12 s, lumière LumiereOeil de 1,6 à 3,8 puis retour.
- Graal : les 4 émetteurs de « Feu » tournent seuls. Lumière LumiereFeu : elle vacille autour de 1,5, avec math.noise(t × 7) × 0,9 + math.noise(t × 17) × 0,6.
- Objet avec une mutation : couper Braises et la lumière. Garder le feu, les pierres et les pages.
- VISUAL EFFECTS OFF : pas d'aura.
- Distance : complète à moins de 40 studs. De 40 à 90 : débit divisé par 2, sans lumière, pièces figées. Au-delà : rien.
- Par client : 12 auras et 6 lumières au plus, les plus proches d'abord.

Coût, calculé sur les réglages : grimoire environ 20 particules, 11 pièces, 1 lumière ; Graal environ 18 particules, 0 pièce, 1 lumière. 1 modèle et 3 images à publier.
Mouvement exact à copier : tools/clement/aura_objets_lab.luau (fonctions du grimoire et du Graal).
À tester : rendu et coût sur un vrai téléphone (jamais testés).
Interrupteur proposé : ObjectAuras, avec ObjectAurasDev allumé d'abord.

Attention en animant les pages et anneaux : une pièce peut porter un demi-tour dans son CFrame (l'import les tourne parfois). Garder la rotation de départ et la multiplier, ne jamais la remplacer.
