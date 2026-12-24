# ÉCRAN DE DUEL (verrou de boutique) : ce que le code doit fournir
Pour Ironix, L-1036. Clément a choisi la direction 2 (les deux bandes) le 24/12 : fige/duel.png. Lu dans origin/main : Config/LockTrap, LockTrapService, LockTrapController, Contract/UI, Settings. Rien n'est codé.

DEMANDE DE CLÉMENT
Quand le propriétaire ferme sa boutique avec un ou plusieurs voleurs dedans, un écran de combat s'ouvre : propriétaire à gauche, tous les enfermés à droite, VS, puis on se bat. Tout en UI, rien dans le monde.

1. QUI ET COMBIEN (manque aujourd'hui)
Le serveur ne pose que LockTrapState et LockTrapEndsAt : aucun client ne sait qui est en face.
Proposé : un remote serveur vers client LockDuel, envoyé une fois au propriétaire et à chaque enfermé :
  { DuelId, OwnerId, ThiefIds = { ... }, StartsAt, EndsAt }   (heures serveur)
- Moment (Clément, 24/12, 15 h 55) : quand le propriétaire verrouille sa boutique, avec un ou plusieurs voleurs dedans. Une équipe contre l'autre.
- ThiefIds : TOUS ceux enfermés à cet instant, le plus proche du propriétaire en premier (c'est le grand avatar). L'écran en montre cinq, le plus qu'un serveur de six joueurs permet : chacun a son avatar et son nom, il n'y a plus de « +N ». Dès deux, « THIEF » devient « THIEVES » (le module le fait).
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
- Vrais avatars des joueurs, buste, arme en main : un ViewportFrame avec WorldModel par joueur, copie du personnage (Archivable le temps du Clone, scripts et sons retirés), pose fixe, arme tenue. Arme : celle qu'il tient, sinon la batte de base (dessin validé).
- Repli si le personnage n'est pas prêt : le bonhomme en blocs du module, automatique.
- À vérifier dans Roblox : le rendu des vêtements en couches dans un ViewportFrame, et le coût sur un petit téléphone.
- La préparation s'étale sur plusieurs images (voir 6 bis).

5. EFFETS COUPÉS
- Settings.VfxReduced ou ReducedMotionEnabled : pas de glissement, pas de tremblement ; une image fixe 0,9 s, puis le compteur.
- Réglage « Shake » coupé : tout sauf le tremblement.
- Le tremblement déplace seulement l'UI de l'écran de duel, jamais la caméra.

6. NOMS DÉFINITIFS (direction 2, les deux bandes, choisie par Clément le 24/12)
UI_LockDuel (ScreenGui, nouveau, facultatif, éteint au repos, DisplayOrder 90) :
  Dim ; Stage (844 × 390) > Fit (UIScale)
  Stage.Bands.OwnerBand > Owner (Portrait = ViewportFrame), Owner_Text (PlayerName, PlayerNameShadow, Role, RoleShadow), Speed
  Stage.Bands.ThiefBand > Thief_1 à Thief_5 (Portrait), Thief_1_Text à Thief_5_Text (PlayerName, PlayerNameShadow ; Role et RoleShadow dans Thief_1_Text), Speed
  Stage.Versus (ImageLabel), avec VersusText dessous si l'image manque
UI_LockTrap (déjà au contrat) : Plate.Message, Plate.Timer, et en plus Plate.OwnerFace.Rim.Face et Plate.ThiefFace.Rim.Face (ImageLabel, facultatifs, rbxthumb AvatarHeadShot).
  Ton contrôleur les trouve déjà (recherche récursive), mais Contract/UI.luau doit dire « Plate.Message » et « Plate.Timer », sinon ligne rouge. Nous ne posons ce compteur qu'après.
Tout écrit deux fois : un nom va dans PlayerName ET PlayerNameShadow.
- Masqués pendant l'ouverture : l'alerte UI_TheftAlert et les pastilles UI_Intruders. Pendant le décompte, UI_LockTrap prend leur place en haut au centre.
- Le masque du HUD de LockChase (HideScreens, HideHud) convient tel quel.

6 bis. LE CODE D'ANIMATION EST ÉCRIT : tools/clement/duel-v1/DuelBandes.luau (sans dépendance)
  local d = DuelBandes.preparer(ecran, { proprio = J, voleurs = { J, ... }, reduit = bool, secousse = bool, taille = Vector2 })
  J = { nom = DisplayName, modele = personnage ou nil, arme = Tool tenu, sinon Assets.Tools.TOOL_Batte }
  Puis d.poser(t) à chaque image (t = temps serveur - StartsAt) ; rend false à la fin. d.ajuster(taille) si l'écran change, d.fermer() pour enlever les avatars.
- preparer s'étale sur plusieurs images (3 ms de travail à la fois). L'appeler dans un task.spawn dès la réception de LockDuel, avec la liste des enfermés, écran éteint ; mettre StartsAt un peu après l'envoi (proposition : 0,3 s), puis poser(t). Au départ, plus rien n'est créé. d.mesure donne le coût, d.fermer() enlève les avatars.
- Temps : bande bleue 0 à 0,12 s depuis la gauche ; rouge 0,06 à 0,18 s depuis la droite ; VS à 0,20 s, depuis son centre, posé à 0,36 s ; arrêt jusqu'à 1,17 s ; sortie de chaque bande par son bord ; fini à 1,30 s. Effets coupés : image fixe 0,9 s.
- Secousse : l'écran de duel seulement, 7 px au plus, jamais la caméra. secousse = false si « Shake » est coupé.
- Personnage incomplet ou pas arrivé : un bonhomme en blocs prend sa place, même pose, même contour, même arme.
- Nom trop long : le texte rétrécit, puis « … » sous 14 px (à 844 × 390).

7. TEXTES (anglais, courts)
- Ouverture : les noms, OWNER, THIEF (THIEVES dès deux), VS. Rien d'autre.
- Compteur : Timer « 12 » (Config écrit « 12s »). Propriétaire « STOP THE THIEF! » (à plusieurs « STOP THE THIEVES! »). Voleur « HOLD ON! ». À la fin, voleur « SMASH A WINDOW! », propriétaire « THEY'RE ESCAPING! ». Les phrases actuelles avec les secondes sont trop longues pour le téléphone.

8. INTERRUPTEUR
Un LockDuelIntro / LockDuelIntroDev, éteint en PROD tant que Clément et deux vrais joueurs ne l'ont pas testé.

9. À SAVOIR
- Chaque avatar garde son propre visage : c'est la pose qui donne l'attitude.
- La pose, le contour noir et le filet blanc sont faits par le module, dans un ViewportFrame placé dans le ScreenGui (un ViewportFrame ne se dessine pas dans un SurfaceGui de Workspace).
- Les deux images sont publiées et approuvées (24/12) ; l'écran se pose éteint dans le DEV.
