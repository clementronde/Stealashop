# Contrat des écrans comparé à la photo du 22/11 : la photo reçoit ICI, un par un, les ajouts voulus depuis le 17/12, vérifiés dans
# Contract/UI le 23/12. Signature complète (chemin|classe|Template|facultatif|note) : les contrôles du banc ne changent pas, donc un élément
# perdu, un ajout exigé, un doublon ou tout ajout absent de cette liste rougit toujours, dans ces écrans neufs aussi.
#   UI_LockTrap 633c32b8 (Cantin 17/12) ; UI_GiftPicker 5a35d502 (Cantin 18/12) ; UI_TopItems, UI_UpdateLog et leurs boutons du HUD
#   1244fae1, UI_Hill 6d8167d6, UI_Wanted 539c38a9 (Cantin 21 et 22/12 ; objet pris et « +N » 23/12), UI_Revenge et UI_StealWin 76a22d95 (L-1002, 23/12) ; UI_TutoReward 67348e1f (L-1003) ; UI_Obtained et SecuredBanner
#   56604e8f (L-999) ; BB_Prompt 92994c80 (L-425, Cantin 22/12) ; BigAnnounce.RarityBack 4094fdef (L-1008) ; BoxCard 080dbbdc (L-1013, oui de Cantin 23/12) ; ItemViewport (L-898) et
#   WinGlow (L-350) 72811020 ; StolenLabel f8702641 (L-1007) ; Crate.Odd_6.Chance : seule la note change (6eed0b41, L-985) ;
#   UI_TruckGuide 1bd0395c (L-1029, oui de Cantin 23/12) ; UI_EventTop (L-1030, Clément et Cantin 23/12, relevé dans le DEV v2916).
#   24/12 : UI_Explain (L-1040, Cantin et Clément), UI_LockDuel (L-1036, Clément et Cantin).
#   UI_AlarmBands, UI_AlarmTop, BB_OutOfOrder (L-1043), emblème et couleur de zone, RUN! (L-1045), échelle Luck (L-1035).
#   24/12 au soir : UI_PadHints (« B : fermer ») et
#   L1 / R1 d'UI_Hotbar (79e4f7db, L-980, Cantin).
#   25/12 (Clément, lancés par Cantin) : UI_TheftAlert.Banner.TimerPlate (L-1050), UI_Revenge.Panel.Others (L-1052), UI_ZoneBanner et UI_EventTop (L-1053) ;
#   UI_CashShop et UI_SpeedShop à la place d'UI_CashOffer (L-1039, L-977 point 7, Clément et Cantin) ; UI_Admin_V16 et UI_Admin_V16_Phone (L-1055).
# « @ » : écran neuf, facultatif ; « + » : ajout à un écran d'avant ; « - » : note d'avant, remplacée juste après.
my $photo = <<'PHOTO';
@ Screens UI_TopItems ScreenGui
CloseButton|GuiButton|false|false|nil
Tabs.ServerTab|GuiButton|false|false|nil
Tabs.ServerTab.Selected|nil|false|false|nil
Tabs.WorldTab|GuiButton|false|false|nil
Tabs.WorldTab.Selected|nil|false|false|nil
List|ScrollingFrame|false|false|nil
List.Template|nil|true|false|nil
List.Template.RankLabel|TextLabel|false|false|nil
List.Template.PlayerName|TextLabel|false|false|nil
List.Template.ItemName|TextLabel|false|false|nil
List.Template.ValueLabel|TextLabel|false|false|nil
List.Template.WhereLabel|TextLabel|false|true|on ne dit pas où est l'objet
List.Template.RarityLabel|TextLabel|false|true|pas de rareté
List.Template.WeightLabel|TextLabel|false|true|pas de poids
List.Template.Avatar|ImageLabel|false|true|pas de portrait
List.Template.Icon|ImageLabel|false|true|pas d'icône d'objet
List.Template.You|nil|false|true|sa propre ligne n'est pas marquée
EmptyLabel|TextLabel|false|true|liste vide sans texte
@ Screens UI_UpdateLog ScreenGui
CloseButton|GuiButton|false|false|nil
List|ScrollingFrame|false|false|nil
List.Template|nil|true|false|nil
List.Template.UpdateTitle|TextLabel|false|false|nil
List.Template.LinesLabel|TextLabel|false|false|nil
List.Template.NumberLabel|TextLabel|false|true|pas de numéro
List.Template.Latest|nil|false|true|la plus récente n'est pas marquée
@ Screens UI_LockTrap ScreenGui
Message|TextLabel|false|false|nil
Timer|TextLabel|false|true|les secondes ne sont écrites que dans la phrase
@ Screens UI_GiftPicker ScreenGui
Root|GuiObject|false|false|nil
Root.Title|TextLabel|false|true|pas de titre « Gift <offre> to… »
Root.CloseButton|GuiButton|false|true|l'écran se ferme avec la boutique ou au choix d'un joueur seulement
Root.List|GuiObject|false|false|nil
Root.List.Template|GuiObject|true|false|nil
Root.List.Template.PlayerName|TextLabel|false|false|nil
Root.List.Template.Avatar|GuiObject|false|true|pas de portrait du joueur
Root.List.Template.Owned|GuiObject|false|true|« Already owned » pas montré (le serveur refuse quand même)
@ Screens UI_Wanted ScreenGui
List|GuiObject|false|false|nil
List.Template|GuiObject|true|false|nil
List.Template.Avatar|ImageLabel|false|false|nil
List.Template.PlayerName|TextLabel|false|false|nil
List.Template.Holding|GuiObject|false|false|nil
List.Template.Cross|GuiObject|false|false|nil
List.Template.Holding.ItemIcon|ImageLabel|false|true|l'objet volé n'est pas montré
List.Template.Holding.ItemRate|TextLabel|false|true|son $/s n'est pas écrit
List.More|GuiObject|false|true|pas de « +N » quand toutes les affiches ne tiennent pas
List.More.Label|TextLabel|false|true|nil
@ Screens UI_Revenge ScreenGui
Panel|GuiObject|false|false|nil
Panel.ThiefView|ViewportFrame|false|true|le portrait 2D à la place de l'avatar
Panel.ThiefPortrait|ImageLabel|false|true|pas de portrait sans avatar 3D
Panel.ThiefName|TextLabel|false|false|nil
Panel.ItemIcon|ImageLabel|false|false|nil
Panel.ItemName|TextLabel|false|false|nil
Panel.ItemRarity|TextLabel|false|false|nil
Panel.ItemRate|TextLabel|false|false|nil
Panel.CopyLabel|TextLabel|false|false|nil
Panel.ActionLabel|TextLabel|false|false|nil
Panel.GetBackButton.PriceText|TextLabel|false|false|nil
Panel.Hit_GetBack|GuiButton|false|false|nil
Panel.Hit_Close|GuiButton|false|false|nil
Panel.Others|GuiObject|false|true|un voleur à la fois
Panel.Others.Row_2|GuiObject|false|true|un voleur à la fois
Panel.Others.Row_2.ThiefName|TextLabel|false|true|un voleur à la fois
Panel.Others.Row_2.ItemRate|TextLabel|false|true|un voleur à la fois
Panel.Others.Row_2.GetBackButton.PriceText|TextLabel|false|true|un voleur à la fois
Panel.Others.Row_2.ItemName|TextLabel|false|true|ligne sans le nom de l'objet
Panel.Others.Row_2.ItemIcon|ImageLabel|false|true|ligne sans icône
Panel.Others.Row_2.Hit_GetBack|GuiButton|false|true|un voleur à la fois
Panel.Others.Row_3|GuiObject|false|true|un voleur à la fois
Panel.Others.Row_3.ThiefName|TextLabel|false|true|un voleur à la fois
Panel.Others.Row_3.ItemRate|TextLabel|false|true|un voleur à la fois
Panel.Others.Row_3.GetBackButton.PriceText|TextLabel|false|true|un voleur à la fois
Panel.Others.Row_3.ItemName|TextLabel|false|true|ligne sans le nom de l'objet
Panel.Others.Row_3.ItemIcon|ImageLabel|false|true|ligne sans icône
Panel.Others.Row_3.Hit_GetBack|GuiButton|false|true|un voleur à la fois
@ Screens UI_StealWin ScreenGui
Panel|GuiObject|false|false|nil
Panel.VictimView|ViewportFrame|false|true|le portrait 2D à la place de l'avatar
Panel.VictimPortrait|ImageLabel|false|true|pas de portrait sans avatar 3D
Panel.VictimName|TextLabel|false|false|nil
Panel.ItemIcon|ImageLabel|false|false|nil
Panel.ItemName|TextLabel|false|false|nil
Panel.ItemRarity|TextLabel|false|false|nil
Panel.ItemRate|TextLabel|false|false|nil
Panel.Hit_Skip|GuiButton|false|false|nil
@ Screens UI_Hill ScreenGui
Timer|TextLabel|false|false|nil
Status|TextLabel|false|false|nil
List|GuiObject|false|false|nil
List.Template|GuiObject|true|false|nil
List.Template.Rank|TextLabel|false|false|nil
List.Template.Avatar|ImageLabel|false|false|nil
List.Template.PlayerName|TextLabel|false|false|nil
List.Template.Score|TextLabel|false|false|nil
List.Template.Crown|GuiObject|false|false|nil
List.Template.You|GuiObject|false|false|nil
@ Screens UI_TutoReward ScreenGui
Stage|GuiObject|false|true|message en ligne à la place de l'écran
Stage.Title|TextLabel|false|true|message en ligne à la place de l'écran
Stage.ItemName|TextLabel|false|true|message en ligne à la place de l'écran
Stage.Gain|TextLabel|false|true|message en ligne à la place de l'écran
Stage.Item|ImageLabel|false|true|message en ligne à la place de l'écran
Stage.ItemShadow|ImageLabel|false|true|message en ligne à la place de l'écran
Stage.LockTag.Time|TextLabel|false|true|le temps de l'antivol n'est pas écrit
Stage.OkButton|GuiButton|false|true|le seul bouton de l'écran, sinon fermeture au bout de 8 s
Stage.Band|GuiObject|false|true|le parent de BandRays s'ouvre à sa place
Stage.BandRays|GuiObject|false|true|pas de rayons qui tournent dans la bande
Stage.ObjectRays|GuiObject|false|true|pas de rayons qui tournent derrière l'objet
Stage.FilmTop.Tiles|GuiObject|false|true|le film du haut ne défile pas
Stage.FilmBottom.Tiles|GuiObject|false|true|le film du bas ne défile pas
Stage.Separator|GuiObject|false|true|bonus jamais montré
Stage.BonusLabel|GuiObject|false|true|bonus jamais montré
Stage.CashPill|GuiObject|false|true|bonus jamais montré
Stage.SpeedPill|GuiObject|false|true|bonus jamais montré
@ Screens UI_TruckGuide ScreenGui
Scene|GuiObject|false|false|nil
Scene.SkipHit|GuiButton|false|false|nil
Scene.SkipLabel|TextLabel|false|false|nil
Scene.Banner|GuiObject|false|false|nil
Scene.Banner.DeviceScale|UIScale|false|false|nil
Scene.Banner.Pop.PopScale|UIScale|false|false|nil
Scene.Banner.FaceIncoming|GuiObject|false|false|nil
Scene.Banner.FaceCrash|GuiObject|false|false|nil
Scene.Banner.EventTitle|TextLabel|false|false|nil
Scene.Banner.EventText|TextLabel|false|false|nil
Scene.Prompt|GuiObject|false|false|nil
Scene.Prompt.DeviceScale|UIScale|false|false|nil
Scene.Prompt.Pop.PopScale|UIScale|false|false|nil
Scene.Prompt.CratesText|TextLabel|false|false|nil
Scene.Prompt.HitText|TextLabel|false|false|nil
Scene.Bat|GuiObject|false|false|nil
Scene.Bat.DeviceScale|UIScale|false|false|nil
Scene.Bat.Swing|GuiObject|false|false|nil
Marker|GuiObject|false|false|nil
Marker.DeviceScale|UIScale|false|false|nil
Marker.EventIcon|ImageLabel|false|false|nil
Marker.ZoneLabel|TextLabel|false|false|nil
Marker.DistanceLabel|TextLabel|false|false|nil
Marker.ArrowDown|ImageLabel|false|false|nil
Marker.ArrowSide|ImageLabel|false|false|nil
@ Screens UI_Obtained ScreenGui
Dim|GuiObject|false|true|la carte ne se ferme que par OkButton
Card.Icon|ImageLabel|false|true|pas d'image du pack
Card.Tag|TextLabel|false|true|« CASH PACK » n'est pas écrit
Card.ItemName|TextLabel|false|true|le nom du pack n'est pas écrit
Card.GainIcon|GuiObject|false|true|le montant est seul
Card.Gain|TextLabel|false|false|nil
Card.OkButton|GuiButton|false|false|nil
@ Screens UI_CashShop ScreenGui
Window.Packs1|GuiObject|false|false|nil
Window.Packs1.CloseButton|GuiButton|false|false|nil
Window.Packs1.Header|GuiObject|false|true|ni ce qui manque, ni pourquoi
Window.Packs1.Header.TargetImage|ImageLabel|false|true|pas d'image de ce qu'il voulait
Window.Packs1.Header.Need|TextLabel|false|true|ce texte n'est pas écrit
Window.Packs1.Header.TargetName|TextLabel|false|true|ce texte n'est pas écrit
Window.Packs1.Cash720.Effect|TextLabel|false|true|le montant du pack n'est pas écrit
Window.Packs1.Cash720.BuyButton|GuiButton|false|false|nil
Window.Packs1.Cash720.BuyButton.Content.Price|TextLabel|false|true|le prix en Robux n'est pas écrit
Window.Packs2|GuiObject|false|false|nil
Window.Packs2.CloseButton|GuiButton|false|false|nil
Window.Packs2.Header|GuiObject|false|true|ni ce qui manque, ni pourquoi
Window.Packs2.Header.TargetImage|ImageLabel|false|true|pas d'image de ce qu'il voulait
Window.Packs2.Header.Need|TextLabel|false|true|ce texte n'est pas écrit
Window.Packs2.Header.TargetName|TextLabel|false|true|ce texte n'est pas écrit
Window.Packs2.Cash720.Effect|TextLabel|false|true|le montant du pack n'est pas écrit
Window.Packs2.Cash720.BuyButton|GuiButton|false|false|nil
Window.Packs2.Cash720.BuyButton.Content.Price|TextLabel|false|true|le prix en Robux n'est pas écrit
Window.Packs2.Cash60.Effect|TextLabel|false|true|le montant du pack n'est pas écrit
Window.Packs2.Cash60.BuyButton|GuiButton|false|false|nil
Window.Packs2.Cash60.BuyButton.Content.Price|TextLabel|false|true|le prix en Robux n'est pas écrit
Window.Packs3|GuiObject|false|false|nil
Window.Packs3.CloseButton|GuiButton|false|false|nil
Window.Packs3.Header|GuiObject|false|true|ni ce qui manque, ni pourquoi
Window.Packs3.Header.TargetImage|ImageLabel|false|true|pas d'image de ce qu'il voulait
Window.Packs3.Header.Need|TextLabel|false|true|ce texte n'est pas écrit
Window.Packs3.Header.TargetName|TextLabel|false|true|ce texte n'est pas écrit
Window.Packs3.Cash720.Effect|TextLabel|false|true|le montant du pack n'est pas écrit
Window.Packs3.Cash720.BuyButton|GuiButton|false|false|nil
Window.Packs3.Cash720.BuyButton.Content.Price|TextLabel|false|true|le prix en Robux n'est pas écrit
Window.Packs3.Cash60.Effect|TextLabel|false|true|le montant du pack n'est pas écrit
Window.Packs3.Cash60.BuyButton|GuiButton|false|false|nil
Window.Packs3.Cash60.BuyButton.Content.Price|TextLabel|false|true|le prix en Robux n'est pas écrit
Window.Packs3.Cash10.Effect|TextLabel|false|true|le montant du pack n'est pas écrit
Window.Packs3.Cash10.BuyButton|GuiButton|false|false|nil
Window.Packs3.Cash10.BuyButton.Content.Price|TextLabel|false|true|le prix en Robux n'est pas écrit
@ Screens UI_SpeedShop ScreenGui
Window.Packs1|GuiObject|false|false|nil
Window.Packs1.CloseButton|GuiButton|false|false|nil
Window.Packs1.Header|GuiObject|false|true|ni ce qui manque, ni pourquoi
Window.Packs1.Header.TargetImage|ImageLabel|false|true|pas d'image de ce qu'il voulait
Window.Packs1.Header.Need|TextLabel|false|true|ce texte n'est pas écrit
Window.Packs1.Header.TargetName|TextLabel|false|true|ce texte n'est pas écrit
Window.Packs1.Speed480.Effect|TextLabel|false|true|le montant du pack n'est pas écrit
Window.Packs1.Speed480.BuyButton|GuiButton|false|false|nil
Window.Packs1.Speed480.BuyButton.Content.Price|TextLabel|false|true|le prix en Robux n'est pas écrit
Window.Packs2|GuiObject|false|false|nil
Window.Packs2.CloseButton|GuiButton|false|false|nil
Window.Packs2.Header|GuiObject|false|true|ni ce qui manque, ni pourquoi
Window.Packs2.Header.TargetImage|ImageLabel|false|true|pas d'image de ce qu'il voulait
Window.Packs2.Header.Need|TextLabel|false|true|ce texte n'est pas écrit
Window.Packs2.Header.TargetName|TextLabel|false|true|ce texte n'est pas écrit
Window.Packs2.Speed480.Effect|TextLabel|false|true|le montant du pack n'est pas écrit
Window.Packs2.Speed480.BuyButton|GuiButton|false|false|nil
Window.Packs2.Speed480.BuyButton.Content.Price|TextLabel|false|true|le prix en Robux n'est pas écrit
Window.Packs2.Speed60.Effect|TextLabel|false|true|le montant du pack n'est pas écrit
Window.Packs2.Speed60.BuyButton|GuiButton|false|false|nil
Window.Packs2.Speed60.BuyButton.Content.Price|TextLabel|false|true|le prix en Robux n'est pas écrit
Window.Packs3|GuiObject|false|false|nil
Window.Packs3.CloseButton|GuiButton|false|false|nil
Window.Packs3.Header|GuiObject|false|true|ni ce qui manque, ni pourquoi
Window.Packs3.Header.TargetImage|ImageLabel|false|true|pas d'image de ce qu'il voulait
Window.Packs3.Header.Need|TextLabel|false|true|ce texte n'est pas écrit
Window.Packs3.Header.TargetName|TextLabel|false|true|ce texte n'est pas écrit
Window.Packs3.Speed480.Effect|TextLabel|false|true|le montant du pack n'est pas écrit
Window.Packs3.Speed480.BuyButton|GuiButton|false|false|nil
Window.Packs3.Speed480.BuyButton.Content.Price|TextLabel|false|true|le prix en Robux n'est pas écrit
Window.Packs3.Speed60.Effect|TextLabel|false|true|le montant du pack n'est pas écrit
Window.Packs3.Speed60.BuyButton|GuiButton|false|false|nil
Window.Packs3.Speed60.BuyButton.Content.Price|TextLabel|false|true|le prix en Robux n'est pas écrit
Window.Packs3.Speed10.Effect|TextLabel|false|true|le montant du pack n'est pas écrit
Window.Packs3.Speed10.BuyButton|GuiButton|false|false|nil
Window.Packs3.Speed10.BuyButton.Content.Price|TextLabel|false|true|le prix en Robux n'est pas écrit
@ Screens UI_Admin_V16_Phone ScreenGui
StatusLabel|TextLabel|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Header.CloseButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Body|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
GiveSection.KindRow.ItemKindButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
GiveSection.ChoiceList.Template|GuiButton|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
GiveSection.ChoiceList.Template.EntryName|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.EventList.Template|GuiButton|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.EventList.Template.EntryName|TextLabel|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.EventList.Template.Selected|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.LaunchEventButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.StopEventButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.ClearButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.MinutesBox|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
StatsSection.CashBox|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
StatsSection.GiveCashButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
StatsSection.SpeedBox|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
StatsSection.GiveSpeedButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
TeleportSection.ZoneList.Template|GuiButton|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
TitlesSection.GiveTitleButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
TitlesSection.RemoveTitleButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AnnounceSection.AnnounceBox|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AnnounceSection.SecondsBox|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AnnounceSection.SendAllButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PollsSection.PollQuestionBox|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PollsSection.AnswerBox1|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PollsSection.AnswerBox2|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PollsSection.PollDurationList.Template|GuiObject|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PollsSection.LaunchPollButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
MailSection.DayList.Template|GuiObject|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
MailSection.MailList.Template|GuiObject|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
LogSection.LogList.Template|GuiObject|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
DangerSection.ResetList.Template|GuiObject|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
DangerSection.ResetProfileButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
ResetConfirm.ConfirmBox|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
ResetConfirm.ConfirmButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
ResetConfirm.CancelButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
ConfirmDialog.DialogText|TextLabel|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
ConfirmDialog.DialogYesButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
ConfirmDialog.DialogNoButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Tabs.GiveTab|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Tabs.AbuseTab|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Tabs.StatsTab|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Tabs.AnnounceTab|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Tabs.PollsTab|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Tabs.MailTab|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Tabs.LogTab|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Tabs.ResetTab|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
BaseSection.TreadmillRow.TreadmillMinusButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
BaseSection.TreadmillRow.TreadmillPlusButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
BaseSection.ShopLevelRow.ShopLevelMinusButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
BaseSection.ShopLevelRow.ShopLevelPlusButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
BaseSection.RayonsRow.RayonsMinusButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
BaseSection.RayonsRow.RayonsPlusButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Header.PlayerMenuButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Header.LiveMenuButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PlayerMenu.PlayerList.Template|GuiButton|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
LiveMenu.RunningList.Template|GuiObject|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
LiveMenu.RunningList.Template.StopButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
LiveMenu.StopAllButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PlayerMenu.PlayerSearchBox|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
SearchRow.KindMenuButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PowerMenuButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
ScopeMenuButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PlayerSubTabs.SubMoneyButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PlayerSubTabs.SubTeleportButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PlayerSubTabs.SubTitlesButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PlayerSubTabs.SubBaseButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PlayerMenuButton.TargetChipLabel|TextLabel|false|true|cet écran s'ouvre sans lui (L-1055)
ConfirmScrim|GuiObject|false|true|la v16 s'ouvre sans lui (L-1055)
ConfirmDialog.DialogTitle|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
ContextBar.EnvChip|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
PlayerList.Template.EntryName|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
PlayerList.Template.Selected|GuiObject|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.SearchBox|TextBox|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.MutationButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.ChoiceList.Template.ItemIcon|GuiObject|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.KindRow.BoxKindButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.KindRow.TrailKindButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.KindRow.WeaponKindButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.KindRow.GamepassKindButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.KindRow.MegaKindButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
ForceSection.ForceButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
AdminAbuseSection.EventList.Template.StateLabel|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
AdminAbuseSection.EventList.Template.RowIcon|ImageLabel|false|true|la v16 s'ouvre sans lui (L-1055)
RunningList.Template.EntryName|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
RunningList.Template.StateLabel|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
RunningList.Template.Icon|ImageLabel|false|true|la v16 s'ouvre sans lui (L-1055)
AnnounceSection.AnnounceCount|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
AnnounceSection.ClearAnnounceButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
PollsSection.PollLive.EndPollButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection.MegaLockButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
AnnounceSection.ScopeThisButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection.MegaLockBox|TextBox|false|true|la v16 s'ouvre sans lui (L-1055)
PlayerMenu.WeeklyPanel.WeeklyList|GuiObject|false|true|cet écran s'ouvre sans lui (L-1055)
WeeklyList.Template.AwardButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
WeeklyList.Template.Avatar|ImageLabel|false|true|la v16 s'ouvre sans lui (L-1055)
PlayerList.Template.Avatar|ImageLabel|false|true|la v16 s'ouvre sans lui (L-1055)
WeeklyList.Template.HolderLabel|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
WeeklyList.Template.EntryName|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
WeeklyList.Template|GuiObject|true|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection.BoostStatus|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
AnnounceSection.ScopeAllButton.Selected|GuiObject|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection.ClearBoostsButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
WeeklyList.Template.ValueLabel|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection|GuiObject|false|true|la v16 s'ouvre sans lui (L-1055)
AnnounceSection.SendAllButton.Label|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
AnnounceSection.ScopeAllButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
AnnounceSection.ScopeThisButton.Selected|GuiObject|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection.MegaLuckButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection.MegaLuckBox|TextBox|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection.MegaForceButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection.MegaForceBox|TextBox|false|true|la v16 s'ouvre sans lui (L-1055)
PlayerList.Template.UserLabel|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
@ Screens UI_Admin_V16 ScreenGui
StatusLabel|TextLabel|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Header.CloseButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Body|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
GiveSection.KindRow.ItemKindButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
GiveSection.ChoiceList.Template|GuiButton|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
GiveSection.ChoiceList.Template.EntryName|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.EventList.Template|GuiButton|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.EventList.Template.EntryName|TextLabel|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.EventList.Template.Selected|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.LaunchEventButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.StopEventButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.ClearButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.MinutesBox|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
StatsSection.CashBox|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
StatsSection.GiveCashButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
StatsSection.SpeedBox|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
StatsSection.GiveSpeedButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
TeleportSection.ZoneList.Template|GuiButton|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
TitlesSection.GiveTitleButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
TitlesSection.RemoveTitleButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AnnounceSection.AnnounceBox|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AnnounceSection.SecondsBox|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AnnounceSection.SendAllButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PollsSection.PollQuestionBox|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PollsSection.AnswerBox1|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PollsSection.AnswerBox2|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PollsSection.PollDurationList.Template|GuiObject|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
PollsSection.LaunchPollButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
MailSection.DayList.Template|GuiObject|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
MailSection.MailList.Template|GuiObject|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
LogSection.LogList.Template|GuiObject|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
DangerSection.ResetList.Template|GuiObject|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
DangerSection.ResetProfileButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
ResetConfirm.ConfirmBox|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
ResetConfirm.ConfirmButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
ResetConfirm.CancelButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
ConfirmDialog.DialogText|TextLabel|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
ConfirmDialog.DialogYesButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
ConfirmDialog.DialogNoButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Tabs.GiveTab|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Tabs.AbuseTab|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Tabs.StatsTab|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Tabs.AnnounceTab|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Tabs.PollsTab|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Tabs.MailTab|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Tabs.LogTab|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
Tabs.ResetTab|GuiObject|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
BaseSection.TreadmillRow.TreadmillMinusButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
BaseSection.TreadmillRow.TreadmillPlusButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
BaseSection.ShopLevelRow.ShopLevelMinusButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
BaseSection.ShopLevelRow.ShopLevelPlusButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
BaseSection.RayonsRow.RayonsMinusButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
BaseSection.RayonsRow.RayonsPlusButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
TargetSection.PlayerList.Template|GuiButton|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.SelectAllButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.FactorList.Template|GuiButton|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.FactorBox|TextBox|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.ScopeThisButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.ScopeAllButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.RunningList.Template|GuiObject|true|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.RunningList.Template.StopButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.StopAllButton|GuiButton|false|true|écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)
AdminAbuseSection.AbuseStatus|TextLabel|false|true|cet écran s'ouvre sans lui (L-1055)
ForceSection.WeightBox|TextBox|false|true|cet écran s'ouvre sans lui (L-1055)
PollsSection.PollStatus|TextLabel|false|true|cet écran s'ouvre sans lui (L-1055)
PollsSection.PollLive.PollResultList.Template|GuiObject|true|true|cet écran s'ouvre sans lui (L-1055)
MailSection.CountLabel|TextLabel|false|true|cet écran s'ouvre sans lui (L-1055)
Header.RoleChip|GuiButton|false|true|cet écran s'ouvre sans lui (L-1055)
ConfirmScrim|GuiObject|false|true|la v16 s'ouvre sans lui (L-1055)
ConfirmDialog.DialogTitle|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
ContextBar.EnvChip|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
PlayerList.Template.EntryName|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
PlayerList.Template.Selected|GuiObject|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.SearchBox|TextBox|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.MutationButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.ChoiceList.Template.ItemIcon|GuiObject|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.KindRow.BoxKindButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.KindRow.TrailKindButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.KindRow.WeaponKindButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.KindRow.GamepassKindButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.KindRow.MegaKindButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
ForceSection.ForceButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
AdminAbuseSection.EventList.Template.StateLabel|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
AdminAbuseSection.EventList.Template.RowIcon|ImageLabel|false|true|la v16 s'ouvre sans lui (L-1055)
RunningList.Template.EntryName|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
RunningList.Template.StateLabel|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
RunningList.Template.Icon|ImageLabel|false|true|la v16 s'ouvre sans lui (L-1055)
AnnounceSection.AnnounceCount|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
AnnounceSection.ClearAnnounceButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
PollsSection.PollLive.EndPollButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection.MegaLockButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
PlayerSubTabs.SubTitlesButton|GuiButton|false|true|cet écran s'ouvre sans lui (L-1055)
AnnounceSection.SendAllButton.Label|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
WeeklyList.Template.AwardButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
WeeklyList.Template.Avatar|ImageLabel|false|true|la v16 s'ouvre sans lui (L-1055)
WeeklyList.Template.HolderLabel|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
WeeklyList.Template.EntryName|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection.BoostStatus|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection.ClearBoostsButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
PlayerList.Template.Avatar|ImageLabel|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection.MegaLockBox|TextBox|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection|GuiObject|false|true|la v16 s'ouvre sans lui (L-1055)
AnnounceSection.ScopeAllButton.Selected|GuiObject|false|true|la v16 s'ouvre sans lui (L-1055)
AnnounceSection.ScopeAllButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
AnnounceSection.ScopeThisButton.Selected|GuiObject|false|true|la v16 s'ouvre sans lui (L-1055)
AnnounceSection.ScopeThisButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
WeeklyList.Template.ValueLabel|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
PlayerSubTabs.SubMoneyButton|GuiButton|false|true|cet écran s'ouvre sans lui (L-1055)
TitlesSection.WeeklyList|GuiObject|false|true|cet écran s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection.MegaLuckButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection.MegaLuckBox|TextBox|false|true|la v16 s'ouvre sans lui (L-1055)
PlayerSubTabs.SubTeleportButton|GuiButton|false|true|cet écran s'ouvre sans lui (L-1055)
TargetSection.PlayerSearchBox|TextBox|false|true|cet écran s'ouvre sans lui (L-1055)
WeeklyList.Template|GuiObject|true|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection.MegaForceButton|GuiButton|false|true|la v16 s'ouvre sans lui (L-1055)
GiveSection.TargetBoostSection.MegaForceBox|TextBox|false|true|la v16 s'ouvre sans lui (L-1055)
PlayerSubTabs.SubBaseButton|GuiButton|false|true|cet écran s'ouvre sans lui (L-1055)
PlayerList.Template.UserLabel|TextLabel|false|true|la v16 s'ouvre sans lui (L-1055)
@ Screens UI_PadHints ScreenGui
PadBack|GuiObject|false|true|« B : fermer » n'est pas montré à la manette (L-980)
PadBack.KeyIcon|ImageLabel|false|true|l'image de la touche B n'est pas écrite
+ Screens UI_Hotbar
Bar.PadPrev|GuiObject|false|true|L1 n'est pas montré à la manette (L-980)
Bar.PadNext|GuiObject|false|true|R1 n'est pas montré à la manette (L-980)
@ Screens UI_Explain ScreenGui
Card.Message|TextLabel|false|true|petit message du bas à la place
@ Screens UI_LockDuel ScreenGui
Dim|nil|false|false|nil
Stage.Fit|UIScale|false|false|nil
Stage.Versus|ImageLabel|false|false|nil
Stage.Versus.VersusText|TextLabel|false|false|nil
Stage.Bands.OwnerBand.Speed|nil|false|false|nil
Stage.Bands.OwnerBand.Owner.Portrait|ViewportFrame|false|false|nil
Stage.Bands.OwnerBand.Owner_Text.PlayerName|TextLabel|false|false|nil
Stage.Bands.OwnerBand.Owner_Text.PlayerNameShadow|TextLabel|false|false|nil
Stage.Bands.ThiefBand.Speed|nil|false|false|nil
Stage.Bands.ThiefBand.Thief_1_Text.Role|TextLabel|false|false|nil
Stage.Bands.ThiefBand.Thief_1_Text.RoleShadow|TextLabel|false|false|nil
Stage.Bands.ThiefBand.Thief_1.Portrait|ViewportFrame|false|false|nil
Stage.Bands.ThiefBand.Thief_1_Text.PlayerName|TextLabel|false|false|nil
Stage.Bands.ThiefBand.Thief_1_Text.PlayerNameShadow|TextLabel|false|false|nil
Stage.Bands.ThiefBand.Thief_2.Portrait|ViewportFrame|false|false|nil
Stage.Bands.ThiefBand.Thief_2_Text.PlayerName|TextLabel|false|false|nil
Stage.Bands.ThiefBand.Thief_2_Text.PlayerNameShadow|TextLabel|false|false|nil
Stage.Bands.ThiefBand.Thief_3.Portrait|ViewportFrame|false|false|nil
Stage.Bands.ThiefBand.Thief_3_Text.PlayerName|TextLabel|false|false|nil
Stage.Bands.ThiefBand.Thief_3_Text.PlayerNameShadow|TextLabel|false|false|nil
Stage.Bands.ThiefBand.Thief_4.Portrait|ViewportFrame|false|false|nil
Stage.Bands.ThiefBand.Thief_4_Text.PlayerName|TextLabel|false|false|nil
Stage.Bands.ThiefBand.Thief_4_Text.PlayerNameShadow|TextLabel|false|false|nil
Stage.Bands.ThiefBand.Thief_5.Portrait|ViewportFrame|false|false|nil
Stage.Bands.ThiefBand.Thief_5_Text.PlayerName|TextLabel|false|false|nil
Stage.Bands.ThiefBand.Thief_5_Text.PlayerNameShadow|TextLabel|false|false|nil
@ Screens UI_AlarmBands ScreenGui
Broken|GuiObject|false|true|Broken ne se montre pas
Broken.RewardText|TextLabel|false|true|Broken : RewardText pas écrit
DawnWon|GuiObject|false|true|DawnWon ne se montre pas
DawnWon.NightText|TextLabel|false|true|DawnWon : NightText pas écrit
DawnLost|GuiObject|false|true|DawnLost ne se montre pas
DawnLost.KeepText|TextLabel|false|true|DawnLost : KeepText pas écrit
DawnLost.KeepCount|TextLabel|false|true|DawnLost : KeepCount pas écrit
@ Screens UI_AlarmTop ScreenGui
Reminder|GuiObject|false|true|Reminder ne se montre pas
Reminder.DawnTimer|TextLabel|false|true|Reminder : DawnTimer pas écrit
Announce|GuiObject|false|true|Announce ne se montre pas
Announce.OwnerLabel|TextLabel|false|true|Announce : OwnerLabel pas écrit
Marker|GuiObject|false|true|Marker ne se montre pas
Marker.OwnerLabel|TextLabel|false|true|Marker : OwnerLabel pas écrit
Marker.DistanceLabel|TextLabel|false|true|Marker : DistanceLabel pas écrit
@ Screens UI_EventTop ScreenGui
Row|Frame|false|false|nil
Row.DeviceScale|UIScale|false|false|nil
RowHit|GuiButton|false|false|nil
Looks|Folder|false|false|nil
CardFull|Frame|true|false|nil
CardFull.Pop.PopScale|UIScale|false|false|nil
CardShort|Frame|true|false|nil
CardShort.Pop.PopScale|UIScale|false|false|nil
Tile|Frame|true|false|nil
Tile.Pop.PopScale|UIScale|false|false|nil
CardMore|Frame|true|false|nil
CardMore.Pop.PopScale|UIScale|false|false|nil
CardTarget|Frame|true|false|nil
CardTarget.Pop.PopScale|UIScale|false|false|nil
StartEvent|Frame|true|false|nil
StartEvent.Pop.PopScale|UIScale|false|false|nil
StartBoosts2|Frame|true|false|nil
StartBoosts2.Pop.PopScale|UIScale|false|false|nil
StartBoosts3|Frame|true|false|nil
StartBoosts3.Pop.PopScale|UIScale|false|false|nil
StartBoosts4|Frame|true|false|nil
StartBoosts4.Pop.PopScale|UIScale|false|false|nil
StartBoosts5|Frame|true|false|nil
StartBoosts5.Pop.PopScale|UIScale|false|false|nil
Recap|Frame|true|false|nil
Recap.Pop.PopScale|UIScale|false|false|nil
LastSeconds|Frame|true|false|nil
LastSeconds.Pop.PopScale|UIScale|false|false|nil
ListPanel|Frame|true|false|nil
ListPanel.Pop.PopScale|UIScale|false|false|nil
CardFull.Pop.Face.Look|UIGradient|false|false|nil
CardFull.Pop.RedEdge|Frame|false|false|nil
CardFull.Pop.RedFace|Frame|false|false|nil
CardShort.Pop.Face.Look|UIGradient|false|false|nil
CardShort.Pop.RedEdge|Frame|false|false|nil
CardShort.Pop.RedFace|Frame|false|false|nil
Tile.Pop.Face.Look|UIGradient|false|false|nil
Tile.Pop.RedEdge|Frame|false|false|nil
Tile.Pop.RedFace|Frame|false|false|nil
CardTarget.Pop.Face.Look|UIGradient|false|false|nil
CardTarget.Pop.RedEdge|Frame|false|false|nil
CardTarget.Pop.RedFace|Frame|false|false|nil
CardFull.Pop.Body.EventTitle|TextLabel|false|false|nil
CardFull.Pop.Body.EffectText|TextLabel|false|false|nil
CardFull.Pop.Body.EventTimer|TextLabel|false|false|nil
CardFull.Pop.Body.BoostList.Template.Pop.FactorLabel|TextLabel|false|false|nil
CardFull.Pop.Body.EventIcon|ImageLabel|false|false|nil
CardFull.Pop.Body.BoostList.Template.Pop.Icon|ImageLabel|false|false|nil
CardFull.Pop.Mutation.MutationTag|TextLabel|false|false|nil
CardFull.Pop.Mutation.MutationFactor|TextLabel|false|false|nil
CardShort.Pop.FactorLabel|TextLabel|false|false|nil
CardShort.Pop.EventTitle|TextLabel|false|false|nil
CardShort.Pop.EventTimer|TextLabel|false|false|nil
CardShort.Pop.EventIcon|ImageLabel|false|false|nil
Tile.Pop.EventTimer|TextLabel|false|false|nil
Tile.Pop.EventIcon|ImageLabel|false|false|nil
CardMore.Pop.MoreLabel|TextLabel|false|false|nil
CardTarget.Pop.TitleRow.EventTitle|TextLabel|false|false|nil
CardTarget.Pop.TitleRow.ZoneLabel|TextLabel|false|false|nil
CardTarget.Pop.EventTimer|TextLabel|false|false|nil
CardTarget.Pop.HPBar.HPText|TextLabel|false|false|nil
CardTarget.Pop.EventIcon|ImageLabel|false|false|nil
CardTarget.Pop.HPBar.Fill|Frame|false|false|nil
StartEvent.Pop.EventTitle|TextLabel|false|false|nil
StartEvent.Pop.EventTimer|TextLabel|false|false|nil
StartEvent.Pop.BoostList.Template.Pop.FactorLabel|TextLabel|false|false|nil
StartEvent.Pop.MutationRow.EffectText|TextLabel|false|false|nil
StartEvent.Pop.MutationRow.MutationFactor|TextLabel|false|false|nil
StartEvent.Pop.EventIcon|ImageLabel|false|false|nil
StartEvent.Pop.BoostList.Template.Pop.Icon|ImageLabel|false|false|nil
StartEvent.Pop.EventIcon.PopScale|UIScale|false|false|nil
StartEvent.Pop.EventTitle.PopScale|UIScale|false|false|nil
StartEvent.Pop.EventTimer.PopScale|UIScale|false|false|nil
StartEvent.Pop.MutationRow.PopScale|UIScale|false|false|nil
StartEvent.Pop.BoostList.Template.Pop.PopScale|UIScale|false|false|nil
StartBoosts2.Pop.EventTitleSide|TextLabel|false|false|nil
StartBoosts2.Pop.EventTitle|TextLabel|false|false|nil
StartBoosts2.Pop.EventTimer|TextLabel|false|false|nil
StartBoosts2.Pop.EventTitle.PopScale|UIScale|false|false|nil
StartBoosts2.Pop.EventTimer.PopScale|UIScale|false|false|nil
StartBoosts2.Pop.BoostList.Template.Pop.PopScale|UIScale|false|false|nil
StartBoosts2.Pop.BoostList.Template.Pop.SameTime.FactorLabel|TextLabel|false|false|nil
StartBoosts2.Pop.BoostList.Template.Pop.SameTime.BoostName|TextLabel|false|false|nil
StartBoosts2.Pop.BoostList.Template.Pop.SameTime.Icon|ImageLabel|false|false|nil
StartBoosts2.Pop.BoostList.Template.Pop.OwnTime.FactorLabel|TextLabel|false|false|nil
StartBoosts2.Pop.BoostList.Template.Pop.OwnTime.BoostName|TextLabel|false|false|nil
StartBoosts2.Pop.BoostList.Template.Pop.OwnTime.Icon|ImageLabel|false|false|nil
StartBoosts2.Pop.BoostList.Template.Pop.SameTimeLong.FactorLabel|TextLabel|false|false|nil
StartBoosts2.Pop.BoostList.Template.Pop.SameTimeLong.BoostName|TextLabel|false|false|nil
StartBoosts2.Pop.BoostList.Template.Pop.SameTimeLong.Icon|ImageLabel|false|false|nil
StartBoosts2.Pop.BoostList.Template.Pop.OwnTimeLong.FactorLabel|TextLabel|false|false|nil
StartBoosts2.Pop.BoostList.Template.Pop.OwnTimeLong.BoostName|TextLabel|false|false|nil
StartBoosts2.Pop.BoostList.Template.Pop.OwnTimeLong.Icon|ImageLabel|false|false|nil
StartBoosts3.Pop.EventTitle|TextLabel|false|false|nil
StartBoosts3.Pop.EventTimer|TextLabel|false|false|nil
StartBoosts3.Pop.EventTitle.PopScale|UIScale|false|false|nil
StartBoosts3.Pop.EventTimer.PopScale|UIScale|false|false|nil
StartBoosts3.Pop.BoostList.Template.Pop.PopScale|UIScale|false|false|nil
StartBoosts3.Pop.BoostList.Template.Pop.SameTime.FactorLabel|TextLabel|false|false|nil
StartBoosts3.Pop.BoostList.Template.Pop.SameTime.BoostName|TextLabel|false|false|nil
StartBoosts3.Pop.BoostList.Template.Pop.SameTime.Icon|ImageLabel|false|false|nil
StartBoosts3.Pop.BoostList.Template.Pop.OwnTime.FactorLabel|TextLabel|false|false|nil
StartBoosts3.Pop.BoostList.Template.Pop.OwnTime.BoostName|TextLabel|false|false|nil
StartBoosts3.Pop.BoostList.Template.Pop.OwnTime.Icon|ImageLabel|false|false|nil
StartBoosts3.Pop.BoostList.Template.Pop.SameTimeLong.FactorLabel|TextLabel|false|false|nil
StartBoosts3.Pop.BoostList.Template.Pop.SameTimeLong.BoostName|TextLabel|false|false|nil
StartBoosts3.Pop.BoostList.Template.Pop.SameTimeLong.Icon|ImageLabel|false|false|nil
StartBoosts3.Pop.BoostList.Template.Pop.OwnTimeLong.FactorLabel|TextLabel|false|false|nil
StartBoosts3.Pop.BoostList.Template.Pop.OwnTimeLong.BoostName|TextLabel|false|false|nil
StartBoosts3.Pop.BoostList.Template.Pop.OwnTimeLong.Icon|ImageLabel|false|false|nil
StartBoosts4.Pop.EventTitle|TextLabel|false|false|nil
StartBoosts4.Pop.EventTimer|TextLabel|false|false|nil
StartBoosts4.Pop.EventTitle.PopScale|UIScale|false|false|nil
StartBoosts4.Pop.EventTimer.PopScale|UIScale|false|false|nil
StartBoosts4.Pop.BoostList.Template.Pop.PopScale|UIScale|false|false|nil
StartBoosts4.Pop.BoostList.Template.Pop.SameTime.FactorLabel|TextLabel|false|false|nil
StartBoosts4.Pop.BoostList.Template.Pop.SameTime.BoostName|TextLabel|false|false|nil
StartBoosts4.Pop.BoostList.Template.Pop.SameTime.Icon|ImageLabel|false|false|nil
StartBoosts4.Pop.BoostList.Template.Pop.OwnTime.FactorLabel|TextLabel|false|false|nil
StartBoosts4.Pop.BoostList.Template.Pop.OwnTime.BoostName|TextLabel|false|false|nil
StartBoosts4.Pop.BoostList.Template.Pop.OwnTime.Icon|ImageLabel|false|false|nil
StartBoosts5.Pop.EventTitle|TextLabel|false|false|nil
StartBoosts5.Pop.EventTimer|TextLabel|false|false|nil
StartBoosts5.Pop.EventTitle.PopScale|UIScale|false|false|nil
StartBoosts5.Pop.EventTimer.PopScale|UIScale|false|false|nil
StartBoosts5.Pop.BoostList.Template.Pop.PopScale|UIScale|false|false|nil
StartBoosts5.Pop.BoostList.Template.Pop.SameTime.FactorLabel|TextLabel|false|false|nil
StartBoosts5.Pop.BoostList.Template.Pop.SameTime.BoostName|TextLabel|false|false|nil
StartBoosts5.Pop.BoostList.Template.Pop.SameTime.Icon|ImageLabel|false|false|nil
StartBoosts5.Pop.BoostList.Template.Pop.OwnTime.FactorLabel|TextLabel|false|false|nil
StartBoosts5.Pop.BoostList.Template.Pop.OwnTime.BoostName|TextLabel|false|false|nil
StartBoosts5.Pop.BoostList.Template.Pop.OwnTime.Icon|ImageLabel|false|false|nil
Recap.Pop.EventTitle|TextLabel|false|false|nil
Recap.Pop.CashGained.AmountLabel|TextLabel|false|false|nil
Recap.Pop.ItemsGained.AmountLabel|TextLabel|false|false|nil
Recap.Pop.EventIcon|ImageLabel|false|false|nil
Recap.Pop.ItemsGained.Icon|ImageLabel|false|false|nil
LastSeconds.Pop.EventTitle|TextLabel|false|false|nil
LastSeconds.Pop.EventNumber|TextLabel|false|false|nil
LastSeconds.Pop.EventNumber.PopScale|UIScale|false|false|nil
ListPanel.Pop.List.Template.BoostName|TextLabel|false|false|nil
ListPanel.Pop.List.Template.SourceText|TextLabel|false|false|nil
ListPanel.Pop.List.Template.EventTimer|TextLabel|false|false|nil
ListPanel.Pop.List.Template.Icon|ImageLabel|false|false|nil
StartEvent.Pop.TitleShadow|TextLabel|false|true|le titre de l'annonce sans son ombre (L-1053)
StartEvent.Pop.ActionText|TextLabel|false|true|l'annonce ne dit pas quoi faire (L-1053)
@ Billboards BB_OutOfOrder BillboardGui
Panel.Siren|ImageLabel|false|true|la sirène ne clignote pas
@ Billboards BB_Prompt BillboardGui
Card.Action|TextLabel|false|false|nil
Card.Object|TextLabel|false|true|le nom de l'objet n'est pas écrit
Card.Key|TextLabel|false|true|la touche du clavier n'est pas écrite
Card.KeyIcon|ImageLabel|false|true|ni doigt ni bouton de manette
Card.HoldBar.HoldFill|GuiObject|false|true|le maintien ne se voit pas
+ Screens UI_HUD
TopItemsButton|GuiButton|false|true|les gros objets ne s'ouvrent pas
UpdatesButton|GuiButton|false|true|les mises à jour ne s'ouvrent pas depuis le HUD
+ Screens UI_Announce
BigAnnounce.RarityBack|ImageLabel|false|true|fond de la grande annonce sans couleur de rareté (L-1008)
BoxCard|GuiObject|false|true|annonce des caisses rares dans Banner (L-1013)
BoxCard.Fond|ImageLabel|false|true|annonce des caisses rares dans Banner (L-1013)
BoxCard.Message|TextLabel|false|true|annonce des caisses rares dans Banner (L-1013)
BoxCard.Detail|TextLabel|false|true|annonce des caisses rares dans Banner (L-1013)
BoxCard.Icon|ImageLabel|false|true|annonce des caisses rares dans Banner (L-1013)
BoxCard.Detail.Gold|UIGradient|false|true|annonce des caisses rares dans Banner (L-1013)
+ Screens UI_TheftAlert
Banner.TimerPlate|nil|false|true|l'écran d'avant : les noms des voleurs dans ThiefName, pas de cartes dessous (L-1050)
Banner.TimerPlate.Timer|TextLabel|false|true|pas de décompte dans le bandeau (L-1050)
ItemViewport|ViewportFrame|false|true|pas d'objet volé en 3D (L-898)
+ Billboards BB_Item
StolenLabel|TextLabel|false|true|le nombre de vols n'est pas affiché (L-1007)
+ Billboards BB_Carry
StolenLabel|TextLabel|false|true|le nombre de vols n'est pas affiché (L-1007)
+ Screens UI_Wheel
Wheel.Segment_01.WinGlow|GuiObject|false|true|la part gagnante ne clignote pas (L-350)
Wheel.Segment_02.WinGlow|GuiObject|false|true|la part gagnante ne clignote pas (L-350)
Wheel.Segment_03.WinGlow|GuiObject|false|true|la part gagnante ne clignote pas (L-350)
Wheel.Segment_04.WinGlow|GuiObject|false|true|la part gagnante ne clignote pas (L-350)
Wheel.Segment_05.WinGlow|GuiObject|false|true|la part gagnante ne clignote pas (L-350)
Wheel.Segment_06.WinGlow|GuiObject|false|true|la part gagnante ne clignote pas (L-350)
Wheel.Segment_07.WinGlow|GuiObject|false|true|la part gagnante ne clignote pas (L-350)
Wheel.Segment_08.WinGlow|GuiObject|false|true|la part gagnante ne clignote pas (L-350)
+ Screens UI_Escape
SecuredBanner|GuiObject|false|true|sans lui, l'ancien écran « ITEM SECURED »
SecuredBanner.ItemIcon|ImageLabel|false|true|nil
SecuredBanner.Glow|ImageLabel|false|true|nil
SecuredBanner.StyleCommon|ImageLabel|false|true|nil
SecuredBanner.StyleUncommon|ImageLabel|false|true|nil
SecuredBanner.StyleRare|ImageLabel|false|true|nil
SecuredBanner.StyleEpic|ImageLabel|false|true|nil
SecuredBanner.StyleLegendary|ImageLabel|false|true|nil
SecuredBanner.StyleMythic|ImageLabel|false|true|nil
SecuredBanner.StyleSecret|ImageLabel|false|true|nil
SecuredBanner.ItemName|TextLabel|false|true|nil
SecuredBanner.Rarity|TextLabel|false|true|nil
SecuredBanner.Income|TextLabel|false|true|nil
- Screens UI_GiftPicker
Root.CloseButton|GuiButton|false|true|l'écran se ferme avec la boutique ou au choix d'un joueur seulement
+ Screens UI_GiftPicker
Root.CloseButton|GuiButton|false|false|nil
Root.Empty|GuiObject|false|true|« No other player on this server » écrit dans le titre
- Screens UI_RobuxShop_v2
Crate.Odd_6.Chance|nil|false|true|la chance de cette case n'est pas écrite
+ Screens UI_RobuxShop_v2
DealsSection|GuiObject|false|true|les cartes ×N Cash, ×N Speed et ×N Luck vont dans GamepassesSection (L-1008, L-1035)
DealsSection.Grid.Template_DoubleCash|GuiObject|true|true|avec DealsSection, cette échelle va dans GamepassesSection (L-1008, L-1035)
DealsSection.Grid.Template_DoubleSpeed|GuiObject|true|true|avec DealsSection, cette échelle va dans GamepassesSection (L-1008, L-1035)
DealsSection.Grid.Template_DoubleLuck|GuiObject|true|true|avec DealsSection, cette échelle va dans GamepassesSection (L-1008, L-1035)
ShieldSection.Grid.Template_BaseShield24h.BuyButton|GuiButton|false|true|avec sa carte, cette durée ne s'achète pas (L-981)
ShieldSection.Grid.Template_BaseShield72h.BuyButton|GuiButton|false|true|avec sa carte, cette durée ne s'achète pas (L-981)
ShieldSection.Grid.Template_BaseShield72h|GuiObject|true|true|avec ShieldSection, cette durée n'est pas montrée (L-981)
ShieldSection.Grid.Template_BaseShield1h.BuyButton|GuiButton|false|true|avec sa carte, cette durée ne s'achète pas (L-981)
ShieldSection.Grid.Template_BaseShield1h|GuiObject|true|true|avec ShieldSection, cette durée n'est pas montrée (L-981)
ShieldSection|GuiObject|false|true|les durées du bouclier de base vont dans BoostsSection (L-981)
ShieldSection.Grid.Template_BaseShield24h|GuiObject|true|true|avec ShieldSection, cette durée n'est pas montrée (L-981)
Crate.Odd_6.Chance|nil|false|true|normal avec l'écran à 5 cases (L-985, ExclusiveCrateFive) ; avec la caisse à 6 objets, la caisse n'est pas vendue
+ Screens UI_HelpInvite
Card.Icon|ImageLabel|false|true|nil
Card.SpeedButton|GuiButton|false|true|l'offre de Speed ouvre la boutique Robux
Card.SpeedButton.Price|GuiObject|false|true|prix de l'offre pas affiché
Card.SpeedButton.Price.Amount|TextLabel|false|true|prix de l'offre pas affiché
Card.SpeedOffer|Frame|false|true|l'offre s'écrit dans Message
Card.SpeedOffer.OfferIcon|ImageLabel|false|true|pas d'icône du palier
Card.SpeedOffer.OfferTitle|TextLabel|false|true|texte de Clément, le code ne l'écrit pas
Card.SpeedOffer.OfferLine|TextLabel|false|true|le palier de l'offre n'est pas écrit
+ Screens UI_Chase
RunBanner|GuiObject|false|true|RUN! ne compte pas dans l'ordre des bandeaux (L-1045)
+ Screens UI_ZoneBanner
Banner.ZoneIcon|ImageLabel|false|true|pas d'emblème de zone (L-1045)
Banner.Band.Body.UIGradient|UIGradient|false|true|pas de couleur de zone (L-1045)
Banner.ZoneName.Look|UIGradient|false|true|l'entrée de zone d'avant (L-1053)
Banner.ZoneShadow|TextLabel|false|true|le nom de la zone sans son ombre (L-1053)
+ Screens UI_EventTop
Looks.Gift_Z3_Hoverboard|Folder|false|true|ni case ni annonce pour le cadeau du tuto (TutoGiftShown)
+ Screens UI_TutoReward
Stage.RewardLabel|TextLabel|false|true|l'écran ne dit pas que c'est une récompense (TutoGiftShown)
Stage.UnlockHint|TextLabel|false|true|l'écran ne dit pas quand l'objet s'ouvre (TutoGiftShown)
+ Billboards BB_AntiTheft
RewardLabel|TextLabel|false|true|pas de « Your reward » au-dessus du cadeau du tuto (posé caché ; TutoGiftShown)
PHOTO
my $lua = "PHOTO_2312 = [==========[\n$photo]==========]\n" . <<'LUA';
do
	local grp, remove = nil, false
	for line in string.gmatch(PHOTO_2312, "[^\n]+") do
		local mark, kind, name, class = string.match(line, "^([@%+%-]) (%a+) ([%w_]+) ?(%a*)$")
		if mark == "@" then
			assert(gb[kind][name] == nil, "a312.pl : écran déjà dans la photo : " .. name)
			grp, remove = { entries = 1, required = false, set = {}, n = 0, class = class, list = {} }, false
			gb[kind][name] = grp
		elseif mark ~= nil then
			grp, remove = assert(gb[kind][name], "a312.pl : écran absent de la photo : " .. name), mark == "-"
		else
			assert((grp.set[line] ~= nil) == remove, "a312.pl : ligne déjà posée ou introuvable : " .. line)
			grp.set[line] = if remove then nil else 1
		end
	end
end
LUA
if (/^local gb, ga = groups\(before\), groups\(after\)\n/m) {
	s/^(local gb, ga = groups\(before\), groups\(after\)\n)/$1$lua/m;
	open(my $o, ">>", $ENV{PATCH_OK});
}
