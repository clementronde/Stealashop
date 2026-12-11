# displaybestfloor (Cantin, 11/12) : correctif du fichier assemblé du scénario « place » du banc a105 (après
# f102-bancs/patches/a105.pl). Hors des blocs SOURCES :
#   - pre.on.luau : juste après setFeature("RobuxShop", true), DBF_MODE (variable DBF_MODE : on ou off) et l'interrupteur
#     (on : DisplayBestFloor = true ; off : DisplayBestFloor et DisplayBestFloorDev = false), avant le démarrage du serveur ;
#   - place : tests.luau juste avant summary("scénario place").
# Autre scénario : sauté (0 vérification). Un motif absent : die (ÉCHEC du banc).
use strict; use warnings; use FindBin;
my $notes = $ENV{NOTES_BANCS} // '/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3';
require "$notes/f102-bancs/patches/commun.pm";
sub lire { my ($f) = @_; open(my $h, '<', "$FindBin::Bin/$f") or die "displaybestfloor : $f"; local $/; my $s = <$h>; close $h; $s =~ s/\r//g; return $s; }
my $s = f102_lire($ARGV[0]);
if (index($s, 'summary("scénario place")') >= 0) {
	my $mode = ($ENV{DBF_MODE} // 'on') eq 'off' ? 'off' : 'on';
	my $pre = "DBF_MODE = \"$mode\"\n" . ($mode eq 'on'
		? "DBF_SWITCH = pcall(setFeature, \"DisplayBestFloor\", true)\n"
		: "DBF_SWITCH = pcall(setFeature, \"DisplayBestFloor\", false) and pcall(setFeature, \"DisplayBestFloorDev\", false)\n");
	my $n = f102_hors_sources(\$s, sub { s/^(setFeature\("RobuxShop", true\)\n)/$1$pre/m });
	die "displaybestfloor : setFeature(RobuxShop, true) de pre.on introuvable" unless $n == 1;
	my $add = lire("tests.luau");
	$n = f102_hors_sources(\$s, sub { s/^summary\("scénario place"\)/$add\nsummary("scénario place")/m });
	die "displaybestfloor : summary place introuvable" unless $n == 1;
} else {
	my ($nom) = $s =~ /summary\("scénario ([^"]+)"\)/;
	$nom //= "?";
	$s = "print(\"scénario $nom : 0 vérification(s), 0 échec(s)\")\n";
}
print $s;
