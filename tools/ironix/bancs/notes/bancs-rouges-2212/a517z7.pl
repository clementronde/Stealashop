# Zone 7 ouverte (L-1019, 23/12) : la règle NextZone vise la zone 7 depuis la zone 6 (cadeaux du joueur, Z2), mais le camion et le fourgon gardent la zone 6 (Cantin 23/12, L-1028 : D3 et D5, attentes d'avant). Le reste : a517.pl.
my $z = 0;
$z += s/ZBE\.ZoneOf\("NextZone", 6\) == 6, "Z2 NextZone en zone 6 : zone 6 \(dernière zone\)"/ZBE.ZoneOf("NextZone", 6) == 7 and ZBE.ZoneOf("NextZone", 7) == 7, "Z2 NextZone en zone 6 : zone 7 ; en zone 7, la dernière : zone 7"/;
$z += s/check\(tagOf\("NextZone", 6\) == nil, "D3 [^"]*"\)/check(tagOf("NextZone", 6) == nil and tagOf("NextZone", 7) == nil, "D3 camion zone 6, zone 7 ouverte : aucune étiquette, objet de la zone 6 ; camion zone 7 : la sienne")/;
# Deux fichiers lancés : Z2 et D3 dans le premier seulement.
my $want = /"Z2 NextZone/ ? 2 : 0;
die "a517z7.pl : $z sur $want\n" if $z != $want;
my $base = $0; $base =~ s/a517z7\.pl$/a517.pl/; defined(do $base) or die "a517z7.pl : a517.pl illisible\n";
