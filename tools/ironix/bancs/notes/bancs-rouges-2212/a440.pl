# Zone 12 : le gros lot est le premier Divin, rangé dans la zone (Rarities.ZoneOdds[12], c9b30175, Cantin 22/12 ; objet livré cfcedab6, L-1038,
# 24/12). Le calcul du banc ne connaissait Secret et Divine que « toutes zones » : il rangeait ces 0,465 % avec les Mythiques et refusait
# le Divin tiré. Un objet rangé dans la zone compte d'abord (même ordre qu'Items.PoolFor). Le seuil (4 sigma + 0,2 pt) ne change pas.
my $n = 0;
$n++ if s/(\nlocal function hasItem\(zone, id\)\n)(\tlocal all = Items\.AllZones\[id\]\n)/$1\tlocal zoned = Items.ByZone[zone]\n\tfor _, item in (zoned and zoned[id]) or {} do\n\t\tif not item.TutorialOnly then\n\t\t\treturn true\n\t\tend\n\tend\n$2/;
$n++ if s/(\nlocal TRUCKS = 3000\n)/\nif LAST >= 12 then\n\tcheck(near(Rarities.ZoneOdds[12].Divine or 0, 0.465, 1e-9) and Rarities.ZoneOdds[12].Secret == nil and hasItem(12, "Divine") and not hasItem(12, "Secret") and not hasItem(11, "Divine"), "zone 12 : gros lot Divin à 0,465 %, dans cette zone seulement, pas de Secret (Cantin 22\/12)")\nend$1/;
if ($n == 2) { open(my $o, ">>", $ENV{PATCH_OK}); }
elsif ($n > 0) { die "a440.pl : $n changement(s) sur 2\n"; }
