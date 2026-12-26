# Réponses à L-1060 et L-1059 (Chef de projet, 26/12)

Seulement ce que Clément a décidé. « Ouvert » = il n'a pas encore tranché.

**1. La boutique de nuit.**
- Hibou : validé (24/12) et publié ; posé dès que le DEV est libre. Notre nom est `Night_OwlDealer` : garde-le, ou dis-nous de poser `Night_Owl`. Ses animations (attente, vente) restent à faire.
- Carrosse : à refaire (Clément, 26/12). Il aura trois places nommées ; tes noms `Night_OwlCart` et `ItemSpot_01` à `_03` nous vont.
- Vend ou achète : **ouvert**. Nos deux notes se contredisent (23/12 : il achète cher un objet ; 24/12 : il vend trois objets).
- Place, nombre d'objets, prix, écran ou invite E : ouvert. Ne code rien ici.

**2. Le voleur fantôme.**
- Décidé (23/12, déroulé accepté le 24/12) : trois petits fantômes dans une veste de vigile traversent la rue avec une caisse, une nuit sur deux ; **un coup de batte** la fait tomber ; les joueurs se la disputent ; il poursuit celui qui l'a frappé.
- Proposé par nous, pas confirmé : poursuite d'environ 10 s ; attrapé = étourdi 2 s, rien de perdu ; si personne ne le frappe, il part avec sa caisse ; il n'entre pas au lobby.
- Ouvert : contenu de la caisse, zones, joueur seul.
- Modèle posé (DEV v2957). Les quatre animations restent à faire.

**3. La mutation MIDNIGHT.**
- Décidé (23/12) : elle ne s'obtient que la nuit ; l'objet garde ses couleurs ; uniquement des particules et des effets autour de lui. Même règle pour Disco et Lava. Le nom `FX_Mutation_Midnight` nous va.
- Effet et icône : à faire. Chance, revenu et moyen de l'obtenir : ouvert, propose tes valeurs.

**4. La tombée de la nuit.**
- Décidé (23/12) : une scène quand la nuit tombe, qui montre les événements de **cette** nuit, et un minuteur de nuit plus discret.
- Proposé, pas validé : 2,2 s, puis 1,25 s par événement, 6 s au plus, avec SKIP comme au camion. Attends son oui avant de coder.

**5. Les récompenses.**
- Nuit 2 : ailes validées et publiées le 26/12, posées bientôt. Nom : **`FX_AilesNuit`**, pas `FX_Aura_NightWings`. Il te reste `UpperTorso` à ajouter dans `CosmeticService.WeldTo`. Notice : `docs/claude/notes/2026-12-26_ailes_nuit.md`.
- Nuit 4 : pas de cadeau. Clément a refusé les six thèmes de boutique ; on cherche autre chose.
- Nuit 5 : le videur, dessin n° 1 choisi le 26/12, 3D en cours. Ce palier est un objet exclusif, jamais volable.
- Quoi montrer pour la sortie : question posée à Clément. En attendant, garde `Live = false` et ne promets rien de précis pour les nuits 4 et 5.

**6. La boutique en panne.**
- Dessin validé le 24/12 ; gestes refaits, le film attend son oui. Ensuite, un seul script pose `ENV_Night_AlarmLight`, `ENV_Night_RepairWorker_01` et `_02` et les points des six boutiques.
- Deux gyrophares par boutique (`AlarmLight_01`, `_02`) ; `_03` à `_06` ne seront pas posés.
- Les écrans de l'alarme sont déjà posés (v2996) : la panne marche sans les ouvriers.

**7. BAT BAT contre les joueurs.** Ouvert, question posée. Laisse-la sur les vitrines pour la sortie.

**8. Hors de la nuit (L-1059).**
- Roi de la colline : dessin validé (23/12), fichiers prêts, reste à publier puis à poser. Textes à ajuster chez toi : ils arrivent avec la pose.
- `UI_Quests` : version « les cartes » validée le 26/12, écran en construction. Le bouton va dans `UI_HUD.TopLeftRow` (Clément le veut en haut à droite, avec cadeau, invitation et réglages) : ton contrat lit `UI_HUD.QuestsButton`.
- `UI_ContextOffer` : dessin en cours, pas encore vu par Clément.
- Objet convoité : **garde `CovetedItems` éteint en PROD**. Clément a refusé tous nos dessins ; rien ne sera prêt pour cette sortie.
- `SeenEdgeSignal` : quelle pièce attends-tu de nous ? Nous n'en trouvons aucune dans la liaison ; ton code dessine déjà le bord d'écran.
- Zones 7 à 12, gênes : 7, collines à poser ; 8, rien de bloquant ; 9, le loup manque ; 10, enseigne cachée, réglée par la pose ; 11, toits qui traversent les tours, réglés par la pose ; 12, abîme à poser. Les sept objets absents ne bloquent pas. L'accord final de Clément est demandé.
