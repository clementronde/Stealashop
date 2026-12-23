# W3 : la musique revient à la révélation, à la fin de la scène, et quand il n'y a pas de scène du tout (L-953, Clément 18/12) ; les deux
# derniers appels disent aussi « scène finie » (`true` en plus). Recompté dans le vrai fichier : 3 retours, dont 2 de fin.
if (/^\tRevealDuckOff = \d+,/m) {
	open(my $i, "<:raw", "$ENV{REPO_SRC}/client/Controllers/RevealController.luau") or die "RevealController introuvable";
	local $/; my $src = <$i>; $src =~ s/\r//g;
	my $n = () = $src =~ /^\s+musicDuck\(scene, false(?:, true)?\)/mg;
	my $fin = () = $src =~ /^\s+musicDuck\(scene, false, true\)/mg;
	s/^\tRevealDuckOff = \d+,/\tRevealDuckOff = $n, RevealDuckEnd = $fin,/m;
	s/F\.RevealDuckOff == 2,/F.RevealDuckOff == 3 and F.RevealDuckEnd == 2,/ or die "sonpass.pl : W3 introuvable";
	open(my $o, ">>", $ENV{PATCH_OK});
}
