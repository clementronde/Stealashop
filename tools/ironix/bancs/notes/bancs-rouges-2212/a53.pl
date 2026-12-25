# 25/12 (Cantin : « tu fais tes recommandations » : un jour manqué ne fait plus reculer ; Rewards.BackPerMissedDay = 0).
my $n = 0;
$n++ if s/check\(statusFor\(4, 2\)\.Day == 4, "J4 avant-hier \(1 jour manqué\) → J4 à nouveau"\)/check(statusFor(4, 2).Day == 5, "J4 avant-hier (1 jour manqué) → J5, sans recul")/;
$n++ if s/check\(statusFor\(4, 3\)\.Day == 3, "2 jours manqués → J3"\)/check(statusFor(4, 3).Day == 5, "2 jours manqués → J5")/;
$n++ if s/check\(statusFor\(1, 5\)\.Day == 1, "J1 il y a 5 jours → J1 \(jamais avant\)"\)/check(statusFor(1, 5).Day == 2, "J1 il y a 5 jours → J2")/;
$n++ if s/Rewards\.Daily\.Streak == 4 and stateOf\(bob\)\.DailyClaimed, "J4 réclamé à nouveau après un jour manqué \(Streak reste 4\)"\)/Rewards.Daily.Streak == 5 and stateOf(bob).DailyClaimed, "J5 réclamé après un jour manqué")/;
$n++ if s/check\(bob:GetAttribute\("RewardDay"\) == 4 and (bob:GetAttribute\("RewardDailyClaimed"\) == true, "attributs remis à jour"\))/check(bob:GetAttribute("RewardDay") == 5 and $1/;
if ($n == 5) { open(my $o, ">>", $ENV{PATCH_OK}); }
elsif ($n > 0) { die "a53.pl : $n changement(s) sur 5\n"; }
