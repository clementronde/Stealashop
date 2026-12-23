# Seul le niveau 1 baisse ; les niveaux 2 à 4 restent 140 Md, 200 T et 290 Qa (Config/SkillTree, 23/12 : ils se déduisent du niveau 1 d'avant).
if (s/check\(same\(T\.ById\.OfflineTime\.Prices, \{ 98_000_000, 1\.4e11, 200e12, 2\.9e17 \}\)/check(same(T.ById.OfflineTime.Prices, { 10_000_000, 1.4e11, 200e12, 2.9e17 })/) { open(my $o, ">>", $ENV{PATCH_OK}); }
