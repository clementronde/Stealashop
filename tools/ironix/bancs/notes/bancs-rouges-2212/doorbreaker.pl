# Shared/CashShort (f619fcf3, L-1039, Cantin 24/12) : SkillTreeService appelle Refuse à chaque achat refusé faute d'argent. Le faux arbre en a un
# qui note ses appels. En plus des attentes d'avant (toutes gardées) : un seul appel, au joueur refusé, avec le prix de la compétence ; aucun
# pour les achats faits ni pour le plafond. La règle et l'offre : banc argentmanque.
my $n = 0;
$n++ if s/(\n\tReplicatedStorage\.Shared\.Format = Format\n)/$1\tenv.short = {}\n\tReplicatedStorage.Shared.CashShort = {\n\t\tRefuse = function(player, price, itemName)\n\t\t\ttable.insert(env.short, { Player = player, Price = price, Item = itemName })\n\t\tend,\n\t}\n/;
$n++ if s/(\n\tcheck\(rich\.attrs\.Skill_DoorBreaker == 1 and [^\n]*\n)/$1\tcheck(#env.short == 1 and env.short[1].Player == poor and env.short[1].Price == env.profileOf(poor).Cash + 1 and env.short[1].Item == "Door Breaker", `{name} : refus faute d'argent signalé une fois à CashShort, avec le prix ({#env.short})`)\n/;
if ($n == 2) { open(my $o, ">>", $ENV{PATCH_OK}); }
elsif ($n > 0) { die "doorbreaker.pl : $n changement(s) sur 2\n"; }
