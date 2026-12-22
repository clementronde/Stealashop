# drawRarity passe par OpenLuck.ShelfOdds depuis LuckP3 (Cantin 18/12 ; coupé, ShelfOdds rend StockOdds) : texte source attendu.
if (s/"OpenLuck\.StockOdds\(odds, Rarities\.List, serverLuck\)", 1, true\)/"OpenLuck.ShelfOdds(odds, Rarities.List, serverLuck)", 1, true)/) { open(my $o, ">>", $ENV{PATCH_OK}); }
