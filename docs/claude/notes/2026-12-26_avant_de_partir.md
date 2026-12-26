# Pour Cantin : l'écran « avant de partir » (L-1048)

Clément a validé la version A le 26/12 : quand le joueur ouvre le menu de Roblox, on lui dit que sa prochaine caisse a ×2 de chance. L'écran `UI_LeaveOffer` est prêt à poser dans le DEV. Il reste ton code.

**Limite du cadeau** : une fois par jour UTC et par profil, pour une seule caisse de rayon. Rouvrir le menu, se reconnecter ou changer de serveur ne redonne rien. Le jour est noté sur le serveur au moment du don.

## Ce que fait l'écran

| Bloc | Quand l'allumer |
|---|---|
| `PhoneTop` et `PhoneArt` | téléphone, `MenuOpened` |
| `DesktopBand` et `DesktopTitle` | ordinateur, tablette, console, `MenuOpened` |
| `BackBand` | menu refermé et chance reçue, pendant l'attribut `Seconds` (1,2) |

- Chaque bloc a un `Pop.PopScale` (UIScale, dans `Stage` sauf pour `PhoneTop`) : l'animer de 0 à 1 en 0,2 s, il grandit depuis son centre. Pas de son.
- Le code n'écrit aucun texte. « ×2 » est dessiné : si `Factor` change, préviens-nous.
- Cacher le HUD pendant que le menu est ouvert, le remettre à la fermeture.
- Aucun bouton : les nôtres ne reçoivent rien sous le menu.

## Règles de Clément

- Ne jamais bloquer, retarder ni cacher « Leave ». Pas de compte à rebours, pas de reproche, pas d'achat Robux.
- Ne montrer l'offre que si elle est vraiment disponible (`LeaveOfferReady`).
- Ne rien montrer : pendant le tuto, avec un objet porté, en poursuite, ou si le menu vient d'une fenêtre d'achat ou d'invitation.

## Côté serveur (valeurs V0 à confirmer)

- `Features.LeaveOffer = false`, `LeaveOfferDev = true` ; `Config/LeaveOffer` : `Factor = 2`, `BackSeconds = 1.2`, `AutoAfterMinutes = 20`.
- Remote `MenuState(isOpen)`, 2 par seconde au plus. Le client dit seulement « ouvert » ou « fermé ». Tu as déjà `Friction:Fire("Menu")` pour l'ouverture : garde un seul des deux si c'est plus simple.
- À la fermeture, le serveur donne la chance : profil `LeaveOffer = { Day, Pending }`, attribut `NextBoxLuck = 2`. La prochaine caisse de rayon l'utilise et l'efface. Si le joueur part avant, elle l'attend.
- La chance du cadeau de groupe est limitée dans le temps : il faut ici une part « une seule caisse », qui multiplie de la même façon.
- Le même cadeau tombe tout seul après 20 min de jeu dans la journée s'il n'a pas été pris. Il compte dans la limite du jour, et ainsi personne n'apprend à ouvrir Échap.
- Mesures et groupe témoin de 50 % : détail en annexe.

## Contrat, à ajouter (écran facultatif)

`UI_LeaveOffer` : `PhoneTop`, `PhoneArt`, `DesktopBand`, `DesktopTitle`, `BackBand` (GuiObject), et sous chacun `PopScale` (UIScale).

## À vérifier avant de coder (10 min, un humain)

On ne sait pas encore si le nouveau menu de Roblox, en panneau à gauche, déclenche `MenuOpened` dès son ouverture ou seulement sur la page Leave. Le petit script d'essai est en annexe. S'il ne part que sur la page Leave, on revoit le moment.

---

# Annexe : détail du 24-25/12 (en cas de différence, le texte ci-dessus gagne)

## Avant de partir : besoin de code (pour Cantin)

Choix proposé : **A**, « ×2 LUCK ON YOUR NEXT BOX! » au téléphone, « ONE MORE BOX? » et « ×2 LUCK NEXT BOX! » sur ordinateur. Pas encore validé par Clément. Toutes les valeurs ci-dessous sont des V0 à confirmer. Rien n'est fait dans `src/`.

