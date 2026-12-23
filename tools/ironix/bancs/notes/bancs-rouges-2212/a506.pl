# 25 → 26 commandes, et la 26e nommée : GiveWeapon (même correction qu'a98).
if (s/#Admin\.Commands == 25,/#Admin.Commands == 26 and Admin.ById.GiveWeapon ~= nil,/g) { open(my $o, ">>", $ENV{PATCH_OK}); }
