# commun à a82, a89 : vrai Shared/PerfLite (requis par TreadmillFxController et PotionController depuis e40b7f35, MobilePerfLite, Cantin
# 18/12) ajouté au faux arbre. Sans LiveFeatures dans ce faux arbre, PerfLite se lit coupé : rien n'est sauté, comme avant.
if (/^local config = newInst\("Folder", "Config", shared\)\n/m) {
	open(my $i, "<:raw", "$ENV{REPO_SRC}/shared/PerfLite.luau") or die "PerfLite introuvable";
	local $/; my $src = <$i>; $src =~ s/\r//g;
	s/^(local config = newInst\("Folder", "Config", shared\)\n)/$1rawset(newInst("ModuleScript", "PerfLite", shared), "_source", [==========[\n$src\n]==========])\n/m;
	open(my $o, ">>", $ENV{PATCH_OK});
}
1;
