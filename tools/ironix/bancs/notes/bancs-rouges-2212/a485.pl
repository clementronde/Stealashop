# Open Now : 4 paliers en vente, 19 / 39 / 59 / 99 R$, qui retirent 1, 3, 8 et 24 min (b09cd17e, Cantin 21/12 : antivol allongé jusqu'à 24 min).
# Les paliers 3 et 4 étaient « coupés » (RetiredTiers), mêmes Ids. Chaque nombre est écrit ici en littéral.
my $n = 0;
# config
$n++ if s/check\(#tiers == 2 and tiers\[1\]\.Price == 19 and tiers\[2\]\.Price == 39, `C3a 2 paliers en vente, 19 et 39 R\$ /check(#tiers == 4 and tiers[1].Price == 19 and tiers[2].Price == 39 and tiers[3].Price == 59 and tiers[4].Price == 99, `C3a 4 paliers en vente, 19, 39, 59 et 99 R\$ /;
$n++ if s/check\(tiers\[1\]\.Skip == 60 and tiers\[2\]\.Skip == 180, "C3b Skip 60 s et 180 s"\)/check(tiers[1].Skip == 60 and tiers[2].Skip == 180 and tiers[3].Skip == 480 and tiers[4].Skip == 1440, "C3b Skip 60, 180, 480 et 1 440 s")/;
$n++ if s/check\(retired ~= nil and retired\[3\] ~= nil and retired\[4\] ~= nil and retired\[3\]\.Id == 3735790266 and retired\[4\]\.Id == 3735790374, "C3c[^"]*"\)/check(retired == nil and tiers[3].Id == 3735790266 and tiers[4].Id == 3735790374, "C3c paliers 3 et 4 aux mêmes Ids PROD, plus aucun palier coupé")/;
$n++ if s/M\.OpenNowTier\(180\) == tiers\[2\] and M\.OpenNowTier\(5000\) == tiers\[2\], "C3e choix : 30 s → 19, 61 s et plus → 39"/M.OpenNowTier(180) == tiers[2] and M.OpenNowTier(181) == tiers[3] and M.OpenNowTier(480) == tiers[3] and M.OpenNowTier(481) == tiers[4] and M.OpenNowTier(1440) == tiers[4] and M.OpenNowTier(5000) == tiers[4], "C3e choix : 30 s → 19, 61 s → 39, 181 s → 59, 481 s et plus → 99"/;
$n++ if s/check\(longest <= tiers\[2\]\.Skip, `C3f l'antivol le plus long \(\{longest\} s\) tient dans le 2e palier`\)/check(longest == 1440 and longest <= tiers[4].Skip, `C3f l'antivol le plus long ({longest} s) tient dans le 4e palier`)/;
$n++ if s/devM\.ProductByKey\.OpenNow\.RetiredTiers\[3\]\.Id == 3735788351 and devM\.ProductByKey\.OpenNow\.RetiredTiers\[4\]\.Id == 3735788532/devM.ProductByKey.OpenNow.Tiers[3].Id == 3735788351 and devM.ProductByKey.OpenNow.Tiers[4].Id == 3735788532/;
$n++ if s/if tier ~= nil and tier ~= tiers\[1\] and tier ~= tiers\[2\] then/if tier ~= nil and tier.Skip < remaining and (tier ~= tiers[4] or remaining <= 1440) then/;
$n++ if s/"C3d OpenNowTier ne choisit jamais un palier coupé \(0 à 2 000 s\)"/"C3d le palier choisi couvre toujours l'attente (0 à 2 000 s ; au-delà de 1 440, le 4e)"/;
# serveur : mêmes reçus, le palier 4 donne 1 440 s au lieu de 900
$n++ if s/D\.OpenNow\.RetiredTiers\[(\d)\]/D.OpenNow.Tiers[$1]/g;
$n++ if s/credit\(\) == c0 \+ 1620, "palier coupé 4 \(reçu en attente\) : livré, \+900 s"/credit() == c0 + 2160, "palier 4 (99 R\$) : +1 440 s"/;
$n++ if s/credit\(\) == c0 \+ 1620, "palier coupé 3 rejoué/credit() == c0 + 2160, "palier 3 rejoué/;
$n++ if s/check\(Monetization\.OpenNowTier\(600\) == D\.OpenNow\.Tiers\[2\], "[^"]*"\)/check(Monetization.OpenNowTier(600) == D.OpenNow.Tiers[4] and Monetization.OpenNowTier(300) == D.OpenNow.Tiers[3], "600 s → palier 4, 300 s → palier 3")/;
$n++ if s/check\(logHas\("« OpenNow3 » n'est ni un gamepass ni un produit codé", "WARN", "server"\) and credit\(cid\) == c0, "OpenNow3 \(coupé\) : refusé par le crochet de test"\)/check(credit(cid) == c0 + 480, `OpenNow3 : +480 s ({credit(cid) - c0})`)\nc0 += 480/;
$n++ if s/credit\(cid\) == c0 \+ 1080/credit(cid) == c0 + 1620/g;
if ($n) { open(my $o, ">>", $ENV{PATCH_OK}); }
