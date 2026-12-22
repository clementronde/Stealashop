(my $d = $0) =~ s{[^/\\]+$}{}; do($d . "shelfopenstate.pl") or die "shelfopenstate.pl : " . ($@ || $!);
