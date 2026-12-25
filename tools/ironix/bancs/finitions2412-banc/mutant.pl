# Pose le mutant <nom> dans la copie de src <dossier> ; code 1 si le texte visé n'y est pas exactement une fois.
use strict; use warnings;
my ($nom, $src) = @ARGV;
my $K = 'client/Controllers'; my $C = "$K/CashShortController.luau"; my $G = "$K/GamepadController.luau"; my $P = "$K/EventPillsController.luau";
my $S = 'shared/Config/Gamepad.luau'; my $R = 'shared/CashShort.luau'; my $T = "$K/TvPositionController.luau"; my $E = "$K/UI/PressedState.luau";
# nom => [partie du banc qui doit rougir, fichier, avant, après]
my %m = (
	message => ['on', $C, "\t\tsetText(card, \"Card.ItemName\", itemName or \"\")\n", "\t\tsetText(card, \"Card.ItemName\", itemName or \"\")\n\t\tsetText(card, \"Card.Message\", \"Not enough cash!\")\n"],
	montant => ['on', $C, 'Format.money(pack.Amount)', 'Format.money(missing)'],
	image => ['on', $C, 'image.Visible = image.Name == key', 'image.Visible = image.Visible or image.Name == key'],
	ombre => ['on', $C, "\t\t\t(shadow :: TextLabel).Text = text\n", ''],
	prix => ['on', $C, 'then tostring(price) else', 'then "R$" .. tostring(price) else'],
	depart => ['on', $C, 'local OPEN_FROM = 0.9', 'local OPEN_FROM = 0.5'],
	duree => ['on', $C, 'TweenInfo.new(0.15,', 'TweenInfo.new(0.3,'],
	ouverture => ['on', "$K/UI/Motion.luau", 'enter(gui, openings[gui] or OPEN)', 'enter(gui, OPEN)'],
	audollar => ['on', $R, 'pack.Amount >= missing', 'pack.Amount > missing'],
	pascouvert => ['on', $R, 'if pack.Amount >= missing and (best == nil', 'if (best == nil'],
	sansclic => ['on', $C, "\t\tMotion.Open(card)\n", "\t\tMotion.Open(card)\n\t\tshop.BuyOffer(key, button(card, \"Card.BuyButton\"))\n"],
	cartepad => ['on', $S, "\t\tUI_CashOffer = { Module = \"CashShortController\", Close = \"Close\", Fixes = true },\n", ''],
	fermecarte => ['on', $C, "\tif card then\n\t\tcloseCard(card)\n\tend\n", ''],
	boitepad => ['on', $S, "\t\tUI_Feedback = { Module = \"FeedbackController\", Close = \"Close\", Fixes = true },\n", ''],
	bulleouvre => ['on', $P, "\t\t\tif pad.IsActive() then\n\t\t\t\topenBubble(key)\n\t\t\tend\n", ''],
	bulleferme => ['on', $P, "\t\thit.SelectionLost:Connect(function()\n\t\t\tif openKey == key then\n", "\t\thit.SelectionLost:Connect(function()\n\t\t\tif false then\n"],
	bulledoigt => ['on', $P, 'if pad.IsActive() then', 'if true then'],
	bullesouris => ['on', $P, "\t\t\tif not active then\n\t\t\t\tcloseBubble()\n\t\t\tend\n", ''],
	aidetouche => ['on', $S, 'PadPrev = { Screen = "UI_Hotbar", Key = "HotbarPrev" }', 'PadPrev = { Screen = "UI_Hotbar", Key = "HotbarNext" }'],
	aidetoujours => ['on', $G, '(menu ~= nil and not keptOnBack(menu))', 'true'],
	aidegardee => ['on', $G, '(menu ~= nil and not keptOnBack(menu))', 'menu ~= nil'],
	aidereste => ['on', $G, 'if hintsShown and not hints then', 'if false then'],
	aidemasquee => ['on', 'shared/Config/UiMotion.luau', "\t\t\t\"UI_PadHints\",", "\t\t\t--"],
	aideimage => ['on', $G, "\t\t\t\t(icon :: ImageLabel).Image = image\n", ''],
	coupepad => ['off', $G, 'if spec and spec.Fixes and not Gamepad.FixesOn() then nil else spec', 'spec'],
	coupebulle => ['off', $P, 'and api.FixesOn() then api else nil', 'and api.SupportOn() then api else nil'],
	coupeaides => ['off', $G, 'local hints = active and Gamepad.FixesOn()', 'local hints = active'],
	ongletfige => ['onglets', $E, "\t\tdown, up = pressedFace.Position.Y, reliefFace.Position.Y\n", ''],
	ongletmonte => ['onglets', $E, 'down, up = pressedFace.Position.Y, reliefFace.Position.Y', 'up, down = pressedFace.Position.Y, reliefFace.Position.Y'],
	ongletjuste => ['onglets', $E, 'if (down == nil or up == nil) and pressedFace', 'if pressedFace'],
	coupeonglet => ['ongletsoff', $E, ' and LiveFeatures.On(TEXT_SWITCH) then', ' then'],
	tvplace => ['tele', $T, "\tobject.Position = UDim2.new(tv.X.Scale,", "\tlocal _ = UDim2.new(tv.X.Scale,"],
	annonce => ['tele', $T, 'UI_Announce = { Banner = true, BigAnnounce = true }', 'UI_Announce = { BigAnnounce = true }'],
	grande => ['tele', $T, 'UI_Announce = { Banner = true, BigAnnounce = true }', 'UI_Announce = { Banner = true }'],
	barre => ['tele', $T, 'GuiService:GetInsetArea(gui.ScreenInsets)', 'GuiService:GetInsetArea(Enum.ScreenInsets.None)'],
	remonte => ['tele', $T, "\tif down <= 0 then\n\t\treturn false\n\tend\n", ''],
	rangee => ['tele', "$K/EventTop/View.luau", "\tself.home = math.max(self.home, margin or 0)\n", ''],
	coupetele => ['teleoff', $T, ' or not LiveFeatures.On("PadFixes2412") then', ' then'],
	couperangee => ['teleoff', "$K/EventTopController.luau", 'kind == "Console" and LiveFeatures.On("PadFixes2412")', 'kind == "Console"'],
);
if ($nom eq 'liste') { print join("\n", sort keys %m), "\n"; exit 0; }
my $e = $m{$nom} or die "mutant inconnu : $nom\n";
if (!defined $src) { print $e->[0], "\n"; exit 0; }
my (undef, $f, $a, $b) = @$e;
open(my $h, '<:raw', "$src/$f") or die "$f : $!\n"; local $/; my $s = <$h>; close $h;
$s =~ s/\r\n/\n/g;
my $n = () = $s =~ /\Q$a\E/g;
if ($n != 1) { print STDERR "$nom : $n occurrence(s) dans $f\n"; exit 1; }
$s =~ s/\Q$a\E/$b/;
open($h, '>:raw', "$src/$f") or die; print $h $s; close $h;
