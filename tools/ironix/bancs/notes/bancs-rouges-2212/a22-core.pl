(my $d = $0) =~ s{[^/\\]+$}{}; do($d . "idle-settings.pl") or die "idle-settings.pl : " . ($@ || $!);
