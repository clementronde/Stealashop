# Comme a114 : objet tombé gardé 90 s par son vigile au lieu de 15 (Cantin 18/12, c331e405) ; attente avant D5, 60 -> 120 s.
if (s/end, 60\), "D5 \(banc\) plus de vigile"\)/end, 120), "D5 (banc) plus de vigile")/) {
	open(my $o, ">>", $ENV{PATCH_OK});
}
