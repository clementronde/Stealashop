# « NEXT UPDATE IN » (fenêtre Rewards) et le mur de la prochaine zone visent la même date (Cantin, 25/12) : jamais avant NextZone.NotBefore.
my $n = 0;
if (/^SOURCES = \{\}/) {
	open(my $f, "<", "$ENV{REPO_SRC}/shared/Config/NextZone.luau") or die "a245.pl : NextZone illisible\n";
	local $/; my $reel = <$f>; close $f; $reel =~ s/\r//g;
	my $zero = $reel; die "a245.pl : NotBefore introuvable\n" unless $zero =~ s/^(\tNotBefore = )\d+,/${1}0,/m;
	$n++ if s/^SOURCES = \{\}\n/SOURCES = {}\nSOURCES["NextZone"] = [==========[\n$zero\n]==========]\nNZ_REEL = [==========[\n$reel\n]==========]\n/;
	my $cas = q{SOURCES["NextZone"] = NZ_REEL
cache["NextZone"], cache["Codes"] = nil, nil
local Reel = load("Codes")
check(Reel.NextUpdateAt(P("2026-12-25 00:30")) == P("2027-01-02 15:00"), "date du mur devant : samedi 02/01/2027, 16 h de Paris, pas le 26/12")
check(Reel.NextUpdateAt(P("2026-12-26 15:00")) == P("2027-01-02 15:00"), "le 26/12 à l'heure : le 02/01")
check(Reel.NextUpdateAt(P("2027-01-02 15:00")) == P("2027-01-09 15:00"), "date du mur passée : le samedi suivant, comme avant")
};
	$n++ if s/(print\(`banc a245 \(rendez-vous et MAJ\))/$cas$1/;
}
if ($n == 2) { open(my $o, ">>", $ENV{PATCH_OK}); }
elsif ($n > 0) { die "a245.pl : $n changement(s) sur 2\n"; }
