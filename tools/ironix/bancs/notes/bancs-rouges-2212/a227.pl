# ItemViewport (objet volé en 3D, L-898, 72811020 du 22/12) : un avertissement facultatif de plus, exigé par son nom ; toute autre ligne reste refusée.
my $n = 0;
$n++ if s/(logCount\("UI · UI_TheftAlert", nil, "server"\)) == 5 and /$1 == 6 and logHas("UI_TheftAlert.ItemViewport absent (facultatif)", "WARN", "server") and /;
$n++ if s/check\((logCount\("UI · UI_TheftAlert", nil, "server"\)) == 8,/check($1 == 9 and logHas("UI_TheftAlert.ItemViewport absent (facultatif)", "WARN", "server"),/;
if ($n) { die "a227.pl : $n remplacements sur 2" if $n != 2; open(my $o, ">>", $ENV{PATCH_OK}); }
