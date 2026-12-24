# Événements disco et volcan : règles, noms, coûts (validé par Clément le 24/12)

DISCO ET METEOR SHOWER : le décor sur la map
Validé par Clément le 24/12 : disco v7, volcan v5. Remplace tout texte plus ancien. Annonce et cartes du haut de l'écran : texte_cantin_evenement.txt.
Valeurs et mouvement, à lire dans tools/clement/evt_disco_lab_2026-12-24.luau et tools/clement/evt_volcan_lab_2026-12-24.luau.

RÈGLES
- Tout marche dans la zone où se trouve le joueur, avec la map de cette zone. L'annonce reste tout en haut de l'écran.
- La couleur des objets et des caisses ne change jamais : n'écrire ni Color, ni Material, ni SurfaceAppearance, ni halo de rareté. Couper la teinte qui défile de FX_Event_Disco (Color1 à Color3) : elle recolore tout l'écran.
- Le serveur décide : début, fin, points de chute, caisses. Il envoie une graine et une heure de départ. Chaque client dessine le reste.
- Nombre de caisses et raretés : Clément n'a rien fixé. Ironix met une V0 raisonnable dans Config, à régler après essai.
- À la fin ou au STOP : ciel et lumière remis exactement comme avant.

MODÈLES, dans ReplicatedStorage/Assets/FX/Evenements (sans script ; posés dans le DEV après publication)
- ENV_Event_DiscoBall (attributs Charniere_D, Charniere_G, Ouverture), SKY_Event_Disco
- ENV_Event_Volcano (attribut Place ; fumées FX_FumeeVolcan_Panache et FX_FumeeVolcan_Base, livrées éteintes), ENV_Event_Meteor (chaque éclat porte ses places fendu, pret, eclats : p.CFrame = pivot * attribut), SKY_Event_Volcano
- Pieces (3 gouttes), Matieres (à cloner). Images des Beams en attributs du dossier : Tex_nappe_pres, Tex_nappe_loin, Tex_eclat, Tex_rayon, Tex_coulee, Tex_jet_corps, Tex_jet_langues, Tex_traine

DISCO
- Boule, ceintures, taches et rayons tournent ensemble (6,4 degrés par seconde). Ballons et structure fixes. Les trajets des façades se calculent une fois, étalés sur le compte à rebours.
- Ne pas ajouter de ZOffset : il fait passer les taches sous le sol.
- Les taches au sol portent à 320 studs de la boule. Une seule place essayée (330, 62, 0). Proposition : chaque client met sa boule au milieu de la rue de sa zone (PLACE.disco).
- La boule s'ouvre (44 degrés, 1 s), lâche ses caisses, se referme.
- Conflit à régler : le soir baisse Brightness, Ambient, OutdoorAmbient, ExposureCompensation et EnvironmentDiffuseScale. EventThemeController se l'interdit, car SkyController les tient. De nuit, jamais essayé : ne pas assombrir deux fois.

METEOR SHOWER
- Ordre : le cratère rougit et tremble (0,3 s), la colonne monte (1,4 s), les coulées descendent (jusqu'à 5,6 s), les roches partent en arc (dès 3 s). Allumer les fumées au tout début : 15 s pour être pleines. Mouvement lisse.
- Volcan derrière le lobby (v:PivotTo(v:GetAttribute("Place"))), Persistent, sans collision. Vu au LAB depuis les zones 1, 2, 3, 4 et 6 ; pas essayé depuis les nouvelles zones.
- Arc d'une roche : fonction traj du script. 3 à 5 s de vol.
- Chute : dans la rue des zones occupées, jamais dans un magasin, sur un joueur ni dans le lobby. Les tests de placement sont dans le script (SCENE = "tirage"). Ombre au sol 1 s avant, bord irrégulier. Aucun dégât.
- La roche se fend, s'ouvre, et montre une vraie caisse (BoxModel.Pick, zone de la chute). Même chose pour la boule.

COÛT AU LAB (PC de Clément ; aucun vrai téléphone testé)
- Disco, calcul par image : 0,99 ms à l'arrêt (pire 2,37), 1,11 en marchant (pire 2,52), 0,42 en réglage téléphone (pire 0,76). +148 appels de dessin (téléphone +82).
- Volcan : +161 appels de dessin, +21 076 triangles, +0,7 ms de RenderCPU, image fixe. Calcul en mouvement pas mesuré.

INTERRUPTEURS PROPOSÉS (chacun avec sa version Dev ; éteints en PROD avant un test humain) : EventDiscoReflections, EventDiscoReflectionsPhone, EventVolcano, EventMeteorDrops. AdminAbuseThemes est déjà allumé en PROD : ne pas s'en servir pour ce décor. VISUAL EFFECTS OFF : la boule et le volcan restent, sans taches, lampes, fumée ni tremblement.

À TESTER : un vrai téléphone ; deux joueurs qui voient les mêmes chutes ; de nuit ; dans une nouvelle zone. Les sons restent à choisir avec Clément.
