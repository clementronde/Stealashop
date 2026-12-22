# Contrôle de texte source « mut_drawn » : drawMutation(itemId, opener) → drawMutation(itemId, opener, p3) (eccffe6d, LuckP3, Cantin 18/12).
# Relu ici dans le vrai StoreHeistService : le drapeau n'est vrai que si le nouveau texte y est.
if (/FLAGS\["mut_drawn"\] = false/) {
	my $f = "$ENV{REPO_SRC}/server/Services/StoreHeistService.luau"; local $/; open(my $i, "<", $f) or die "$f : $!"; my $src = <$i>;
	if (index($src, "local mutation = drawMutation(itemId, opener, p3)") >= 0) { s/FLAGS\["mut_drawn"\] = false/FLAGS["mut_drawn"] = true/; }
	open(my $o, ">>", $ENV{PATCH_OK});
}
