# X = true dans le fichier (f0cd3ef2, Cantin 17/12). Le lecteur est vérifié dans les 5 cas : fichier (PROD et DEV), Dev seul (PROD et DEV), X seul, tout coupé.
my $n = 0;
$n++ if s/FeaturesV\.VehicleBoxZoneRarity == false and FeaturesV\.VehicleBoxZoneRarityDev == true/FeaturesV.VehicleBoxZoneRarity == true and FeaturesV.VehicleBoxZoneRarityDev == true/;
s/V1 Config\/Features : VehicleBoxZoneRarity = false \(PROD\)/V1 Config\/Features : VehicleBoxZoneRarity = true (PROD, 17\/12)/;
$n++ if s/check\(reader\(file, false\)\(\) == false and reader\(file, true\)\(\) == true/check(reader(file, false)() == true and reader(file, true)() == true\n\t\t\tand reader({ VehicleBoxZoneRarity = false, VehicleBoxZoneRarityDev = true }, false)() == false\n\t\t\tand reader({ VehicleBoxZoneRarity = false, VehicleBoxZoneRarityDev = true }, true)() == true/;
s/V3 lecteur : fichier en PROD coupé, en DEV allumé ;/V3 lecteur : fichier allumé partout ; XDev seul : DEV seulement ;/;
# Cantin 23/12 (« garder zone 6 pour le dernier camion », L-1028) : la zone d'un colis d'événement passe par EventReference ; W2 lit la ligne neuve,
# et tagOf (D2 à D7) suit le même chemin que le jeu. Attentes gardées : zone 6, aucune étiquette, zone 7 ouverte ou non.
my $m = 0;
$m++ if s/"ZoneBoxEverywhere\.ZoneOf\(entry\.Rule, truck\.Zone\)"/"ZoneBoxEverywhere.ZoneOf(entry.Rule, ZoneBoxEverywhere.EventReference(entry.Rule, truck.Zone))"/;
$m++ if s/ZBE2\.ZoneOf\(ruleName, placeZone\)/ZBE2.ZoneOf(ruleName, ZBE2.EventReference(ruleName, placeZone))/;
die "a517.pl : EventReference, $m sur 2\n" if /"W2 camion/ && $m != 2;
if ($n == 2) { open(my $o, ">>", $ENV{PATCH_OK}); }
