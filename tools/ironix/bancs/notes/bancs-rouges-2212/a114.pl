# Objet tombé hors du magasin : 90 s au sol au lieu de 15 (Cantin 18/12, c331e405), et son vigile le garde tout ce temps. L'attente
# « plus de vigile » avant L7 passe de 60 à 120 s ; la règle vérifiée (aucun vigile pour un colis du camion ou un objet volé) ne change pas.
if (s/end, 60\), "L7 \(banc\) plus de vigile"\)/end, 120), "L7 (banc) plus de vigile")/) {
	open(my $o, ">>", $ENV{PATCH_OK});
}
