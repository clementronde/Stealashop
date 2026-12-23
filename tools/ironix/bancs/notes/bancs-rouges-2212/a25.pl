# Distance de retour de la map courte (ShortCorridor, L-873, Clément 13/12, 807a9322), mesurée dans la place : 47, 97, 162, 242, 331 et 442
# studs au lieu de 75, 175, 300, 450, 625 et 825. Les cinq autres colonnes ne changent pas.
if (/local DOC = \{/) {
	my $n = 0;
	$n += s/(\{ 27, 1, 16, 13\.4, )75,/${1}47,/;
	$n += s/, 20\.8, 175, 8 \}/, 20.8, 97, 8 }/;
	$n += s/, 26\.2, 300, 60 \}/, 26.2, 162, 60 }/;
	$n += s/, 31\.5, 450, 450 \}/, 31.5, 242, 450 }/;
	$n += s/, 37, 625, 3500 \}/, 37, 331, 3500 }/;
	$n += s/, 42\.3, 825, 25000 \}/, 42.3, 442, 25000 }/;
	die "a25.pl : $n remplacements au lieu de 6\n" if $n != 6;
	open(my $o, ">>", $ENV{PATCH_OK});
}
