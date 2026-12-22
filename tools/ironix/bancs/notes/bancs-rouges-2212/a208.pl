# Repère de source que ce banc remplace : la ligne des chances de la caisse porte aussi les 5 cases de L-985 (6eed0b41, Cantin 22/12, éteint). Les 6 chances n'ont pas changé.
my $n = 0;
$n++ if s/\QOdds = { 30, 30, 25, 10, 4, 1 } :: { number }, -- validé par Cantin, 21\/11\E/Odds = (if CRATE_FIVE then { 60, 25, 10, 4, 1 } else { 30, 30, 25, 10, 4, 1 }) :: { number }, -- 6 cases : validé par Cantin, 21\/11/g;
if ($n) { open(my $o, ">>", $ENV{PATCH_OK}); }
