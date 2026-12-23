# A7 : la place des remotes n'a pas d'effet (Net les trouve par leur nom), et chaque remote neuf rougissait ce contrôle (10 suites
# déjà écrites par a522). Ce qui compte : Disguise et Denounce sont dans la liste, chacun une seule fois, Denounce après Disguise.
if (/"A7 remotes ajoutés en fin de liste/) {
	s/^\tcheck\([^\n]*"A7 remotes ajoutés en fin de liste[^\n]*$/\tlocal places = { Disguise = {}, Denounce = {} }\n\tfor index, def in Definitions.List do\n\t\tif places[def.Name] then\n\t\t\ttable.insert(places[def.Name], index)\n\t\tend\n\tend\n\tcheck(#places.Disguise == 1 and #places.Denounce == 1 and places.Denounce[1] > places.Disguise[1], "A7 remotes Disguise et Denounce : une fois chacun, dans l'ordre d'ajout")/m
		or die "a411.pl : contrôle A7 introuvable\n";
	open(my $o, ">>", $ENV{PATCH_OK});
}
