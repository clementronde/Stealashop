if (/\tmodule\(anim, "AnimPlayer", SRC\["Anim\/AnimPlayer"\]\)/) {
	my $p = "$ENV{REPO_SRC}/shared/CarryVisualFind.luau";
	open(my $i, "<:raw", $p) or die "CarryVisualFind : $p";
	local $/; my $src = <$i>; $src =~ s/\r//g;
	s/^/SRC_CARRYVISUALFIND = [==========[\n$src\n]==========]\n/;
	s/(\tmodule\(anim, "AnimPlayer", SRC\["Anim\/AnimPlayer"\]\))/\tmodule(shared, "CarryVisualFind", SRC_CARRYVISUALFIND)\n$1/;
	open(my $o, ">>", $ENV{PATCH_OK});
}
