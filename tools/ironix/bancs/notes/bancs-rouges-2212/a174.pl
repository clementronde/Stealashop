my $n = 0;
if (index($_, '"C1c N-ième capture : rien ne tombe au sol"') >= 0) {
	if (($ENV{A174_MODE} // "") eq "regle3") {
		$n = 2 if s/^(\tReturnToShelfAfterCatches = )0,/${1}3,/m;
	} else {
		die "a174.pl : la règle du fichier n'est plus 0\n" unless /^\tReturnToShelfAfterCatches = 0,/m;
		$n++ if s/^check\(type\(N\) == "number" and N >= 2, "C0 [^\n]*\n/check(N == 0, "C0 règle du jeu : jamais de retour au rayon après des captures (" .. tostring(N) .. ")")\n/m;
		my $cas = q{check(waitFor(function() return #batDrops() == dropsBefore + 1 end, 3), "C1c 3e capture : l'objet tombe au sol, comme les deux premières")
check(logCount("il revole sur son rayon", "PRINT", "server") == 0 and logCount("(Caught) : revient sur", "PRINT", "server") == 0, "C1d jamais renvoyé au rayon")
check(not Carry.IsCarrying(A) and not Carry.IsCarrying(B), "C1e personne ne le porte")

};
		$n++ if s/check\(#batDrops\(\) == dropsBefore and Carry\.GetDrop\(id\) == nil, "C1c .*?(?=check\(logCount\("tick :")/$cas/s;
	}
	if ($n == 2) { open(my $o, ">>", $ENV{PATCH_OK}); } else { die "a174.pl : $n changement(s) sur 2\n"; }
}
