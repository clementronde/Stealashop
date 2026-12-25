# L-1045 (822e666c, Cantin 24/12) : UI_Chase gagne RunBanner ; UI_ZoneBanner gagne Banner.ZoneIcon et Banner.Band.Body.UIGradient. Tous
# facultatifs, nommés un par un : un élément exigé de plus, ou un autre facultatif, rougit K1 ou K2. K13 les livre dans les faux écrans :
# un écran complet, avec les deux éléments facultatifs de L-1053 (ZoneName.Look, ZoneShadow, 25/12), ne fait toujours rien dire au vérificateur.
my $n = 0;
$n++ if s/#chase\.Elements == 0, "K1 UI_Chase : un ScreenGui, sans élément imposé"/#chase.Elements == 1 and chase.Elements[1].Path == "RunBanner" and chase.Elements[1].Optional == true, "K1 UI_Chase : un ScreenGui, sans élément imposé (RunBanner facultatif, L-1045)"/;
$n++ if s/#gate\.Elements == 4 and /#gate.Elements == 8 and gate.Elements[7].Path == "Banner.ZoneName.Look" and gate.Elements[7].Optional == true and gate.Elements[8].Path == "Banner.ZoneShadow" and gate.Elements[8].Optional == true and gate.Elements[5].Path == "Banner.ZoneIcon" and gate.Elements[5].Optional == true and gate.Elements[6].Path == "Banner.Band.Body.UIGradient" and gate.Elements[6].Optional == true and /;
$n++ if s/(section\("K''\. Livrés conformes"\)\n)buildChaseUi\(false\)\nbuildZoneBannerUi\(\)\n/$1make("Frame", { Name = "RunBanner" }, buildChaseUi(false))\nlocal zoneBanner = buildZoneBannerUi().Banner\nmake("UIGradient", { Name = "Look" }, zoneBanner:FindFirstChild("ZoneName"))\nmake("TextLabel", { Name = "ZoneShadow" }, zoneBanner)\nmake("ImageLabel", { Name = "ZoneIcon" }, zoneBanner)\nmake("UIGradient", { Name = "UIGradient" }, make("Frame", { Name = "Body" }, make("Frame", { Name = "Band" }, zoneBanner)))\n/;
if ($n == 3) { open(my $o, ">>", $ENV{PATCH_OK}); }
elsif ($n > 0) { die "a42.pl : $n changement(s) sur 3\n"; }
