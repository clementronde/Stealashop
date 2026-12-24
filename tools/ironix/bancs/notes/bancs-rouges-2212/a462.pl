# Caisse à cinq objets au DEV (ExclusiveCrateFive, L-985, Cantin 22/12 ; allumée au DEV le 24/12, L-1008) : chances 60, 25, 10, 4, 1 %, donc cotes
# 1 IN 2, 4, 10, 25, 100 (avant, six objets : 3, 3, 4, 10, 25, 100). Un objet de plus n'a pas de cote attendue : C3 rougit.
# Le Crystal Skull (Mythique, 10 %) des scénarios box, boxoff et pistes est pris par son nom : il n'est plus à la 4e place.
my $n = 0;
$n++ if s/local EXPECTED_ODDS = \{ 3, 3, 4, 10, 25, 100 \}/local EXPECTED_ODDS = { 2, 4, 10, 25, 100 }/;
$n++ if s/\nlocal index = 4\nlocal itemId = Crate\.Items\[index\]\n/\nlocal index = table.find(Crate.Items, "Exclusive_CrystalSkull")\nlocal itemId = Crate.Items[index]\n/;
$n++ if s/\nlocal itemId = Crate\.Items\[4\]\n/\nlocal skull = table.find(Crate.Items, "Exclusive_CrystalSkull")\nlocal itemId = Crate.Items[skull]\n/ && s/Crate\.Odds\[4\] \/ 100/Crate.Odds[skull] \/ 100/;
if ($n) { open(my $o, ">>", $ENV{PATCH_OK}); }
