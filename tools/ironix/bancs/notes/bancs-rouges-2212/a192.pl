# Objet lâché à la capture : 90 s au sol au lieu de 15 (Bat.DroppedLifetime, Cantin 18/12). Avec les interrupteurs d'avant de ce banc, le vigile
# reste à côté jusqu'au bout : l'attente « plus de vigile » passe de 60 à 100 s. Dans le jeu d'aujourd'hui, il rentre tout de suite.
if ((my $n = s/(\treturn #guards\(\) == 0\nend, )60(\), "S[23] \(banc\) plus de vigile"\))/${1}100$2/g)) { die "a192.pl : $n" unless $n == 2; open(my $o, ">>", $ENV{PATCH_OK}); }
