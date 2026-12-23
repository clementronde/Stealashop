STOLEN x3, x5, x10 : le visuel est prêt, il reprend tes noms (Config/Coveted, CovetedFxController).

Trois modèles, sans script : ReplicatedStorage/Assets/FX/FX_Coveted_1, _2, _3 (seuils 3, 5 et 10 vols, Coveted.Tiers).
Texte : StolenLabel dans Assets/UI/BB_Item et BB_Carry, rangé dans un Folder « Convoite » au-dessus des lignes actuelles. L'étiquette devient plus haute, son bas ne bouge pas.

Point d'accroche commun au texte et au feu : le point de BB_Item (ton BILLBOARD_POINT).
Il faut ces changements avant la pose (le script refuse tant que « SurEtiquette » n'est pas dans le contrôleur) :
1. Attachment avec attribut SurEtiquette = true : le placer au point de BB_Item, plus Hauteur studs vers le haut, et non au milieu de la boîte. Il doit suivre le flottement.
2. STOLEN_TEXT = "x%d" (« STOLEN » est dessiné à part), et écrire le même texte dans l'enfant StolenFront.
3. Couleurs du palier : attributs TexteHaut, TexteMilieu, TexteBas (dégradé « Degrade » de StolenFront) et TexteContour (son UIStroke). Grandeur (facultatif) : UIScale du texte.
4. Facultatif, braises : attributs CoteObjet (marge à côté de l'objet, signée) et HauteurObjet (part de sa hauteur). Sans ça, places d'un objet de 3 studs.
Ne pas mettre de ReferenceSize : le feu ne doit pas grandir avec l'objet.

Compte et sauvegarde par objet : rien à ajouter, Items[uid].Coveted { Count, Day, By } le fait déjà.

Question, pas tranchée : aujourd'hui le compteur suit l'objet quand il est volé. Doit-il aussi le suivre à un échange, un cadeau ou une renaissance, ou repartir à 0 ?

Affichage : feu coupé au-delà de DisplayHalo.EffectsDistance (50 studs), texte à la distance de BB_Item, feu retiré avec VISUAL EFFECTS sur OFF (déjà dans ton code).
Téléphone : 3, 5 ou 7 particules par objet. Il n'y a pas de limite aujourd'hui. Proposition : au plus 4 feux, les plus proches ; les autres objets gardent le texte seul.
