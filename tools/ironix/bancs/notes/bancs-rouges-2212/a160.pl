# HubController lit Config/Settings.UltraPerf depuis ULTRA PERFORMANCE (UltraPerf, Cantin 25/12) : réglage éteint dans le faux
# arbre, attentes inchangées ; le mode lui-même est joué par ultraperf2512.
if (s/(\tConfig = folder\(\{ Hub = Hub)( \}\),\n)/$1, Settings = { UltraPerf = function() return false end }$2/) {
	open(my $o, ">>", $ENV{PATCH_OK});
}
