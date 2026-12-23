# Passe « dev » (LuckP3Dev) : plus de ×N tiré au hasard à l'ouverture (Cantin 18/12, Config/LuckP3) ; sans boost, la luck de départ est ×1.
# V2b et V3 du banc attendent déjà ×2 après une réussite (1 + 1).
if (s/(if MODE == "dev" then\n\tlocal base = )2\n/${1}1\n/) { open(my $o, ">>", $ENV{PATCH_OK}); }
# F10 et L23 : unités et plages des zones 7 à 12 préparées, éteintes (Cantin 22/12, zones8a12) : × 100 par zone, comme les six premières.
if (s/== "1,100,10000,1000000,100000000,10000000000", "F10/== "1,100,10000,1000000,100000000,10000000000,1000000000000," .. table.concat({ 1e14, 1e16, 1e18, 1e20, 1e22 }, ","), "F10/) { open(my $o, ">>", $ENV{PATCH_OK}); }
if (s/Rule\.OpenUnit\(7\) == nil/Rule.OpenUnit(13) == nil and Rule.OpenUnit(12) == 1e22/) { open(my $o, ">>", $ENV{PATCH_OK}); }
