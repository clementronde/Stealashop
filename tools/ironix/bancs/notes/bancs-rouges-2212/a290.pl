# M1 : quatre écrans plus récents branchés sur button.Activated, admis ligne par ligne ; toute autre ligne garde l'échec.
if (/\nLEFT_ACTIVATED = "([^"]*)"\n/) {
	my @left = grep { length } split / /, $1;
	my $dir = "$ENV{REPO_SRC}/client/Controllers";
	my $read = sub { open(my $f, "<:raw", "$dir/$_[0]") or die "a290.pl : $_[0]"; local $/; my $s = <$f>; $s =~ s/\r//g; $s };
	my $features = do { open(my $f, "<:raw", "$ENV{REPO_SRC}/shared/Config/Features.luau") or die "a290.pl"; local $/; <$f> };
	my $giftOff = $features =~ /^\tRobuxGift = false,/m && $features =~ /^\tRobuxGiftDev = false,/m;
	my %admis = (
		# Repli gris « GearV0 » fait par le code, sans effet de Motion sur ses boutons (Cantin 21/12, 105001a3), et l'outil en main.
		"GearController.luau" => [ "(child :: Tool).Activated:Connect(function()", "row.Activated:Connect(function()", "toggle.Activated:Connect(function()" ],
		# Secours si le module Motion manque ; sinon Motion.Activated, juste au-dessus.
		"StarterPackOfferController.luau" => [ "(motion :: any).Activated(button):Connect(function()", "(button :: GuiButton).Activated:Connect(function()" ],
		# Cadeau Robux : fonction coupée partout. À passer sur Motion.Activated avant de la rallumer : rallumée, ce banc rougit.
		$giftOff ? ("GiftController.luau" => [ "return element.Activated:Connect(function()" ], "RobuxShopController.luau" => [ "return button.Activated:Connect(open)" ]) : (),
	);
	my @garde;
	for my $file (@left) {
		my @reste = grep { /\.Activated(:Connect|,|\()/ && !/Motion\.Activated[,(]/ && !/^\s*--/ } split /\n/, $read->($file);
		for my $ok (@{ $admis{$file} || [] }) {
			my $pris = 0;
			@reste = grep { my $l = $_; $l =~ s/^\s+|\s+$//g; !($l eq $ok && !$pris++) } @reste;
		}
		push @garde, $file if @reste;
	}
	my $new = join(" ", @garde);
	s/\nLEFT_ACTIVATED = "[^"]*"\n/\nLEFT_ACTIVATED = "$new"\n/;
	open(my $o, ">>", $ENV{PATCH_OK});
}
