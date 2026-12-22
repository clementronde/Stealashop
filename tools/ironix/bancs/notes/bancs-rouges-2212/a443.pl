# Map courte (ShortCorridor, L-873, 807a9322, 13/12) : distance de croisière 24 -> 13 studs. D = max(13, 0,5 x marche) :
# 15 à 30 studs/s, 24 à 48, 40 à 80, 63 à 126 ; 13 sans marche. Rapprochement mesuré jusqu'à 4 studs (au lieu de 9) : le
# vigile part de plus près, il faut encore plus d'une seconde de mesure.
if (/V3\.HoldDistance == 24 and/) {
	my $n = 0;
	$n += s/V3\.HoldDistance == 24 and/V3.HoldDistance == 13 and/;
	$n += s/"0 Chase\.V3 : HoldDistance 24,/"0 Chase.V3 : HoldDistance 13,/;
	$n += s/Law\.Distance\(V3, 30\) == 24 and Law/Law.Distance(V3, 30) == 15 and Law/;
	$n += s/"L1 D = max\(24, 0,5 × marche\) : 24 à 30 et 48 studs/"L1 D = max(13, 0,5 × marche) : 15 à 30, 24 à 48 studs/;
	$n += s/Law\.Distance\(V3, 0\) == 24 and Law\.Distance\(V3, 0 \/ 0\) == 24, "L2 marche nulle ou invalide : 24"/Law.Distance(V3, 0) == 13 and Law.Distance(V3, 0 \/ 0) == 13, "L2 marche nulle ou invalide : 13"/;
	$n += s/if s\.seen <= D - 2 and s\.seen >= 9 and/if s.seen <= D - 2 and s.seen >= 4 and/;
	die "a443.pl : $n remplacements au lieu de 6\n" if $n != 6;
	open(my $o, ">>", $ENV{PATCH_OK});
}
