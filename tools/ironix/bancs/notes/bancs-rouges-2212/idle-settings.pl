# commun à a22-core, a31, a128 (scénarios d'ItemIdleController) : vrais Config/Settings et Music ajoutés au faux arbre, requis par
# ItemIdleController depuis ULTRA PERFORMANCE (UltraPerf, Cantin 25/12) ; réglage éteint, attentes inchangées.
if (/client\/Controllers\/ItemIdleController\.luau"\)/ && s/(for _, n in \{[^}\n]*"Rarities", )("Shatter"[^}\n]*\} do\n\tmoduleScript\(Config)/$1"Settings", "Music", $2/g) {
	open(my $o, ">>", $ENV{PATCH_OK});
}
1;
