(my $d = $0) =~ s{[^/\\]+$}{}; do($d . "perflite.pl") or die "perflite.pl : " . ($@ || $!);
