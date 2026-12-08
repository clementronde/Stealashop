# Fiche son : clip de référence de Cantin (08/12), jeu Roblox de tir sur animaux

- **Source** (non modifiée) : `C:\Users\ironi\Videos\Desktop\Desktop 2026.12.08 - 17.35.46.02.mp4`. 56,2 s, 2560 × 1440 à 60 i/s, AAC stéréo 48 kHz. Son et image calés (début des deux pistes à 0).
- **Jeu filmé** : un « Steal a … » de tir. Le joueur passe en mode visée, tire sur un renard, un dé multiplie sa chance (x6), un œuf sort, éclot, puis il rentre à sa parcelle, s'entraîne sur un mannequin et ouvre des fenêtres (Mes animaux, Boutique, Portée).
- **Méthode** : spectres (`showspectrumpic`), niveaux par tranches de 10 et 50 ms, flux spectral, séparation milieu / côtés (les sons d'effet sont mono et centrés, la musique est stéréo), position gauche / droite, images à 10 et 30 i/s aux mêmes instants.
- **Je n'entends rien.** Toute nature de son (cloche, bloop, whoosh…) est **déduite du spectre**. Les extraits à écouter pour vérifier sont dans `…\son-clip\ecoute\` (liste en section 8).
- Niveaux : « pic » = RMS sur 50 ms, en dBFS, voie milieu. Référence « 0 » = le son le plus fort du clip (l'impact, −9,5 dB).

## 0. En bref

1. **Chaque action d'interface et chaque temps d'une récompense a son son** : 5 ouvertures de fenêtre sur 5 (plus la notification), 4 fermetures sur 4, 21 tirs sur 21, un bip toutes les 1 à 2 lettres du texte, et les 18 temps visuels de la séquence de chance (plus le clic final).
2. **Le même son pour la même action** : les 5 ouvertures sont le même son (845 à 863 Hz), les 4 fermetures aussi (1,40 à 1,47 kHz). Le joueur apprend les sons.
3. **La musique bouge avec l'action** : elle monte de 9 dB en mode visée. Au tir, elle est coupée net, puis revient baissée de 10 dB et étouffée pendant toute la séquence de chance. Elle disparaît presque pendant l'œuf, puis revient.
4. **Des silences avant les gros coups** : 10 ms de coupure totale au tir, 100 ms de quasi-silence (−45 dB) avant l'éclosion.
5. **Rien quand on marche** : pas de bruits de pas audibles, pas d'ambiance, pas de son sur le compteur d'argent. Le son est là où le joueur regarde.

## 1. Chronologie des sons

Registre : grave < 250 Hz, médium 250 Hz à 2 kHz, aigu > 2 kHz. 2D = mono centré (son d'interface) ; 3D = placé dans le monde (écart gauche / droite mesuré).

| # | t (s) | Durée | Action à l'image | Nature probable | Registre | Pic (dB) / écart au plus fort | 2D/3D |
|---|---|---|---|---|---|---|---|
| 1 | 0 → 2,3 | — | course au hub | musique seule ; clics aigus à peine présents (≈ 1,5/s, −30 dB) : bruits de pas ou tirs lointains, inaudibles en jeu | aigu | ≈ −30 / −20 | ? |
| 2 | 2,30 → 2,53 | 0,2 s | écran noir, cinématique du mode visée | la musique du hub s'arrête ; à 2,53 une autre boucle démarre, plus forte | — | musique +9 dB | stéréo |
| 3 | 2,97 | ? | le perso tire en l'air (cinématique) | attaque large bande, noyée dans la musique (peut-être la détonation) | large | −15 (incertain) | en partie mono |
| 4 | 6,385 → 6,62 | 10 ms + 0,22 s | **tir réel** (flash blanc, ralenti) | **coupure totale de 10 ms** (côtés à −103 dB), puis « piou » qui descend de 2,2 kHz à 0,7 kHz | médium-aigu | −15,2 / −5,7 | 2D |
| 5 | 6,67 · 6,75 · 6,82 | 0,5 s chacune | « Chance x1 » s'affiche | 3 notes de cloche (2,56 · 2,30 · 2,85 kHz, partiels × 2,6) à 80 ms d'écart | aigu | −21,1 / −11,6 | 2D |
| 6 | 7,24 | 60 ms | le dé apparaît | pop court | médium | −24,2 / −14,7 | 2D |
| 7 | 7,99 | 30 ms | le dé tombe sur 6, « x6 » | clic sec | large | −23,6 / −14,1 | 2D |
| 8 | 8,56 → 8,93 | 0,37 s | flash vert, « x6 » grossit | coup grave + **gamme de do majeur qui monte**, 8 notes de 45 ms (do5 523 Hz → do6 1 047 Hz) | médium | −20,0 / −10,5 | 2D |
| 9 | 8,93 → 9,55 | 0,6 s | « x6 » tenu | accord de do majeur tenu (do, sol, do, mi, sol + harmoniques) | médium-aigu | (dans #8) | 2D |
| 10 | 9,58 | 0,09 + 0,35 s | « x6 » rejoint « Chance x6 », flash rose | whoosh qui monte (0,9 → 2,5 kHz) + **boum grave** tenu | grave + médium | −18,1 / −8,6 | 2D |
| 11 | 10,07 → 10,57 | 0,5 s | la balle vole vers le renard | **riser** : sifflet qui monte de 1,4 à 3,5 kHz jusqu'à l'impact | aigu | −23,6 / −14,1 | 2D |
| 12 | 10,575 | 0,35 s | **impact** sur le renard | coup large bande (80 Hz à 12 kHz) + grave + scintillement ; la musique repasse en plein spectre | large | **−9,5 / 0** (le plus fort) | 2D |
| 13 | 11,20 | 0,25 s | nuage « pouf » | whoosh (zip qui monte 0,7 → 4 kHz, grave qui descend 230 → 100 Hz) | large | −17,8 / −8,3 | 2D |
| 14 | 11,83 | 30 ms | l'œuf « [1 dans 5] » apparaît | pop / clic | aigu | −25,1 / −15,6 | 2D |
| 15 | 12,56 → 12,76 | 0,2 s | l'œuf se pose, rayons | coup grave + petit arpège qui monte (≈ 560 → 1 350 Hz, 4 ou 5 notes) | grave + médium | −14,5 / −5 | 2D |
| 16 | 12,70 · 13,13 · 13,55 · 13,94 | 60 à 80 ms | **4 secousses** de l'œuf | pop vers 600 Hz (590 à 660 Hz) + petits scintillements aigus ; écarts 0,43 · 0,42 · 0,39 s ; **de plus en plus fort** (−14,5 · −16,3 · −11,4 · −11,7) | médium | −11,4 / −2 (la plus forte) | 3D (droite +3,6 dB) |
| 17 | 14,08 → 14,18 | 0,1 s | flash blanc (14,13) | **quasi-silence** (−42 à −52 dB) | — | ≈ 20 dB sous le fond | — |
| 18 | 14,19 → 15,3 | 1,1 s | l'animal sort de l'œuf | **accord brillant** arpégé (0,75 à 3,1 kHz) + grave, longue tenue | large | −12,8 / −3,3 | en partie 3D |
| 19 | 15,20 → 15,33 | 3 × 20 ms | le nom « Renard » s'écrit | bips de texte | aigu (1,8 à 2,2 kHz) | −21,9 / −12,4 | 2D |
| 20 | 15,42 | 30 ms | clic « Cliquer pour continuer » | clic sec ; puis fondu au noir, musique coupée (15,5 → 16,0) | large | −19,2 / −9,7 | 2D |
| 21 | 15,87 | — | retour à la parcelle (image à 16,0) | un autre morceau démarre d'un coup, 0,1 s avant l'image | — | musique −24 dB RMS | stéréo |
| 22 | 17,3 | — | l'animal est posé dans la parcelle | **rien de distinct** | — | — | — |
| 23 | 19,6 | — | entrée dans le mode mannequin (bouton QUITTER) | **rien de distinct** | — | — | — |
| 24 | 21,54 → 30,06 | ≈ 0,1 s chacun | **21 tirs** sur le mannequin, 2 par s (4 par s sous « x2 », 27,06 → 28,53), Portée +1 à chaque tir | claquement (bruit 2,5 à 12 kHz, 25 ms) + « bloop » (≈ 450 à 600 Hz, 70 ms) | aigu + médium | −17,0 à −20,4 / −7,5 à −11 | 3D (droite +3,5 dB) |
| 25 | 26,8 → 26,9 | ? | bulle « x2 » cliquée, perso violet | petit son peu visible (incertain) | médium | −17,3 / −7,8 | ? |
| 26 | 30,43 | 20 ms | clic QUITTER | tic (1,9 à 2,3 kHz) | aigu | −17,9 / −8,4 | 2D |
| 27 | 33,42 → 33,92 | 0,5 s | le Yéti refuse l'entrée du portail | **musique coupée**, puis un autre morceau | — | −35,6 dB RMS | — |
| 28 | 33,57 → 35,2 | 20 ms chacun, ≈ 20/s | « Brrr ! Revenez quand votre… » s'écrit | **bips de texte**, 2 hauteurs en alternance (≈ 1,15 et 1,8 kHz), un bip toutes les 1 à 2 lettres | médium-aigu | −28,3 / −18,8 | 2D |
| 29 | 37,45 + 37,51 | 0,18 s | le mannequin change (débloqué) | bip qui monte (1,3 → 2,2 kHz) + « bwoop » qui descend (800 → 300 Hz) | médium | −21,6 / −12,1 | 2D |
| 30 | 37,83 | 0,18 s | notification « Nouveau mannequin débloqué » | **le même son que l'ouverture des fenêtres** | médium | −17,0 / −7,5 | 2D |
| 31 | 41,13 | 0,35 s | **achat** (le panneau 8 > 10 passe à 10 > 12) | coup grave (80 à 150 Hz) + note vers 1,2 kHz + éclat aigu (5 à 8 kHz) | grave + aigu | −18,1 / −8,6 | 2D |
| 32 | 41,50 → 41,97 | 6 × 60 ms | rien de visible (caméra qui tourne vers la parcelle) | 6 « pops » rapides (≈ 12/s) : grave qui descend + petit chirp qui monte ; source inconnue | médium | −18,4 / −8,9 | ? |
| 33 | 46,27 · 48,58 · 51,02 · 52,27 · 52,68 | ≈ 0,2 s | **ouverture** de Mes animaux, Boutique, Portée (× 3) | « bloop » en arche (860 Hz → 1,3 kHz → 300 Hz en 0,1 s) + tic (2,2 kHz, 20 ms) + petit zip qui monte (80 Hz → 2,2 kHz, 60 ms) | médium | −14,7 à −18,2 / −5 à −9 | 2D |
| 34 | 47,675 · 49,83 · 52,15 · 52,58 | 30 ms | **fermeture** des mêmes fenêtres | tic sec à 2 notes (1,4 + 2,1 kHz) | médium-aigu | −19,8 à −23,8 / −10 à −14 | 2D (corrélation 0,99) |
| 35 | 52,90 → 53,10 | 0,2 s | rien | musique coupée, un autre morceau démarre | — | −42 dB RMS | — |
| 36 | 54,5 | — | tir libre (fumée) | rien d'audible | — | — | — |

**Calage image / son** (images à 30 i/s) :

| Moment | Image | Son | Écart |
|---|---|---|---|
| Ouverture de Mes animaux | 1re image du panneau 46,233 | 46,27 | +35 ms |
| Notification | 37,767 → 37,80 | 37,83 | +30 à +60 ms |
| Achat | le panneau change à 41,067 | 41,13 | +60 ms |
| Mannequin qui change | 37,467 | 37,45 | ≈ 0 |
| Impact | contact 10,467, éclat 10,567 | 10,575 | sur l'éclat (+110 ms après le contact) |
| Éclosion | flash blanc 14,133 | silence dès 14,08, accord à 14,19 | silence 50 ms avant le flash, accord 60 ms après, quand l'animal apparaît |
| Fermeture | clic ≈ 47,43, panneau sorti 47,60 | 47,675 | à la fin du glissement (+0,25 s après le clic) |

Images : `C:\Users\ironi\AppData\Local\Temp\claude\s\374669348226\scratchpad\son-clip\spec\frise_sons_annotee.png` (tout le clip, annoté).

## 2. Couches permanentes

**Musique : présente tout le temps**, sauf trois coupures voulues. C'est la couche la plus forte en continu.

| Passage | Niveau RMS (milieu) | Ce qui change |
|---|---|---|
| Hub, course (0 → 2,2) | −27,5 dB | morceau A, ≈ 100 BPM |
| Mode visée (2,6 → 6,3) | **−18,8 dB (+9 dB)** | autre boucle, plus dense, surtout mono, nappe tenue vers 500 Hz |
| Ralenti de la balle (6,4 → 10,5) | **−29 dB (−10 dB)** | coupée net au tir, puis revient **étouffée** : coupe-haut qui descend de ≈ 6 kHz à ≈ 2 kHz en ≈ 1 s, puis reste sourde jusqu'à l'impact |
| Œuf (11,3 → 14,1) | côtés à −34 à −40 dB (contre −26 ailleurs) | la musique a presque disparu : seuls les sons de l'œuf restent |
| Fondu au noir (15,5 → 16,0) | ≈ −30 dB | coupée |
| Parcelle et mannequin (16 → 33,4) | −24 dB | morceau B, ≈ 120 BPM ; démarre d'un coup (en moins de 50 ms), 0,1 s avant le retour de l'image |
| Coupures 33,42 → 33,92 et 52,90 → 53,10 | −36 et −42 dB | changement de morceau, 0,5 s puis 0,2 s de blanc ; le morceau suivant part d'un coup, sans fondu |
| Hub (34 → 56) | −21,5 à −26 dB | morceaux C et D |

- **Ambiance de fond** (vent, oiseaux, foule) : aucune audible. S'il y en a une, elle est sous la musique.
- **Pas** : aucun pas net. Au mieux des clics à −30 dB, à plus de 20 dB sous la musique.
- **Mix** : −17,7 LUFS intégrés, plage dynamique 3,7 LU, crête à −1 dBFS. Le mix est très régulier, il ne « respire » que par les coupures voulues.

Image : `C:\Users\ironi\AppData\Local\Temp\claude\s\374669348226\scratchpad\son-clip\spec\side_full.png` (voie des côtés ≈ la musique seule : on voit les 4 morceaux, l'étouffement du ralenti et les coupures).

## 3. Densité

| Passage | Durée | Sons d'effet distincts | Rythme |
|---|---|---|---|
| Séquence de chance, du tir au clic (6,38 → 15,45) | 9,1 s | 22 (≈ 36 en comptant notes et bips) | **≈ 2,4/s** (≈ 145/min) |
| Entraînement au mannequin (19,6 → 30,4) | 10,8 s | 23 (21 tirs, bulle, QUITTER) | **2/s**, 4/s sous « x2 » |
| Hub et fenêtres (30,4 → 56) | 25,6 s | 14 (+ ≈ 30 bips de dialogue) | ≈ 0,5/s |
| Marche (≈ 16 s en tout) | 16 s | 0 | 0 |
| **Tout le clip** | 56 s | **≈ 60** (≈ 100 en comptant notes et bips) | **≈ 65/min** (≈ 107/min) |

**Ont toujours un son, même petit** : ouvrir une fenêtre (5/5, plus la notification), la fermer (4/4, plus QUITTER), chaque tir au mannequin (21/21), le texte qui s'écrit (un bip toutes les 1 à 2 lettres), chaque temps de la séquence de chance (18 temps visuels, 18 sons), l'achat, le déblocage, le clic « continuer ».

**N'ont pas de son** : courir ou marcher, poser l'animal dans la parcelle (17,3 s), le compteur d'argent et les $/s, l'entrée dans le mode mannequin, le survol des boutons (aucun son de survol détecté), un tir libre au hub (54,5 s).

**Sons en série** :
- ouvertures : le même son à chaque fois (861 Hz ±2 %), sans hasard de hauteur ; fermetures aussi (1,40 à 1,47 kHz) ;
- tirs : le même son, au même niveau que la musique, parfois à peine au-dessus (émergence de +1 à +9 dB). Je ne peux pas dire si la hauteur varie, car la musique joue dans la même zone : **à écouter** ;
- secousses de l'œuf : même hauteur, mais **plus fortes** (+3 dB du 1er au 4e) et **plus rapprochées** (0,43 → 0,39 s) ;
- gamme du « x6 » : **la seule série qui monte** (8 notes, do5 → do6), réservée au moment rare ;
- cloches de « Chance x1 » : 3 notes pas dans l'ordre (2,56 · 2,30 · 2,85 kHz), un scintillement plutôt qu'une montée ;
- bips de texte : 2 hauteurs en alternance pour éviter la mitraillette.

## 4. Hiérarchie des volumes

| Rang | Son | Pic (dB) | Écart au plus fort |
|---|---|---|---|
| 1 | Impact de la balle | −9,5 | 0 |
| 2 | Secousses 3 et 4 de l'œuf | −11,4 · −11,7 | −2 |
| 3 | Éclosion (accord de 1,1 s : le plus « gros » perçu) | −12,8 | −3 |
| 4 | Œuf qui se pose + 1re secousse | −14,5 | −5 |
| 5 | Ouvertures de fenêtre | −14,7 à −18,2 | −5 à −9 |
| 6 | « Piou » du tir réel | −15,2 | −6 |
| 7 | Tirs au mannequin | −17,0 à −20,4 | −7,5 à −11 |
| 8 | Notification, achat, whoosh du x6, pouf | −17 à −18 | −8 à −9 |
| 9 | Clics « continuer » et QUITTER | −18 à −19 | −9 à −10 |
| 10 | Gamme du x6 | −20,0 | −10,5 |
| 11 | Fermetures | −19,8 à −23,8 | −10 à −14 |
| 12 | Cloches x1, bip de déblocage, nom écrit | −21 à −22 | −12 |
| 13 | Dé, riser, pop de l'œuf | −23,6 à −25,1 | −14 à −16 |
| 14 | Bips de dialogue | −28,3 | −19 |
| — | Musique (RMS) | −22 à −27 au hub, −19 en visée, −29 au ralenti | — |

- **Passent devant** : l'impact et l'œuf, à +13 à +28 dB au-dessus du fond, parce que la musique est baissée juste avant.
- **Restent discrets** : les fermetures (−5 dB sous les ouvertures), le texte (−11 dB sous les ouvertures), le dé.
- **Écarts clés** : impact contre ouverture de fenêtre ≈ 7 à 9 dB ; ouverture contre fermeture ≈ 4 à 6 dB ; ouverture contre bips de texte ≈ 11 dB. Les sons d'interface ne dépassent la musique que de +5 à +8 dB : ils ressortent par leur timbre (médium, centré, court), pas par leur force.

Images : `C:\Users\ironi\AppData\Local\Temp\claude\s\374669348226\scratchpad\son-clip\ana\plot_0.png` à `plot_3.png` (niveaux milieu / côtés, bandes, attaques, par tranches de 14 s).

## 5. Recettes : les 10 sons qui font le plus « jeu vivant »

À refaire avec **nos** sons, pris dans la bibliothèque Roblox sous licence (ProSoundEffects, APMOfficial) ou fabriqués, jamais repris du jeu filmé. Quand une recette heurte une règle son de Clément (`docs/claude/agents_a_copier/vfx-son.md` : « un seul son par geste, PlaybackSpeed 1, rien d'aigu, pas de couches, pas de note qui monte »), je le dis : c'est alors une question (section 7), pas une consigne.

1. **Ouverture de fenêtre** (#33). *Chez eux* : un fichier de 0,2 s en 3 temps : bloop en arche (monte de 860 Hz à 1,3 kHz puis tombe à 300 Hz en 0,1 s), tic de 20 ms (2,2 kHz) à +80 ms, petit zip qui monte (80 Hz → 2,2 kHz en 60 ms) à +100 ms. Attaque nette, départ à moins de 40 ms de la 1re image. Même son pour toutes les fenêtres et pour les notifications. Il dépasse la musique de +5 à +8 dB. *Chez nous* : `UI_Open` (déjà joué par Motion.Open, `Config/UiMotion.Sounds.Open`). Un seul fichier déjà mixé respecte « un son par geste ». Le tic peut descendre vers 1,5 kHz pour « rien d'aigu ».
2. **Fermeture** (#34). *Chez eux* : un tic sec de 30 ms, 2 notes (1,4 + 2,1 kHz), 5 dB sous l'ouverture, joué quand le panneau a fini de sortir. *Chez nous* : `UI_Close`. C'est déjà le « clic court et sec façon clavier » que veut Clément ; à jouer à la fin du tween de fermeture.
3. **Coup répété** (#24). *Chez eux* : claquement (bruit 2,5 à 12 kHz, 25 ms) + corps court (≈ 500 Hz, 70 ms), placé en 3D sur l'arme, au niveau de la musique, 2 à 4 par seconde, un par coup sans exception. *Chez nous* : les coups d'arme sur la vitrine (`Weapons/<Id>_Hit`, SON-001) : un son par coup, en 3D, **pas plus fort que la musique**. Ce qui fait le « vivant », c'est la régularité, pas la force.
4. **Bips de texte** (#19, #28). *Chez eux* : bip de 20 ms toutes les 1 à 2 lettres (≈ 20/s), 2 hauteurs en alternance, 11 dB sous l'ouverture. *Chez nous* : bulles du vendeur et du vigile, textes du tuto, nom de l'objet qui sort du colis. Nouveau son à proposer (nom possible `UI_TextBlip`), plutôt grave (≈ 800 Hz à 1,2 kHz) pour rester « pas aigu ».
5. **Silence avant le gros coup** (#4, #17). *Chez eux* : tout coupe pendant 10 ms au tir, et pendant 100 ms (≈ −45 dB) juste avant l'éclosion, puis le gros son part. *Chez nous* : juste avant l'éclatement du colis (`Unbox_Burst`) et avant la casse de la vitrine. Pour Ironix : musique et sons d'ambiance à 0 en 0,03 s, le coup, puis retour en 0,5 s.
6. **Musique étouffée pendant la séquence** (section 2). *Chez eux* : au tir, musique −10 dB + coupe-haut qui descend de ≈ 6 kHz à ≈ 2 kHz en 1 s. Elle reste sourde jusqu'à l'impact, puis presque muette pendant l'œuf. *Chez nous* : pendant que le perso s'acharne sur le colis, jusqu'à la sortie de l'objet. Pour Ironix : sur le groupe de la musique, Volume × 0,32 (−10 dB) et un `EqualizerSoundEffect` HighGain −30 dB (au-dessus de 4 kHz), en tweens de 1 s ; ou, avec la nouvelle API audio, un `AudioFilter` passe-bas dont `Frequency` descend de 6 000 à 2 000 Hz en 1 s. Tout est rendu à la révélation. Rien de tel dans notre code aujourd'hui (aucun `EqualizerSoundEffect`, aucune baisse de musique trouvés dans `src/`).
7. **Montée puis impact** (#11, #12). *Chez eux* : sifflet de 0,5 s qui monte de 1,4 à 3,5 kHz et finit pile sur l'impact. L'impact est le son le plus fort du jeu (+7 à +9 dB au-dessus d'une ouverture de fenêtre), large bande avec un coup grave. *Chez nous* : la dernière demi-seconde avant l'éclatement du colis, puis l'éclatement. Pour rester « sans note qui monte » : un **souffle qui grossit** (bruit filtré qui s'ouvre) plutôt qu'un sifflet.
8. **Gamme + accord du multiplicateur** (#8 à #10). *Chez eux* : coup grave et flash, gamme de do majeur de 8 notes × 45 ms (do5 → do6), accord tenu 0,6 s, puis whoosh + boum quand le « x6 » rejoint son compteur. Une seule fois par séquence. *Chez nous* : le moment où la rareté du colis monte. **Contraire à « pas de note qui monte »** (Clément l'a refusé pour les tics d'argent, L-299, et pour `Unbox_OddsTick`, L-386). Je ne le propose pas ; c'est la question 3.
9. **Secousses qui montent** (#16). *Chez eux* : 4 pops vers 600 Hz, en 3D sur l'œuf, plus forts vers la fin (+3 dB du 1er au 4e, le 2e un peu plus bas) et plus rapprochés (0,43 → 0,39 s), avec la musique presque coupée. *Chez nous* : déjà proche, car `Config/Unbox` fait monter le volume du cliquetis à chaque action (RattleVolumeStep 0,15, RattleMax 2). Il manque le rapprochement des derniers coups et la musique baissée (recette 6).
10. **Révélation** (#17 à #20). *Chez eux* : 100 ms de silence, flash blanc, puis un accord brillant de 1,1 s (3 dB sous l'impact). Le nom s'écrit avec des bips, un clic sec pour continuer, puis la musique revient. *Chez nous* : la sortie de l'objet du colis (RevealController) : même ordre, silence, accord, nom écrit (recette 4), clic.

**Aussi relevé** : l'achat (#31) = coup grave de 0,3 s + note médium + éclat aigu, 60 ms après le changement à l'image (chez nous : achat d'arme ou amélioration) ; la musique change d'un coup à chaque phase, sur un noir ou un cut, sans fondu (chez nous, `Config/Music` prévoit des fondus de 2 s, et de 0,25 s pour les musiques de tension).

## 6. Ce qui fait « pro » chez eux, et ce qui ferait « IA » chez nous

**Pro chez eux** :
- un son par **type** d'action, toujours le même, ce qui fait une grammaire sonore : ouvrir, fermer, gagner, frapper ;
- chaque temps visuel a son son, calé de 0 à 75 ms après l'image qui compte (l'éclat, l'apparition, la fin du glissement) ;
- des **contrastes** : coupures, musique qui s'efface avant les gros moments, puis revient ;
- une hiérarchie nette (impact > œuf > fenêtres > tirs > fermetures > texte) et des sons courts : 20 à 250 ms, sauf les récompenses (0,6 à 1,1 s) ;
- de la retenue : rien sur la marche ni sur l'argent qui tourne ;
- l'interface et les récompenses en 2D (centrées, nettes), le monde en 3D (tirs, œuf).

**Ce qui ferait « IA » chez nous** (lu dans le code, pas écouté : aucune capture sonore de notre jeu ici) :
- des sons « facultatifs, muets s'ils manquent » (`Cash_Pad`, `Cash_Whoosh`, `Cash_Tick` sont des noms proposés dans `Config/UiMotion`) : risque de gestes sans son. Il faut vérifier en Studio lesquels existent ;
- aucune baisse ni aucun étouffement de la musique pendant l'ouverture du colis et la révélation ;
- nos règles « un seul son, rien d'aigu, pas de couches, pas de note qui monte » donnent un jeu plus sobre. Elles expliquent une bonne part de « ils ont beaucoup plus de sound design ». Chez eux, les récompenses sont justement composées, aiguës et montantes.

## 7. Questions (pour Cantin, puis Clément s'il le décide)

1. Ouverture des fenêtres : un son composé (bloop + tic + petit zip, dans un seul fichier de 0,2 s), ou on garde un clic sec ?
2. Pendant l'ouverture du colis, baisser la musique d'environ 10 dB et l'étouffer, puis la rendre à la sortie de l'objet ?
3. Une seule exception à « pas de note qui monte » pour le moment où la rareté monte (gamme courte + accord), ou on garde la règle partout ?
4. 0,1 s de silence juste avant l'éclatement du colis et avant la casse de la vitrine ?
5. Des bips de texte pour les bulles (vendeur, vigile, tuto) et pour le nom de l'objet révélé ?
6. On garde « rien quand on marche » (ni pas, ni ambiance), comme eux ?

## 8. À écouter (extraits du clip, WAV) et images clés

Extraits (dossier `C:\Users\ironi\AppData\Local\Temp\claude\s\374669348226\scratchpad\son-clip\ecoute\`) :
- `00_sequence_tir_complete_2.0-16.2.wav` : toute la séquence de chance ;
- `01_tir_coupure_ding_6.2-7.4.wav` · `02_gamme_x6_whoosh_8.3-10.0.wav` · `03_riser_impact_9.9-11.4.wav` · `04_oeuf_secousses_eclosion_clic_12.3-15.7.wav` ;
- `05_tirs_mannequin_21.3-24.3.wav` · `06_tirs_x2_26.5-28.8.wav` (hauteur des tirs : varie-t-elle ?) ;
- `07_dialogue_blips_33.2-35.4.wav` · `08_debloque_notification_37.2-38.3.wav` · `09_achat_pops_40.9-42.2.wav` (d'où viennent les 6 pops ?) ;
- `10_fenetres_ouvre_ferme_46.0-50.1.wav` · `11_portee_ouvre_ferme_50.8-53.3.wav`.

Images (dossier `C:\Users\ironi\AppData\Local\Temp\claude\s\374669348226\scratchpad\son-clip\`) :
- `spec\frise_sons_annotee.png` : tout le clip, annoté ; `spec\side_full.png` : la musique seule ;
- `zoom\Z19_ding_lin_6.35-7.4.png` : coupure, « piou », 3 cloches ;
- `zoom\Z18b_arpege_lin_8.5-9.05.png` : gamme do5 → do6 et accord ; `zoom\Z04_x6_8.4-10.0.png` : gamme, accord, whoosh + boum ;
- `zoom\Z05_balle_impact_9.9-11.1.png` : riser et impact ;
- `zoom\Z07_oeuf_secousses_12.4-14.1.png` · `zoom\Z08_eclosion_14.0-15.7.png` : secousses, silence, accord, nom, clic ;
- `zoom\tir_mannequin_21.9-23.1.png` : anatomie d'un tir ;
- `zoom\Z12a_ouverture_46.1-46.6.png` · `zoom\Z12b_fermeture_47.55-47.8.png` : ouverture et fermeture ;
- `zoom\Z13_dialogue_33.35-34.5.png` · `zoom\Z10_notif_37.3-38.2.png` · `zoom\Z11_achat_41.0-42.2.png` ;
- `ana\plot_0.png` à `plot_3.png` : niveaux ;
- `frames\vue_001.jpg` à `vue_010.jpg` (2 i/s), `frames\z_*.jpg` (10 i/s) ; calage à 30 i/s : `frames\f30_ouverture_46.1.jpg`, `f30_fermeture_47.35.jpg`, `f30_notif_37.3.jpg`, `f30_achat_40.95.jpg`, `f30_eclosion_13.95.jpg`, `f30_impact_10.35.jpg`.

Scripts de mesure (réutilisables) : `C:\Users\ironi\AppData\Local\Temp\claude\s\374669348226\scratchpad\son-scripts\` (`analyze.js` : enveloppes, attaques, tempo ; `levels.js` : pic et émergence ; `pan.js` : position stéréo ; `peakfreq.js` : hauteur).
