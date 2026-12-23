# M1 : écriture courte jusqu'à Sp (Cantin 23/12, e6746ad1), une valeur infinie s'arrête à « 1000Sp ». Z21 : la zone 7 a son échelle
# depuis 6535499d (22/12, éteinte, avec les tables des zones 8 à 12) : la zone illisible est 13 (douze échelles dans ShelfOpen.LuckBounds). Z35 : ItemKeepsOdds (Cantin 21/12) lit aussi
# scaleZone pour garder la cote ; toujours un seul envoi au client.
if (/"Z35 serveur : un seul envoi/) {
	my $n = 0;
	$n += s/\{ math\.huge, "1000000T" \}/{ math.huge, "1000Sp" }/;
	$n += s/ZPlan\.scaleOf\(7, 1\) == nil/ZPlan.scaleOf(13, 1) == nil/;
	$n += s/HEIST_SOURCE:gsub\("scaleZone%\)", ""\)\) == 1/HEIST_SOURCE:gsub("nil, scaleZone%)", "")) == 1/;
	die "a526.pl : $n remplacements au lieu de 3\n" if $n != 3;
	open(my $o, ">>", $ENV{PATCH_OK});
}
