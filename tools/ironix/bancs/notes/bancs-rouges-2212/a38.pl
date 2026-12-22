my $n = 0;
# 1. PassTrials (Cantin 22/12, e99d73f3) : le jeu demande si le gamepass est acheté ou en essai. Ici : acheté.
my $g = s/(\nfunction MarketplaceStub\.UserOwnsGamePassAsync\(.*?\nend\n)/$1function MarketplaceStub.GetPassOwnershipAsync(_self, player, passId)\n\tlocal list = MARKET.owns[player.UserId]\n\tlocal owned = list ~= nil and list[passId] == true\n\treturn { Owned = owned, Active = owned }\nend\n/s;
$n++ if $g;
die "a38.pl : UserOwnsGamePassAsync introuvable" if /MarketplaceStub/ and not $g;
# 2. 24 produits de plus que les 13 du 13/12, créés depuis et enregistrés même interrupteur coupé (un reçu payé est toujours livré) :
#    5 « +1 LEVEL » (L-467) et ×2 hors ligne (Cantin 17/12), 18 cadeaux (Cantin 18/12). 13 + 5 + 1 + 18 = 37, attente exacte gardée.
$n++ if s/\Q6 gamepass(es) et 13 produit(s) en vente\E(?=[^\n]*3 lots de la caisse exclusive \(13\))/6 gamepass(es) et 37 produit(s) en vente/;
if ($n) { open(my $o, ">>", $ENV{PATCH_OK}); }
