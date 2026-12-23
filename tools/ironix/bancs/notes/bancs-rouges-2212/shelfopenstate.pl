# commun à a446, a451, a473 : vrais Shared/ShelfOpenState (requis par ShelfBoxController depuis le 16/12, e924d6e7) et
# Shared/BoxModel (requis par Contract/Models depuis L-758) ajoutés au faux arbre, s'ils n'y sont pas déjà.
if (/^SOURCES = \{\}\n/m && !/^SOURCES\["shared\/ShelfOpenState\.luau"\]/m) {
	my $add = "";
	for my $m (qw(ShelfOpenState BoxModel)) {
		next if /^SOURCES\["shared\/$m\.luau"\]/m;
		open(my $i, "<:raw", "$ENV{REPO_SRC}/shared/$m.luau") or die "$m introuvable";
		local $/; my $src = <$i>; $src =~ s/\r//g;
		$add .= "SOURCES[\"shared/$m.luau\"] = [==========[\n$src\n]==========]\n";
	}
	s/^SOURCES = \{\}\n/SOURCES = {}\n$add/m;
	open(my $o, ">>", $ENV{PATCH_OK});
}
1;
