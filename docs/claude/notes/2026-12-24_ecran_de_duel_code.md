# ÉCRAN DE DUEL (verrou de boutique) : ce que le code doit fournir
24/12, L-1036. Clément a choisi la direction 2, « les deux bandes » : « C'est énorme, on laisse comme ça. » Lu dans origin/main : Config/LockTrap, LockTrapService, LockTrapController, Contract/UI, Settings. Rien n'est codé.

DEMANDE DE CLÉMENT
Quand le propriétaire ferme sa boutique avec un voleur dedans, un écran de combat s'ouvre : propriétaire à gauche, voleur à droite, VS, puis on se bat. Tout en UI, rien dans le monde.

1. QUI ET COMBIEN (manque aujourd'hui)
Le serveur ne pose que LockTrapState et LockTrapEndsAt : aucun client ne sait qui est en face.
Proposé : un remote serveur vers client LockDuel, envoyé une fois au propriétaire et à chaque enfermé :
  { DuelId, OwnerId, ThiefIds = { ... }, StartsAt, EndsAt }   (heures serveur)
- ThiefIds : ceux enfermés par ce verrou, le plus proche du propriétaire en premier. L'écran en montre 3 au plus ; au-delà, « +N ».
- Les noms se lisent chez le client (DisplayName).
- Départ : dans LockTrapService.sync, après la boucle qui remplit records, en un seul envoi (pas un par voleur). Holds() appelle aussi sync : l'envoi suit la création des fiches, pas l'appelant.

2. UNE SEULE FOIS PAR PIÈGE
- Un verrou relancé sur un voleur déjà enfermé n'envoie rien (la fiche existe déjà : même garde que le décompte).
- Si un nouveau voleur est enfermé pendant que le décompte du propriétaire court : pas d'écran chez le propriétaire, seulement sa tête ajoutée au compteur. Le nouveau voleur voit son écran.
- Le client garde le dernier DuelId et ignore un doublon.
- Message reçu plus de 0,5 s après StartsAt : pas d'ouverture, directement le compteur.

3. DÉBUT ET FIN
- L'ouverture dure 1,5 s au plus, calée sur StartsAt ; le décompte de 15 s court déjà. Le compteur apparaît quand l'ouverture sort.
- Elle s'arrête net si le joueur meurt, part, ou si LockTrapState disparaît.
- Dès que l'ouverture sort, plus rien ne couvre les boutons. L'écran ne capte aucun toucher (Active = false partout) : saut, joystick et frappe marchent même pendant l'ouverture.
- Question pour Cantin : pendant ces 1,5 s, on ne voit pas la boutique. Proposition : aucun coup ne compte avant la fin de l'ouverture, sinon on est frappé sans voir. Décision de jeu, pas de visuel.

4. PORTRAITS
- Vrais avatars des joueurs, buste, arme en main : un ViewportFrame avec WorldModel par joueur, copie du personnage (Archivable le temps du Clone, scripts et sons retirés), pose fixe, arme tenue. L'arme du voleur est celle qu'il tient, sinon ses poings.
- Repli si la copie n'est pas prête : rbxthumb AvatarBust du joueur.
- À vérifier dans Roblox : le rendu des vêtements en couches dans un ViewportFrame, et le coût de 4 copies sur un petit téléphone.
- À préparer quand le voleur entre dans la boutique, pas au moment du verrou, pour ne pas geler l'image.

5. EFFETS COUPÉS
- Settings.VfxReduced ou ReducedMotionEnabled : pas de volets, pas de glissement, pas de tremblement ; une image fixe 0,6 s, puis le compteur.
- Réglage « Shake » coupé : tout sauf le tremblement.
- Le tremblement déplace seulement l'UI de l'écran de duel, jamais la caméra.

6. NOMS PROPOSÉS (à annoncer dans la liaison avant la pose)
UI_LockDuel (nouveau, facultatif) : Owner, Thief_1, Thief_2, Thief_3, chacun avec Portrait (ViewportFrame), PortraitImage (repli) et PlayerName ; More (« +N ») ; Versus.
UI_LockTrap (déjà au contrat) : Message, Timer. En plus, facultatifs : OwnerFace, ThiefFaces/Template, Bar/Fill (largeur = temps restant / 15).
- Masqués pendant l'ouverture : l'alerte UI_TheftAlert et les pastilles UI_Intruders. Pendant le décompte, UI_LockTrap prend leur place en haut au centre ; elles ne doivent pas se superposer.
- Le masque du HUD de LockChase (HideScreens, HideHud) convient tel quel.

7. TEXTES (anglais, courts)
- Ouverture : les noms, OWNER, THIEF, VS. Rien d'autre.
- Compteur : Timer « 12 » (Config écrit « 12s »). Propriétaire « STOP THE THIEF! » (à plusieurs « STOP THE THIEVES! »). Voleur « HOLD ON! ». À la fin, voleur « SMASH A WINDOW! », propriétaire « THEY'RE ESCAPING! ». Les phrases actuelles avec les secondes sont trop longues pour le téléphone.

8. INTERRUPTEUR
Un LockDuelIntro / LockDuelIntroDev, éteint en PROD tant que Clément et deux vrais joueurs ne l'ont pas testé.

9. À SAVOIR
- Les visages fâchés des dessins ne seront pas dans le jeu : chaque avatar garde son propre visage. C'est la pose qui donne l'attitude.
- Style partagé avec les bandes de l'ouverture : tools/clement/ouverture-v51/Challenger.luau (angle -8°, bord 140617, filet blanc, Montserrat Heavy Italic). Son mode à deux noms n'a pas été essayé.
