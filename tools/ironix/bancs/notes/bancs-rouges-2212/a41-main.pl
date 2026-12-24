# badf2df1 (24/12) : TrainingService lit Humanoid.PlatformStand au refus du tapis d'un autre.
#   1. faux Humanoid : PlatformStand, faux par défaut comme dans Roblox ;
#   2. cas ajouté avant T11 : Bob projeté (PlatformStand) au-dessus du tapis d'Alice : ni séance ni message ; relevé, il l'a (T11).
my $n = 0;
$n++ if s/(\tHumanoid = \{\n\t\tHealth = 100,\n)/$1\t\tPlatformStand = false,\n/;
my $cas = q{humOf(bob).PlatformStand = true
standAt(bob, A)
runFor(1.5)
check(machineOf(bob) == nil and notifies(bob, refusal) == 0, `projeté au-dessus du tapis d'Alice : ni séance ni message ({notifies(bob, refusal)})`)
humOf(bob).PlatformStand = false
moveTo(bob, P + Vector3.new(4, 3, 0))
runFor(0.2)
};
$n++ if s/(local refusal = "You can only train in your own shop\."\n)(standAt\(bob, A\)\nrunFor\(1\.5\)\n)/$1$cas$2/;
if ($n == 2) { open(my $o, ">>", $ENV{PATCH_OK}); }
elsif ($n > 0) { die "a41-main.pl : $n changement(s) sur 2\n"; }
