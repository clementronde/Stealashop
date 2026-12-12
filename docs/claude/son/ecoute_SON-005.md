# Séance d'écoute n° 3 : les sons de l'ouverture du colis (LAB, Edit, sans Play)

Clément, ce sont les sons de l'ouverture que tu as validée le 10/12 (le colis qui grandit, le compteur qui monte, 100, 1 000, COLOSSAL!). Il y en a cinq. Pour chacun, trois candidats à l'aveugle (A, B, C). Rien d'aigu, un seul son par geste, la montée passe par le volume et jamais par une note qui monte.

**Comment.** L'exécutant colle le script `tools/clement/ecoute_son005.luau` dans le LAB, lance `_G.SON005_MESURER_TOUT()` (2 minutes, rien ne s'entend), puis te donne la main. Pour chaque moment : `_G.SON005_AVEUGLE(n)` joue A, B, C ; tu donnes ta lettre (ou « rien »), puis l'exécutant lance `_G.SON005_REVELER()` pour noter le candidat. Tu peux réécouter le même tirage avec `_G.SON005_REJOUER(n)`, autant de fois que tu veux.

**Dans cet ordre :**

1. **Tu arraches le couvercle du colis.** Le couvercle cède d'un coup, puis le colis commence à grandir. Un seul coup de bois sec, comme un couvercle qu'on arrache.
2. **Le poids grossit, étape par étape.** Cinq étapes de suite : le chiffre bondit et l'objet fait le ressort. Le son est le même à chaque étape ; il est plus doux au début et plus fort à la fin (c'est le volume qui monte, pas la hauteur).
3. **Le chiffre bute juste avant 100 (puis avant 1 000).** L'objet vibre sur place pendant un quart de seconde. Le son se coupe net quand le chiffre rond claque. Tu peux répondre « rien » si le silence te plaît mieux.
4. **Le chiffre rond claque : 100, puis 1 000.** Flash et étoiles. Un coup grave et court, plus fort pour 1 000.
5. **Le mot de taille tombe : COLOSSAL!** Le plus gros moment de la séquence : un coup très grave avec une longue queue.

**À la fin**, quand tu as un favori par moment, l'exécutant lance `_G.SON005_ENCHAINEMENT(k1,k2,k3,k4,k5)` avec tes cinq numéros : toute la séquence d'un trait (couvercle, trois étapes, blocage, 100, deux étapes, blocage, 1 000, COLOSSAL!). Dis si un son couvre les autres ou si deux se ressemblent trop.

**Ce que je n'ai pas mis, et pourquoi** (dis-moi si tu en veux un) : la montée de rareté (la note de palier de l'ouverture existe déjà et tu l'as validée), la révélation de l'objet (trois sons y jouent déjà), les éclairs, le halo or, les flashs, la caméra qui tourne.

**Réponse attendue**, sur une ligne, par exemple : `1-B · 2-A · 3-rien · 4-C · 5-A`. Si aucun ne va pour un moment, dis un mot (« trop aigu », « pas un couvercle »…).
