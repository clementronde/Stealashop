# M1c : drawMutation reçoit aussi la règle de Luck additive (p3 ; LuckP3, Cantin 18/12, 34f1fea9).
if (s/"local mutation = drawMutation\(itemId, opener\)"/"local mutation = drawMutation(itemId, opener, p3)"/) { open(my $o, ">>", $ENV{PATCH_OK}); }