## En bref

Le joueur ouvre le menu Roblox. Une fois par jour, il voit autour du menu que sa prochaine caisse a ×2 de chance. S'il referme le menu, il reçoit ce bonus. S'il part, on n'a rien bloqué ; le bonus du jour reste disponible jusqu'à minuit UTC.

## Noms proposés

| Quoi | Nom |
|---|---|
| Interrupteurs | `Features.LeaveOffer = false`, `Features.LeaveOfferDev = true` |
| Réglages | `Config/LeaveOffer.luau` : `Factor = 2`, `BackSeconds = 1.2`, `AutoAfterMinutes = 20` |
| Écran | `UI_LeaveOffer` : `PhoneTop` (plaque du haut), `PhoneArt` (image à droite), `DesktopBand`, `DesktopTitle`, `BackBand` (au retour) |
| Remote | `MenuState(isOpen: boolean)`, client vers serveur, `RatePerSecond = 2` |
| Attributs du Player, écrits par le serveur | `LeaveOfferReady` (l'offre du jour est disponible), `NextBoxLuck` (2 tant que le bonus attend une caisse) |
| Profil | `LeaveOffer = { Day = jour UTC, Pending = bool }` |

## Moments

1. **`GuiService.MenuOpened`** : si `LeaveOfferReady`, montrer l'écran tout de suite (l'attribut est déjà là, aucun aller-retour), cacher le HUD, envoyer `MenuState(true)`. Entrée depuis le centre, 0,2 s, sans son.
2. **`GuiService.MenuClosed`** : cacher l'écran, remettre le HUD, envoyer `MenuState(false)`. Le serveur donne le bonus ; quand `NextBoxLuck` arrive, montrer `BackBand` 1,2 s.
3. **Prochaine caisse de rayon ouverte** : le serveur applique ×2, puis remet `NextBoxLuck` à nil et `Pending` à false.

Aucun bouton : quand le menu est ouvert, toucher à côté le referme et nos boutons ne reçoivent rien.

**Ne pas montrer** :
- tutoriel pas fini ;
- joueur qui porte un objet ou poursuivi : ni écran, ni bande de retour au milieu de l'action ;
- une autre fenêtre de Roblox ouverte par nous (achat, invitation, notifications) : `MenuOpened` part aussi pour certaines fenêtres de Roblox ;
- offre du jour déjà prise.

## Règles du serveur

- Une fois par jour UTC et par profil. Le jour est noté dans la même exécution que le don, sans yield (comme `RewardService`).
- Le client annonce seulement « ouvert » ou « fermé ». Il n'envoie ni facteur, ni récompense, ni jour.
- `MenuState(false)` sans `MenuState(true)` avant : ignoré.
- Un client modifié peut mentir sur le menu : il gagne au pire le bonus du jour, auquel il a droit.
- Bonus en attente gardé dans le profil : il n'est pas perdu si le joueur part.
- **Pour ne pas apprendre aux joueurs à ouvrir Échap** : le même bonus tombe tout seul après 20 min de jeu dans la journée s'il n'a pas été pris.
- `OpenLuck` a déjà une part `Gift` qui multiplie tout, mais elle est limitée dans le temps (`GiftLuckEndsAt`) et réservée à `GroupGiftService`. Il faut une part « une seule caisse ». La multiplier comme `Gift`, sinon « ×2 » serait faux quand les bonus s'additionnent.
- Ne concerne que les caisses de rayon, pas les caisses Robux.

## Mesures

Limites de Roblox : 3 champs par événement et listes fermées, comme `Telemetry/Quit` (L-811).

