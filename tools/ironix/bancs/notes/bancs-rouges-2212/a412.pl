# CrateLuck (Cantin 18/12, cd0d6836) : drawCrate prend les chances en argument ; le tirage forcé du banc suit la nouvelle signature.
if (/^\t"local function drawCrate\(\): string\\n",$/m) {
	my $n = s/local function drawCrate\(\): string\\n/local function drawCrate(luckOdds: { number }?): string\\n/g;
	die "a412.pl : $n remplacements au lieu de 2\n" if $n != 2;
	open(my $o, ">>", $ENV{PATCH_OK});
}
