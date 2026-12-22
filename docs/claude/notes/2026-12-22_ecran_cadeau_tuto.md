# L-1003 : écran du cadeau du tuto (`UI_TutoReward`)

Cantin, l'écran du cadeau du tuto est validé par Clément (mise en page A, or). Écran posé et éteint dans le DEV v2841 : `StarterGui.UI_TutoReward` (version Hoverboard, L-977).

CE QU'IL REMPLACE
Le message en ligne du cadeau (indice TutorialGift, Features.TutorialGiftMessage, V5.GiftTime 4 s). Même déclenchement : avec TutorialGiftEarly,
au premier encaissement (le tuto continue derrière) ; sans, à la fin, à la place de TUTORIAL COMPLETE!. Fermé par OK ou au bout de 8 s.
Quand TutorialGift est envoyé : allumer UI_TutoReward au lieu d'écrire dans ObjectiveLabel / SubLabel.

CE QUE LE CODE ÉCRIT (rien d'écrit en dur)
StarterGui.UI_TutoReward.Stage :
- Title : « YOUR FIRST HEIST! » si Tutorial.V5.Gift.Early, sinon « TUTORIAL COMPLETE! » ;
- ItemName : nom de Items.ById[V5.Gift.ItemId] en majuscules ;
- Gain : Format.income(Formulas.RoundIncome(Formulas.ItemIncome(ItemId)))  (Hoverboard : +$6.2K/s ; Galaxy Projector : +$91.5K/s) ;
- LockTag.Time : LockSeconds en m:ss (3:00 ou 15:00), LockTag caché si 0 ;
- Item et ItemShadow : Image = leur attribut portant le nom de l'ItemId (les deux cadeaux actuels y sont) ;
  son UIScale.Scale = l'attribut Scale_<ItemId> ;
  pas d'attribut pour un autre objet : ne pas montrer l'écran, garder le message d'aujourd'hui ;
- Separator, BonusLabel, CashPill, SpeedPill : cachés. À montrer seulement si un montant est réellement donné ; dans ce cas
  Title, ItemName et Gain prennent leur attribut BonusPosition.
Pas d'objet donné (inventaire plein, catalogue) : pas d'écran.

MOUVEMENTS (dans le code, repère 844 × 390)
- ouverture de la bande depuis le centre (0,24 s), objet avec rebond, gain qui compte (0,55 s), OK en dernier (2 s) ;
- Item : flotte ±7 px en 2,6 s, Rotation -9 ± 3,5 ; ItemShadow suit ;
- BandRays et ObjectRays tournent lentement ; FilmTop.Tiles glisse vers la gauche et FilmBottom.Tiles vers la droite,
  22 px/s, boucle d'un pas (attribut StepScale) ;
- HUD caché tant que l'écran est ouvert.

BONUS ARGENT ET VITESSE
Aujourd'hui le cadeau ne donne que l'objet. L'écran sait montrer un bonus ; Clément n'a pas encore décidé. Ne rien ajouter avant sa réponse.
