# Écran du cadeau du tuto, `UI_TutoReward` (L-1003, 22/12)

Statut : Codé · Vérifié auto (hors Studio) ; à jouer par Cantin (T-902). Rien publié, rien poussé.

## Ce qui change

- `src/client/Controllers/UI/TutoReward.luau` (neuf) : remplit, anime, ferme et remet l'écran de Clément. Rien au démarrage : `TutorialV4Controller` l'appelle à chaque passe.
- `TutorialV4Controller` : à l'indice du cadeau, la consigne en ligne se tait si l'écran s'en occupe ; écran ouvert, consigne, gestes et flèches sont coupés ; cadeau de la fin : le HUD revient dès la fermeture.
- `Config/Tutorial.V5.Reward` : durées et textes. `Contract/UI.luau` : `UI_TutoReward`, facultatif. `Features` : `TutoRewardScreen = false`, `TutoRewardScreenDev = true` ; `TutorialGiftMessage` doit être allumé.
- **Hors de ma liste** : `NotifyController` (`SetHold`), pour que « NEW RARITY! » et « Tomorrow: … » attendent la fermeture au lieu de s'afficher avec l'écran ou de se perdre. Jamais appelé si l'interrupteur est coupé.
- `TutorialService` et `TutorialV4.luau` : inchangés (don, verrou, sauvegarde, étapes).

## Quand

- `TutorialGiftEarly` allumé : à `TutorialGift` (premier encaissement), après le « +$X ». Coupé : à `TutorialComplete`, si l'objet est dans l'inventaire ; sinon « TUTORIAL COMPLETE! » en ligne, comme avant.
- Attend au plus 60 s : vol, poursuite, objet porté, indice de nuit, ouverture d'un colis, bandeau de `UI_Escape`, Starter Pack, autre fenêtre. Au-delà : abandonné, et le message en ligne ne vient pas non plus (l'objet, lui, est donné).
- Se ferme : OK, bouton B, 8 s, mort, réapparition, vol, objet porté, poursuite, nuit, fenêtre ouverte par le joueur, erreur. Un seul chemin de fermeture, qui rend le HUD et remet l'écran comme Clément l'a posé.
- Tuto fini pendant l'affichage : l'écran reste jusqu'à OK ou 8 s.

## V0 (absents de la note)

Rebond de l'objet 0,35 s ; rayons 10 °/s ; attente 0,25 s avant d'ouvrir ; abandon à 60 s ; le gain apparaît après le rebond ; animations réduites : tout est là d'un coup.

## À confirmer par Clément

1. Nom du bouton OK : supposé `OkButton`, sinon le premier bouton de l'écran.
2. Nom du cadre de la bande : supposé `Band`, sinon le parent de `BandRays` ; si c'est `Stage`, pas d'ouverture de bande.
3. `StepScale` : supposé posé sur `Tiles`, en part de la largeur du parent de `Tiles` ; absent, le film ne défile pas.
4. `UIScale` présent dans `Item` et `ItemShadow` : sans lui, message en ligne.
5. Les V0 de rythme ci-dessus.

## Vérifié automatiquement

- Banc neuf `tools/ironix/bancs/tutoreward2212-banc` (vrais `TutorialV4Controller`, `TutoReward`, `HudMask`, `Motion`, `PanelFocus`, `NotifyController`, faux Roblox) : 980 vérifications, 0 échec ; cadeau tôt, de la fin, chacun avec `TutorialShort`, et interrupteur coupé. 38 mutants, tous rouges.
- Ce banc a un faux écran bâti d'après la note : il ne prouve ni les vrais noms de Studio, ni le rendu. Le bandeau de L-999 n'est vu que s'il passe par `UI_Escape` ; un autre écran s'ajoute à `V5.Reward.WaitScreens`.
- Il n'est pas inscrit dans le lanceur (fichier partagé hors dépôt). Ligne : `"tutoreward2212:$REPO/tools/ironix/bancs/tutoreward2212-banc/run.sh:$REPO"`.
- Voisins : 28 bancs, rouges comparés à la base dad05bb7 échec par échec, tous identiques, aucun nouveau.
  - Au commit final (c70cfaf6) : verts tutocourt2212, debut2212, tutojump, hud2212, ui1412, manette1812 ; rouges comme la base tutogift, tutov4, tutov5, tutov7, tutohotbar (1), p1tuto (14).
  - Au premier commit (67348e1f ; seul `TutorialV4Controller` a changé depuis, ces bancs ne le lisent pas) : verts l741, l794, l842, l881, bandeaux, controle1612, coteobjet, publicationpaires, sons1412 ; rouges comme la base a62, a126, l796, l816, l882, tutoguide, fidelitechase.
  - Rouges déjà sur la base mais absents de la liste de la passation (section 8) : a126, l796, l816, l882, tutoguide, fidelitechase, tutohotbar, p1tuto.
  - Mon premier commit rougissait tutov7 et tutohotbar (ligne du masque changée) ; corrigé dans le second, sans toucher aux bancs.
- Typecheck : 28 / 1, aucune différence avec la base.

## À jouer par Cantin (à ajouter à T-902)

Après publication du DEV, compte débutant, téléphone : jouer le tuto jusqu'au premier encaissement. Attendu : l'écran « YOUR FIRST HEIST! », Hoverboard, +$6.2K/s, 3:00, sans pastille de bonus ; OK le ferme et la consigne suivante est là. Problème si : écran absent, bouton OK sans effet, HUD qui ne revient pas, deux fenêtres ensemble.
