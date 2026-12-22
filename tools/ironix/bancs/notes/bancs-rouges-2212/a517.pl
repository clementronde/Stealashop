# X = true dans le fichier (f0cd3ef2, Cantin 17/12). Le lecteur est vérifié dans les 5 cas : fichier (PROD et DEV), Dev seul (PROD et DEV), X seul, tout coupé.
my $n = 0;
$n++ if s/FeaturesV\.VehicleBoxZoneRarity == false and FeaturesV\.VehicleBoxZoneRarityDev == true/FeaturesV.VehicleBoxZoneRarity == true and FeaturesV.VehicleBoxZoneRarityDev == true/;
s/V1 Config\/Features : VehicleBoxZoneRarity = false \(PROD\)/V1 Config\/Features : VehicleBoxZoneRarity = true (PROD, 17\/12)/;
$n++ if s/check\(reader\(file, false\)\(\) == false and reader\(file, true\)\(\) == true/check(reader(file, false)() == true and reader(file, true)() == true\n\t\t\tand reader({ VehicleBoxZoneRarity = false, VehicleBoxZoneRarityDev = true }, false)() == false\n\t\t\tand reader({ VehicleBoxZoneRarity = false, VehicleBoxZoneRarityDev = true }, true)() == true/;
s/V3 lecteur : fichier en PROD coupé, en DEV allumé ;/V3 lecteur : fichier allumé partout ; XDev seul : DEV seulement ;/;
if ($n == 2) { open(my $o, ">>", $ENV{PATCH_OK}); }
