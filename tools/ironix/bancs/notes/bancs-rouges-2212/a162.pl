# NextZone.NotBefore (date du mur, 02/01/2027) mis à 0 : les attentes de ce banc sont celles du rendez-vous du samedi, sans plancher.
my $n = ($_ =~ s/^(\tNotBefore = )\d+,/${1}0,/mg);
if ($n) { die "a162.pl : $n lignes NotBefore\n" if $n != 1; open(my $o, ">>", $ENV{PATCH_OK}); }
