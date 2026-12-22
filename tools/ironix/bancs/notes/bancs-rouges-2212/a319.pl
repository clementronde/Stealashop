my $n = 0;
# 1. PassTrials (Cantin 22/12, e99d73f3) : le jeu demande si le gamepass est acheté ou en essai. Ici : acheté.
my $g = s/(\nfunction MarketplaceStub\.UserOwnsGamePassAsync\(.*?\nend\n)/$1function MarketplaceStub.GetPassOwnershipAsync(_self, player, passId)\n\tlocal list = MARKET.owns[player.UserId]\n\tlocal owned = list ~= nil and list[passId] == true\n\treturn { Owned = owned, Active = owned }\nend\n/s;
$n++ if $g;
die "a38.pl : UserOwnsGamePassAsync introuvable" if /MarketplaceStub/ and not $g;
if ($n) { open(my $o, ">>", $ENV{PATCH_OK}); }
