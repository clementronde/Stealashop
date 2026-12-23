ÉVÉNEMENTS, BOOSTS, CAMION, FOURGON, COFFRE : nouvel affichage
Accepté par Clément le 23/12. Remplace la première version de ce texte. Les cartes de la nuit (alarme en panne, minuteur) viendront à part : leur univers n'est pas choisi.

Deux règles de Clément
- Tout est en haut, au centre de l'écran, au bord sûr. Plus rien en bas à droite.
- Tout ce qui grossit ou bat part de son MILIEU, jamais d'un coin. Animer seulement les UIScale « PopScale » : ils sont tous sur un cadre posé par son milieu (AnchorPoint 0,5, 0,5). Ne pas animer Size pour faire grossir. Contrôle : tools/clement/controle_centres.luau.

L'écran : StarterGui.UI_EventTop, neuf, éteint, tout caché. UI_EventPills_F2R n'est pas touché ; l'éteindre quand le nouveau est branché.
- Row : la rangée. Le code y clone CardFull, CardShort, Tile, CardMore ou CardTarget. DeviceScale : 1 sur téléphone, 1,2 à 710 px de haut, 1,6 à 1 080 (attributs Scale…). Haut : attributs Top… (54 px sur télé).
- Looks.<Id> : couleurs (Face, Title), image (Icon), nom (Title), ligne d'effet (Effect), largeur (WidthFull, WidthNoMutation) et TitleWidth. Id : Theme_<Id>, Boost_<Id>, Truck, Van, Vault.
- StartEvent, StartBoosts2 à StartBoosts5 : les annonces. LastSeconds : les 10 dernières secondes. Recap : le bilan. ListPanel : la liste. RowHit : l'appui.
- Titre de StartEvent : largeur = TitleWidth, milieu à x = 112 + TitleWidth / 2. Sans cela, il ne grossit pas depuis le milieu du mot.

La rangée
1. Ordre, de gauche à droite : ce qui demande une action (camion, fourgon, coffre), l'événement admin, puis les boosts ; celui qui finit en premier d'abord.
2. Un seul : CardFull. Deux ou trois : CardShort. Quatre ou plus : Tile. La première carte d'action reste toujours complète (elle a les points de vie).
3. Largeur : 420 px au plus à 667, 500 à 844 (attributs MaxWidth…). Trop large : les courtes deviennent des tuiles, puis les dernières deviennent CardMore « +N ».
4. Un appui ouvre ListPanel : une ligne par effet, avec ses sources.

Le total et le temps affichés
- Un effet = une seule carte, même avec plusieurs sources.
- Total = ce que le jeu applique déjà, sans nouveau calcul de jeu. SPEED et CASH se multiplient (×2 et ×2 = ×4). LUCK s'additionne (LuckP3.CombineBoosts : ×2 et ×3 = ×5).
- Seules les sources qui ont une fin comptent. Les passes permanents restent hors du total affiché.
- Temps = la source qui finit en premier. Quand elle finit, la carte reste, avec le nouveau total et le temps suivant. Elle ne rougit que pour sa dernière source.
- Si un thème donne déjà cet effet (DISCO : vitesse), la carte du thème garde son nom ; la carte SPEED vient seulement s'il y a une autre source, avec le total des deux.
- Un boost relancé par l'admin remplace l'ancien : la même carte change de temps.

Fin d'un boost : à 10 secondes, RedEdge et RedFace visibles, PopScale de 1,05 à 1 chaque seconde. À zéro, la carte part en 0,2 s, les autres glissent vers le milieu en 0,3 s (Sine). LastSeconds seulement pour un événement seul.

Les annonces (3 secondes, une seule fois)
- Boosts lancés ensemble par l'admin, donc reçus dans la même demi-seconde : UNE annonce « SERVER BOOST! », StartBoosts2, 3, 4 ou 5 selon leur nombre. Jamais deux annonces à la suite.
- Même durée : SameTime visible, EventTimer en haut à droite. Durées différentes : OwnTime visible dans chaque carte, EventTimer du panneau caché. Pour deux boosts : EventTitleSide avec la même durée, EventTitle (au centre) sinon.
- StartBoosts2 et 3, si un des boosts a l'attribut LongName (WEAK GLASS) : SameTimeLong ou OwnTimeLong dans toutes les cartes, à la place de SameTime ou OwnTime. Le nom passe dessous, sinon il est trop petit.
- StartBoosts5 : la carte WEAK GLASS prend la largeur de l'attribut WideWidth (104 au lieu de 87).
- Un boost lancé seul, ou un thème : StartEvent. Un thème = une seule annonce, même avec deux boosts.
- Jamais d'annonce ni de bilan pendant un vol. La rangée reste. Une fenêtre ouverte cache tout ; le temps continue.
- Échelle des annonces : 0,86 à 667, 1 à 844, 1,2 à 1 024, 1,3 à 1 366, 1,75 à 1 920.
- Bilan : deux compteurs par joueur, argent gagné et objets sortis avec la mutation. Un compteur à zéro ne s'affiche pas.

Sous la rangée, une seule chose à la fois (téléphone) : HeistTimer (y 60 au lieu de 37), sinon l'alerte de vol (y 62, inchangée), sinon la barre de zone (y 60).

Noms affichés
- Thème MeteorShower : « METEOR SHOWER ». Mutation Meteor : « LAVA » (« LAVA ITEMS ×4 », « STOLEN ITEMS CAN TURN LAVA »). Les Id ne changent pas. ×3 et ×4 viennent de Config/Mutations.EventEffects. Mutations coupées : Mutation et MutationRow cachés, largeur WidthNoMutation.

Camion, fourgon, coffre : CardTarget. Nom, zone, temps, barre. Camion et coffre : HP et MaxHP. Fourgon : ArmoredVanState et ArmoredVanEndsAt, progression en %. Attention : la bannière du fourgon est coupée depuis le 02/12 (ArmoredVanBanner, L-598) ; la carte du fourgon attend l'accord de Clément.

Animations, réglées dans ui_deroule_v2.mp4 et ui_trois_boosts.mp4
- Annonce : de 25 % à 100 %, Back Out, 0,28 s ; puis titre et cartes, de 40 % à 100 %, 0,20 à 0,24 s, décalés de 0,12 s. Sortie : 0,2 s.
- Carte de la rangée : de 50 % à 100 %, Back Out, 0,30 s, décalées de 0,10 s.
