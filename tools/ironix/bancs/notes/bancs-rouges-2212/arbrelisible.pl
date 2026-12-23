# Porte d'une boutique (Cantin 21/12, a98a8295) : +2 PV par niveau au lieu de +4, 30 PV sans achat, 40 au plus (avant 50). Nombres exacts gardés.
if (/porte 5\/5 Base/) {
	my $n = 0;
	$n++ if s/== "50 HP" and W\.GetPlotDoorHits\(p5\) == 50,/== "40 HP" and W.GetPlotDoorHits(p5) == 40,/;
	$n++ if s/panel\.Bonus == "\+20 HP" and panel\.Total == "50 HP"/panel.Bonus == "+10 HP" and panel.Total == "40 HP"/;
	$n++ if s/panel\.Summary == "30 base \+ 20 from upgrades"/panel.Summary == "30 base + 10 from upgrades"/;
	$n++ if s/p4panel\.Total == "46 HP" and p4panel\.Next == "50 HP" and p4panel\.Summary == "30 base \+ 16 from upgrades" and W\.GetPlotDoorHits\(p4\) == 46/p4panel.Total == "38 HP" and p4panel.Next == "40 HP" and p4panel.Summary == "30 base + 8 from upgrades" and W.GetPlotDoorHits(p4) == 38/;
	die "arbrelisible.pl : $n remplacements sur 4" if $n != 4;
	open(my $o, ">>", $ENV{PATCH_OK});
}
