# I0b : remotes ajoutés après TreadmillAdResult, admis un par un. StoreSmash* (575d18d1, 17/12), AdminAnnounceClear et
# AdminAnnouncementClear (d967a436, 17/12), UseGear et BuyGear (105001a3, 21/12), NotificationPrompted (47caf5d9), Wanted
# (539c38a9) et PurchaseShown (56604e8f), 22/12. Un remote pas nommé ici reste refusé.
if (s/(\nlocal after = true\n)(?=for r = \(rank or last\) \+ 1, last do\n)/\nfor _, n in { "StoreSmashStarted", "StoreSmashImpact", "StoreSmashExit", "StoreSmashEnded", "AdminAnnounceClear", "AdminAnnouncementClear", "UseGear", "BuyGear", "NotificationPrompted", "Wanted", "PurchaseShown" } do LATER[n] = true end$1/) {
	open(my $o, ">>", $ENV{PATCH_OK});
}