| Événement | Quand | Champs |
|---|---|---|
| `LeaveMenuOpened` | `MenuState(true)` | `Shown` (Yes, No), `Device` (Phone, Desktop, Console), `Cohort` |
| `LeaveMenuResult` | Fermeture, ou départ menu ouvert | `Result` (Stayed, Left), `Shown`, `Device` ; valeur = secondes menu ouvert |
| `LeaveOfferUsed` | Caisse ouverte avec le bonus | `Source` (Menu, Auto) ; valeur = secondes depuis le don |

- « Resté » : encore en jeu **2 min après** la fermeture. Refermer le menu ne suffit pas.
- Compter `LeaveMenuOpened` au plus une fois par minute et par joueur, pour le débit.
- Récompense prise : aussi `RewardClaimed`, `Source = LeaveOffer`.
- **Groupe témoin** : 50 % des joueurs sans écran (UserId pair ou impair), sinon on ne saura pas si l'écran sert. Comparer resté à 2 min, durée de session, retour J1. Couper si le J1 ou les votes baissent.
- Un joueur au téléphone qui ferme l'appli d'un geste n'ouvre pas le menu : invisible ici, compté par `SessionEnd`.

## Essai court avant de coder (10 min, un humain, dans le DEV)

Script écrit mais pas encore exécuté. Dans la barre de commande, pendant un Play, côté client. Le script ne crée qu'un écran de test et des lignes dans la sortie :

```lua
local G,P=game:GetService("GuiService"),game:GetService("Players").LocalPlayer
local s=Instance.new("ScreenGui") s.Name="UI_TestMenu" s.IgnoreGuiInset=true s.DisplayOrder=2147483647 s.Parent=P.PlayerGui
for i=0,20 do for a=0,1 do local f=Instance.new("TextLabel") f.Size=a==0 and UDim2.new(0,1,1,0) or UDim2.new(1,0,0,1)
f.Position=a==0 and UDim2.fromScale(i/20,0) or UDim2.fromScale(0,i/20) f.BackgroundColor3=Color3.new(1,1,0) f.BorderSizePixel=0 f.Text="" f.Parent=s end end
local b=Instance.new("TextButton") b.Size=UDim2.fromOffset(160,60) b.Position=UDim2.new(1,-170,0,4) b.Text="TEST" b.Parent=s
b.Activated:Connect(function() print("BOUTON TOUCHÉ, menu ouvert :",G.MenuIsOpen) end)
G.MenuOpened:Connect(function() print("OUVERT",os.clock()) end) G.MenuClosed:Connect(function() print("FERMÉ",os.clock()) end)
```

Une grille jaune tous les 5 % sert de règle. Studio peut montrer un menu différent du vrai lecteur : refaire les points 1 à 3 dans le lecteur Roblox, avec une version de test de l'écran.

| À regarder | Ordinateur 1920 × 1080 | Téléphone 844 × 390 |
|---|---|---|
| 1. La grille passe-t-elle sous le menu, même avec le plus grand `DisplayOrder` ? | | |
| 2. Capture : quelles cases le menu couvre-t-il (ancien et nouveau) ? | | |
| 3. Le nouveau panneau de gauche déclenche-t-il `MenuOpened` tout seul, ou seulement la page Leave ? | | |
| 4. Le bouton TEST reçoit-il l'appui, ou le menu se referme-t-il ? | | |
| 5. `MenuOpened` part-il avec la liste des joueurs, la boutique Roblox, un achat ? | | |

Si le point 3 est non, l'écran n'apparaîtrait que sur la page Leave avec le nouveau menu : revoir le moment.

## Si Clément préfère B ou C

- **B** : aucune récompense à créer. `RewardService` sait déjà quel est le prochain cadeau (`NextGiftText`) ; il manque son image. L'afficher seulement si le cadeau du jour est déjà pris, sinon « TOMORROW » est faux.
- **C** : aucune récompense à créer. Somme = `OfflineService.GetIncome(player)` × `Offline.CapHours(SkillTree)` × 3600 × `Offline.Rate`. « MAX 4H » vient du même plafond (2 h dans le DEV, plus avec l'arbre). Ne rien montrer si la somme vaut 0.
