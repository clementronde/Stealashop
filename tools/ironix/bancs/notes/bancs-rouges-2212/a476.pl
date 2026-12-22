# M7 : prix de Server Luck ×2 / ×4 / ×8 demandés par Clément le 14/12 (L-888, « 19 / 49 / 99 R$ »).
if (s/devLuck\.ServerLuck2\.Price == 149 and devLuck\.ServerLuck4\.Price == 399 and devLuck\.ServerLuck8\.Price == 999, "M7 prix inchangés \(149, 399, 999 R\$\)"/devLuck.ServerLuck2.Price == 19 and devLuck.ServerLuck4.Price == 49 and devLuck.ServerLuck8.Price == 99, "M7 prix de L-888 (19, 49, 99 R\$)"/) {
	open(my $o, ">>", $ENV{PATCH_OK});
}
