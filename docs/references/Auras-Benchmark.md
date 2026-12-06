# Benchmark visuel des auras (Cantin, 06/12)

Source : catalogue d'auras de Sol's RNG, https://rollingsimulator.com/auras/?size=18 (537 fiches, images et vidéos reprises du wiki du jeu).
Priorité chez nous : l'objet volé, porté sur la tête, reste la première chose qu'on reconnaît quand le porteur s'enfuit.

## 0. Ce que j'ai vraiment vu, et les limites

- 11 auras regardées, toutes en **vue en jeu animée** (un GIF en boucle sur chaque fiche). Aucune vue seulement en image fixe.
- Chaque GIF a été observé sur 5 à 9 images prises à la suite, pas en lecture continue. Les mouvements lents sont sûrs, les mouvements très rapides sont déduits de ces images.
- **Vidéos** : ce sont des cinématiques d'obtention (écran noir, étoile, éclat), pas l'aura portée en mouvement. 3 lues dans la page : Undead (en entier, à 1 image par seconde environ), Helios (de 0 à 9,5 s sur 13,4 s), Gargantua (de 0 à 10 s sur 13,5 s). 4 fiches ont une vidéo que je n'ai pas lue : Powered, Stormal, Starscourge, Luminosity. 4 fiches n'ont pas de vidéo : Rage, Dizzy, Wind, Gilded.
- Le plein écran du lecteur ne s'est pas ouvert. Je n'ai pas eu besoin du lien vers le média source. Rien n'a été téléchargé.
- **Captures** : la fenêtre du navigateur fait 700 × 620, les images en jeu font donc 340 à 540 px de large (sauf Undead, 956 px). Le bandeau du site coupe le haut des images en hauteur (le nom au-dessus de la tête, le haut du nuage de Stormal).
- **Clips** : faits avec des captures, pas avec les fichiers du site. Ce sont de petits flipbooks de 4 à 8 images différentes, répétées 3 fois, à 3 à 6 images par seconde, en basse définition. La rafale à 6 à 10 images par seconde demandée n'a été tenue que pour la vidéo de Helios (16 images, 3,2 s). Pour voir le vrai mouvement, ouvrir la fiche.
- Dossier des fichiers : `docs/references/Auras-Benchmark/` (29 fichiers : 16 captures JPG et 13 clips MP4 muets ; 2,5 Mo en tout, le plus gros clip fait 274 Ko).

## 1. Tableau des 11 auras retenues

