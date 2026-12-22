(my $d = $0) =~ s{[^/\\]+$}{}; do($d . "shelfopenstate.pl") or die "shelfopenstate.pl : " . ($@ || $!);
# Le faux arbre d'a473 ne montait que les sous-dossiers de Shared : modules de la racine montés aussi, comme a451 (retard1412).
if (/^function mount\(overrides\)/m && !/retard1412/) {
	s/(\t\t\tmoduleScript\(folderFor\(dir\), name, key\)\n\t\tend\n)/$1\t\tlocal top = string.match(key, "^shared\/([^\/]+)%.luau\$")\n\t\tif top and not (overrides and overrides[top]) then\n\t\t\tmoduleScript(Shared, top, key)\n\t\tend\n/ or die "a473.pl : mount introuvable";
}
