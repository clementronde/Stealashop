# Zone 7 ouverte (L-1019, 23/12) : la zone suivante de la zone 6 est la zone 7 : colis étiqueté « ZONE 7 », objet tiré en zone 7. Le reste : a517.pl.
my $z = 0;
$z += s/ZBE\.ZoneOf\("NextZone", 6\) == 6, "Z2 NextZone en zone 6 : zone 6 \(dernière zone\)"/ZBE.ZoneOf("NextZone", 6) == 7 and ZBE.ZoneOf("NextZone", 7) == 7, "Z2 NextZone en zone 6 : zone 7 ; en zone 7, la dernière : zone 7"/;
$z += s/check\(tagOf\("NextZone", 6\) == nil, "D3 [^"]*"\)/check(tagOf("NextZone", 6) == 7 and allFrom(7, 30) and tagOf("NextZone", 7) == nil, "D3 camion zone 6 : colis NextZone étiqueté « ZONE 7 », objet de la zone 7 ; camion zone 7 : aucune étiquette")/;
$z += s/entry\.Rule == "NextZone" and zone < 6 then/entry.Rule == "NextZone" and zone < 7 then/;
$z += s/seuls les NextZone \(paliers 1 à 5\) sont étiquetés « ZONE N\+1 », objet de la zone N\+1 ; palier zone 6 : aucune/seuls les NextZone sont étiquetés « ZONE N+1 », objet de la zone N+1, palier zone 6 compris/;
# Deux fichiers lancés : Z2, D3 et D5 dans le premier seulement.
my $want = /"Z2 NextZone/ ? 4 : 0;
die "a517z7.pl : $z sur $want\n" if $z != $want;
my $base = $0; $base =~ s/a517z7\.pl$/a517.pl/; defined(do $base) or die "a517z7.pl : a517.pl illisible\n";