Notes de 0 à 2 :
- **Tête** = tête et objet dégagés (2 = rien dans la zone de la tête et au-dessus, 0 = l'effet occupe cette zone).
- **Trail** = risque de confusion avec un trail de vitesse (0 = aucun, 2 = fort).
- **Lampe** = gêne pour lire la lampe du vigile dans un magasin sombre (0 = aucune, 2 = forte).

| N° | Nom | Palier chez nous | Fiche | Vu | Où est l'effet | Ce qui bouge | Ce qui reste visible | Tête | Trail | Lampe |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 01 | Powered | Discrète | https://rollingsimulator.com/auras/powered/ | Vue en jeu animée, de jour | Sol, sous les pieds ; une bulle très fine autour du corps | Le halo pâle au sol pulse lentement, la bulle scintille à peine | Tout le personnage | 2 | 0 | 1 |
| 02 | Rage | Discrète | https://rollingsimulator.com/auras/rage/ | Vue en jeu animée, pièce sombre | Torse, de la poitrine aux épaules | De petites flammes rouge-rose montent, un cœur clair pulse | Tête, bras, jambes ; rien au sol | 2 | 0 | 1 |
| 03 | Dizzy | Discrète | https://rollingsimulator.com/auras/dizzy/ | Vue en jeu animée, de jour | Visage et ras du dessus de la tête | Spirales jaunes sur les yeux, petites étoiles en couronne qui tournent | Tout le corps | 0 | 0 | 0 |
| 04 | Wind | Discrète | https://rollingsimulator.com/auras/wind/ | Vue en jeu animée, de jour | Taille et torse ; lueur pâle aux pieds | Des traits blancs fins et courbes tournent vite autour du corps, quelques étincelles | Tête et tout le personnage | 2 | 2 | 0 |
| 05 | Gilded | Intermédiaire | https://rollingsimulator.com/auras/gilded/ | Vue en jeu animée, pièce sombre | Taille et hanches | Un anneau doré fin tourne en changeant d'inclinaison, des paillettes dérivent | Tête et torse ; la lueur jaune teinte le sol et les murs | 2 | 1 | 2 |
| 06 | Undead | Intermédiaire | https://rollingsimulator.com/auras/undead/ | Vue en jeu animée, de jour ; vidéo lue | Corps entier (fumée vert sombre), étoiles à pointes à hauteur de tête, flammes aux pieds, disque sombre au sol | Les étoiles éclatent et tournent, la fumée roule, des étincelles montent | La tête se lit, le torse est assombri | 1 | 0 | 1 |
| 07 | Stormal | Intermédiaire | https://rollingsimulator.com/auras/stormal/ | Vue en jeu animée, de nuit | Sol (spirale blanche, fissures sombres) et gros nuage loin au-dessus de la tête | La spirale tourne, le nuage roule | Tout le corps (les ailes vues dans le dos sont peut-être un accessoire du joueur) | 1 | 1 | 1 |
| 08 | Starscourge | Spectaculaire | https://rollingsimulator.com/auras/starscourge/ | Vue en jeu animée, de nuit | 3 orbes rouges au-dessus et de chaque côté de la tête, longs rubans à la taille, disque rouge au sol | Les orbes tournent autour de la tête, les rubans balaient autour du corps | Une silhouette sombre au centre | 0 | 2 | 2 |
| 09 | Helios | Spectaculaire | https://rollingsimulator.com/auras/helios/ | Vue en jeu animée, de jour ; vidéo lue en partie | Soleil énorme au-dessus et derrière, anneau de feu au sol, arcs dorés entre les deux | Tout : flammes, arcs, fumée sombre | Le personnage, minuscule, presque perdu | 0 | 1 | 2 |
| 10 | Luminosity | Spectaculaire | https://rollingsimulator.com/auras/luminosity/ | Vue en jeu animée, de jour | Étoile géante à 8 lames derrière et au-dessus, cœur blanc pile au-dessus de la tête, disque sombre au sol | Les lames pulsent, des rayons tournent | Le personnage, petit et délavé, au pied du motif | 0 | 0 | 2 |
| 11 | Gargantua | Spectaculaire | https://rollingsimulator.com/auras/gargantua/ | Vue en jeu animée, de nuit ; vidéo lue en partie | Trou noir géant au-dessus de la tête, colonne pâle, petit disque en spirale au sol | L'anneau tourne, la couronne bleue ondule, le personnage flotte et culbute | Tout le personnage, sous le motif | 0 | 0 | 1 |

## 2. Pour chacune : le détail intéressant, ce qu'on en ferait, les fichiers

**01 Powered.** L'aura tient presque toute dans une tache pâle au sol : la silhouette est intacte. Chez nous : le modèle du palier d'entrée, et de tout ce qui reste allumé pendant le portage ; à éviter en blanc chaud, qui imite la tache de la lampe.
Fichiers : `01_Powered_jeu.jpg`, `01_Powered_jeu_clip.mp4`.

**02 Rage.** Un seul foyer, collé à la poitrine, qui ne dépasse pas les épaules. Chez nous : bonne place pour une petite aura de corps ; garder ce plafond « épaules » pour tout ce qui monte.
Fichiers : `02_Rage_jeu.jpg`, `02_Rage_tete.jpg`, `02_Rage_jeu_clip.mp4`.

**03 Dizzy.** Effet minuscule mais posé exactement là où sera notre objet. Chez nous : contre-exemple ; même discrète, une aura n'a rien à faire au ras de la tête.
Fichiers : `03_Dizzy_jeu.jpg`, `03_Dizzy_tete.jpg`, `03_Dizzy_jeu_clip.mp4`.

**04 Wind.** Des traits blancs fins qui filent autour du corps : c'est déjà le dessin d'un trail. Chez nous : ne pas faire d'aura en traits fins et rapides ; ce vocabulaire reste aux trails.
Fichiers : `04_Wind_jeu.jpg`, `04_Wind_tete.jpg`, `04_Wind_jeu_clip.mp4`.

**05 Gilded.** Un anneau incliné à la taille donne du volume sans rien cacher. Mais dans la pièce sombre, sa lumière jaune colore le sol et les murs. Chez nous : reprendre l'idée de l'anneau bas ; sans lumière projetée et pas en jaune dans un magasin.
Fichiers : `05_Gilded_jeu.jpg`, `05_Gilded_tete.jpg`, `05_Gilded_jeu_clip.mp4`.

**06 Undead.** La fumée sombre derrière une couleur vive se lit en plein jour, sur fond clair. Chez nous : c'est la paire sombre et claire du skill aura-vfx ; garder la fumée basse et dans le dos, supprimer les étoiles à hauteur de tête.
Fichiers : `06_Undead_jeu.jpg`, `06_Undead_tete.jpg`, `06_Undead_jeu_clip.mp4`.

**07 Stormal.** Deux étages nets, le sol et le ciel, et le corps laissé libre entre les deux. Chez nous : c'est le plan de notre aura Storm ; pendant le portage, l'étage du haut tombe sur l'objet, il faut donc pouvoir l'éteindre.
Fichiers : `07_Stormal_jeu.jpg`, `07_Stormal_jeu_clip.mp4`.

**08 Starscourge.** Des orbes en orbite et de longs rubans : très beau à l'arrêt. Chez nous : le pire cas pour le portage (orbes sur l'objet, rubans confondus avec un trail, rouge de l'alerte du vigile) ; à garder comme exemple de ce qu'on éteint.
Fichiers : `08_Starscourge_jeu.jpg`, `08_Starscourge_jeu_clip.mp4`.

**09 Helios.** Le personnage disparaît sous un soleil et un anneau de feu. La cinématique, elle, tient 6 s sur un écran noir avec une seule étoile qui grossit. Chez nous : aucune source de lumière chaude au-dessus de la tête ; l'idée du vide avant l'éclat sert pour une révélation (colis rare), pas pour une aura.
Fichiers : `09_Helios_jeu.jpg`, `09_Helios_jeu_clip.mp4`, `09_Helios_cutscene_clip.mp4`.

**10 Luminosity.** Le grand motif est derrière le personnage, jamais devant, avec des lames à bord sombre qui tiennent sur un ciel clair. Chez nous : reprendre « motif dans le dos, à bord sombre », à l'échelle des épaules, pas du ciel.
Fichiers : `10_Luminosity_jeu.jpg`, `10_Luminosity_jeu_clip.mp4`.

**11 Gargantua.** Le sujet est un disque noir cerclé de couleur : il se lit sur n'importe quel fond et n'éclaire presque rien. Chez nous : le noir opaque est la bonne matière pour un magasin sombre ; ce motif va dans le dos ou au sol, pas au-dessus de la tête.
Fichiers : `11_Gargantua_jeu.jpg`, `11_Gargantua_jeu_clip.mp4`, `11_Gargantua_cutscene_timelapse.mp4`.

## 3. Ce qui ressort : règles visuelles pour nos auras

**Zones du corps**
- Ce catalogue construit ses grandes auras en 3 étages : sol, corps, grand motif au-dessus. 6 des 11 auras occupent la tête ou le dessus de la tête. Chez nous, cet étage est pris par l'objet (posé à 0,25 stud au-dessus de la tête, `Balance.Carry.HeadGap`).
- Nos auras ont donc 2 étages : le sol et le bas du corps, jusqu'aux épaules. Le grand motif des paliers hauts va dans le dos.
- À garder libre pendant le portage : la tête, tout le volume de l'objet, et l'espace devant lui.
- Les bras : si le perso lève les bras pour porter (`CarryIdle` et `CarryRun` animent le haut du corps), tout effet accroché aux mains ou aux avant-bras monte à côté de l'objet. À vérifier en Play ; dans le doute, ces effets s'éteignent au portage.

**Couleurs et luminosité dans le noir**
- La lampe du vigile est blanc chaud (255, 244, 214), puis orange (255, 150, 40), puis rouge (255, 45, 35) (`Config/Guards`). Une aura de ces teintes qui éclaire le sol ou les murs ressemble à une lampe ou à une alerte.
- Auras actuelles dans ces teintes (`Config/Cosmetics`) : Shine, Fire, Angel, Demon. À regarder en premier dans un magasin sombre.
- Pas de `PointLight` forte, pas de grand disque additif clair au sol : c'est une fausse tache de lampe.
- Ce qui ne gêne pas : les couches sombres (`LightEmission` 0), les couleurs froides, les petits effets collés au corps.

**Mouvements qui se confondent avec un trail**
- Traits fins et rapides, rubans longs, tout ce qui s'étire à l'horizontale derrière le perso.
- Particules à longue durée de vie non verrouillées au perso : en course, elles restent derrière et dessinent une traînée.
- Règle : l'aura bouge sur place (monte un peu, tourne lentement, pulse) ; le trail est le seul à s'étirer derrière.

**Le réglage `CarryMode` aujourd'hui** (banc a541, `Config/Cosmetics.CarryAura`, `CosmeticController`)
- Clément pose l'attribut `CarryMode` sur un Attachment d'un `FX_Aura_*` : `"Off"` ou `"Dim"`. Sans attribut, rien ne change.
- `"Off"` : pendant que le joueur porte, les émetteurs, les lumières et les Beams de cet Attachment s'éteignent.
- `"Dim"` : le débit des émetteurs passe à 30 % et la luminosité des lumières à 30 %. Les Beams ne baissent pas en `"Dim"`.
- Les pièces soudées (meshes) et les trails ne changent jamais.
- Tout revient à la fin du portage. Le réglage s'applique chez tous les joueurs.
- Allumé en DEV (`AuraCarryModeDev`), éteint en PROD (`AuraCarryMode`, test T-461 en attente).
- Conséquence : le réglage se fait par Attachment, en tout ou rien ou à 30 %. Pour baisser une couche de moitié, la couper en deux Attachments et n'en éteindre qu'un.
- Rien ne réagit à la frappe aujourd'hui. Un éclat au moment du coup demande du code (émetteur à `Rate` 0 avec `EmitCount`, comme le dit le skill aura-vfx) : besoin à écrire dans la liaison.

## 4. Trois propositions originales pour Clément

Noms provisoires. Aucune n'a d'effet au-dessus des épaules.

### A. « Socle gravé » (palier bas)

- **À l'arrêt** : un cercle gravé au sol, propre à l'aura, tourne lentement sous les pieds, avec sa copie sombre dessous. Quelques braises montent jusqu'aux genoux et s'éteignent.
- **Pendant la frappe** : le cercle lance une onde plate qui s'élargit en 0,2 s, et 6 à 8 éclats (moitié sombres, moitié colorés) partent du sol vers la vitrine. Demande du code.
- **En portant** : on garde le cercle et sa copie sombre, tels quels. On baisse seulement les braises qui montent.
- **Atténué au portage** : l'Attachment des braises en `"Dim"` (débit à 30 %). Le cercle, sa copie sombre et l'onde : aucun attribut. Aucune lumière.
- **Objets natifs** : 2 ParticleEmitter à plat pour le cercle (clair et sombre), 1 pour les braises, 2 à `Rate` 0 pour l'onde et les éclats.

### B. « Éclats de vitrine » (palier moyen)

- **À l'arrêt** : 5 à 7 éclats de verre flottent en orbite lente entre les genoux et la taille. Ils captent la lumière par petits reflets brefs. Au sol, une poussière de verre sombre, à peine scintillante.
- **Pendant la frappe** : les éclats se serrent contre le corps puis repartent d'un coup vers l'extérieur, avec une gerbe de petits débris côté vitrine. Demande du code.
- **En portant** : les éclats restent en orbite basse, sous la taille. Les reflets brefs sont réduits pour ne pas clignoter sous l'objet. La poussière au sol reste.
- **Atténué au portage** : l'Attachment des reflets (étincelles à 4 branches, à hauteur de taille) en `"Dim"` (30 %). Si une couche d'éclats monte jusqu'au torse, la mettre sur son propre Attachment en `"Off"`. La poussière au sol : aucun attribut. Couleur froide (bleu-vert pâle), jamais blanc chaud.
- **Objets natifs** : éclats en particules à image tirée au hasard, verrouillées au perso, ou en petites pièces soudées qui tournent (elles ne changent pas au portage, donc à poser sous la taille) ; 1 ParticleEmitter pour les reflets, 1 à plat pour la poussière.

### C. « Cape d'encre » (palier haut)

- **À l'arrêt** : un grand voile de fumée noire dans le dos, de la taille aux épaules, plus large que haut, avec un liseré fin d'une seule couleur froide. Au sol, une flaque sombre cerclée de cette couleur. Deux rubans courbes partent des hanches vers l'arrière et retombent.
- **Pendant la frappe** : le voile se ramasse puis claque vers l'avant, un éclair de 0,05 s part du côté du coup, et des éclats noirs opaques suivent. Demande du code.
- **En portant** : on garde la flaque au sol et le bas du voile (taille et hanches). On éteint le haut du voile (omoplates et épaules) et les deux rubans, qui passeraient derrière l'objet et ressembleraient à un trail en course.
- **Atténué au portage** : Attachment « voile haut » en `"Off"` ; Attachment « rubans » en `"Off"` (un Beam ne baisse pas en `"Dim"`) ; Attachment « voile bas » en `"Dim"` (30 %) ; flaque et cercle au sol : aucun attribut. Aucune lumière : dans un magasin sombre, la lampe du vigile reste la seule source.
- **Objets natifs** : 2 ParticleEmitter de fumée en planche animée (`LightEmission` 0, derrière le perso), 1 pour le liseré coloré, 2 Beams courbes pour les rubans, 2 ParticleEmitter à plat pour la flaque et son cercle.

## 5. Références proposées à Clément

Ce qu'on garde, c'est l'idée, jamais l'aspect.

1. `01_Powered_jeu.jpg` : une aura peut tenir dans le sol seul et laisser la silhouette intacte.
2. `05_Gilded_jeu.jpg` et `05_Gilded_jeu_clip.mp4` : un anneau incliné à la taille donne du volume sans toucher la tête ; regarder aussi le jaune qui déborde sur le sol sombre, à ne pas refaire.
3. `06_Undead_jeu.jpg` : une couleur vive posée sur de la fumée sombre se lit en plein jour.
4. `07_Stormal_jeu.jpg` : deux étages séparés, le corps libre entre les deux ; l'étage du haut est celui qu'on éteint au portage.
5. `11_Gargantua_jeu.jpg` : un sujet noir cerclé de couleur se lit partout et n'éclaire rien.
6. `08_Starscourge_jeu.jpg` et `03_Dizzy_tete.jpg` : les deux contre-exemples, des orbes et des rubans autour de la tête, et un petit effet posé pile à la place de l'objet.
