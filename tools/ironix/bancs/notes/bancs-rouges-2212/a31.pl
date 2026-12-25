# Faux arbre complété : Shared/PreRoll (vrai module), lu par DataService à l'arrivée depuis PreRollWait (Cantin 17/12, allumé partout).
# Icône hors catalogue : Z13_Inconnu au lieu de Z9_Inconnu, les zones 7 à 12 sont préparées et tolérées (38f54596, 22/12).
if (/local ConfigF = folder\(Shared, "Config"\)/) {
	s/(\nlocal ContractF = folder\(Shared, "Contract"\)\n)/\nmoduleScript(Shared, "PreRoll", "shared\/PreRoll.luau")$1/ or die "a31.pl : dossier Contract introuvable";
	(s/Z9_Inconnu/Z13_Inconnu/g || 0) >= 4 or die "a31.pl : Z9_Inconnu introuvable";
	open(my $o, ">>", $ENV{PATCH_OK});
}
(my $d = $0) =~ s{[^/\\]+$}{}; do($d . "idle-settings.pl") or die "idle-settings.pl : " . ($@ || $!);
