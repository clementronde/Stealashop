# PlaceIncomeFlyOff (L-905 point 9, Clément 14/12) : le gros « +$X/s » de la pose n'est plus créé, donc plus de saut d'Income à son arrivée.
# « Les particules de la pose et tout le reste ne changent pas » (Config/Features) : l'éclat blanc et les étoiles restent exigés.
if (/P1g « \+\$X\/s » encore au-dessus/) {
	my $n = 0;
	$n++ if s/check\(#pops == 1, `P1g [^`]*`\)/check(#pops == 0, "P1g pas de « +\$X\/s » qui vole (PlaceIncomeFlyOff)")/;
	$n++ if s/check\(s ~= nil and s\.Scale <= 1\.15 \+ 1e-6, `P1k [^`]*`\)/check(s == nil, "P1k Income ne saute pas : rien n'arrive au compteur")/;
	die "a524.pl : $n remplacements sur 2" if $n != 2;
	open(my $o, ">>", $ENV{PATCH_OK});
}
