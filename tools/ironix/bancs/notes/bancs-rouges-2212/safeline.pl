# Map courte (ShortCorridor, L-873, Clément 13/12, 807a9322) : distance de croisière 24 -> 13 studs, comme a443.pl. Seule la valeur lue
# dans Config change ici ; les vérifications de la ligne de la zone safe ne bougent pas.
if (s/V3\.HoldDistance == 24 and/V3.HoldDistance == 13 and/ + s/"0 Chase\.V3 : HoldDistance 24,/"0 Chase.V3 : HoldDistance 13,/ == 2) {
	open(my $o, ">>", $ENV{PATCH_OK});
}
