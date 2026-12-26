# Mutants du banc hautecran : un par règle. « liste » : nom:partie ; <nom> <src> : le pose ; code 1 si la ligne visée n'y est pas une fois.
use strict; use warnings;
my $c = 'client/Controllers/';
my ($Z, $E, $U, $S, $L, $F, $G, $W, $A, $N, $V, $T) = map { "$c$_.luau" } ('ZoneBannerController', 'EventTopController', 'EventTop/Under', 'UI/TopSlot', 'UI/TopSpace', 'UiFeelController', 'TreadmillGoalController', 'WantedController', 'AdminAnnouncementController', 'AnnounceController', 'EventBannerController', 'TheftAlertController');
my %m = (
	# entrée de zone
	zoneredescendue => ['seul-pc', $U, ' and not (zoneOnTop and object:GetAttribute("Icon_Zone1") ~= nil)', ''],
	embleme => ['seul-tel', $Z, 'icon.Image = if named then image :: string else target.IconImage', 'icon.Image = target.IconImage'],
	couleur => ['seul-tel', $Z, 'back.Color = if typeof(color) == "ColorSequence" then color else target.BackColor', 'back.Color = target.BackColor'],
	milieu => ['seul-tel', $Z, "\tmotion.Center(banner, scale)\n", ''],
	prechargement => ['seul-tel', $Z, 'task.spawn(pcall, preloadIcons)', 'local _ = preloadIcons'],
	mouvement => ['seul-tel', $Z, 'local ENTER_PEAK = 1.06', 'local ENTER_PEAK = 1.2'],
	secondefois => ['seul-tel', $Z, 'if shownZone == nil and target.Banner then', 'if target.Banner then'],
	ecrandavant => ['ancien-tel', $Z, ' and banner:GetAttribute("Icon_Zone1") ~= nil then', ' then'],
	perdue => ['paires-tel', $Z, 'return (top ~= nil and top ~= "Zone") or space.Crowded() ~= nil', 'return false'],
	coupee => ['paires-tel', $Z, "\t\tif ranked then\n\t\t\thide()", "\t\tif false then\n\t\t\thide()"],
	placelaissee => ['paires-tel', $Z, 'entrance.Waited < LEAVE_WAIT and', 'false and'],
	# un seul bandeau
	rangee => ['paires-tel', $E, 'on and (TopSpace.Banner() == nil or underZone ~= nil))', 'on)'],
	# L-1050 point 14
	partagecache => ['partage-tel', $E, 'on and (TopSpace.Banner() == nil or underZone ~= nil))', 'on and TopSpace.Banner() == nil)'],
	partageplace => ['partage-tel', $E, 'TvMargin().Y else nil, underZone)', 'TvMargin().Y else nil)'],
	partagedessous => ['partage-tel', $c . 'EventTop/View.luau', 'return if self.rowOn then self:Under(self.row.Size.Y.Offset, self.scale, self.home) else nil', 'return if self.rowOn then self:Under(self.row.Size.Y.Offset, self.scale) else nil'],
	partageretour => ['partage-pc', $E, "\tif bottom ~= underZone then", "\tif bottom ~= underZone and bottom ~= nil then"],
	rangeetoutdesuite => ['paires-tel', $E, 'TopSpace.OnChange(onTopChange)', 'local _ = onTopChange'],
	adminattend => ['seul-tel', $S, 'or (jobs[1].Owner == ADMIN and runShown())', ''],
	adminretiree => ['seul-tel', $S, "\t\tif held ~= nil or (jobs[1].Owner == ADMIN and runShown()) or (jobs[1].Owner ~= EVENTS and robbedShown()) then\n\t\t\ttask.wait(POLL)\n\t\t\tcontinue\n\t\tend\n", "\t\twhile held ~= nil or (#jobs > 0 and jobs[1].Owner == ADMIN and runShown()) do\n\t\t\ttask.wait(POLL)\n\t\tend\n"],
	fourgon => ['paires-tel', $V, 'space == nil or space.Banner() == nil', 'true'],
	barre => ['paires-tel', $G, 'if space and hud and space.OrderOn() and space.Taken(hud, hudRest, if fx then fx.Factor() else nil) ~= nil then', 'if false then'],
	barretoutdesuite => ['paires-tel', $G, 'task.defer(onTopChange)', 'local _ = onTopChange'],
	alertesousrun => ['paires-tel', $E, 'local run = if top == "Run" then TopSpace.RunBottom() else nil', 'local run = nil'],
	alertetoutdesuite => ['paires-tel', $T, 'if liveOn("TopBannerOrder") then', 'if false then'],
	reposderun => ['paires-pc', $L, "\tif card.Order then\n\t\treturn restRect(object)", "\tif card.Order then\n\t\treturn nil"],
	# RUN!
	runpic => ['seul-tel', $F, 'if topOrder() then BANNER.TopPeak else BANNER.Peak', 'BANNER.Peak'],
	runfondu => ['seul-tel', $F, 'if banner == nil or not topOrder()', 'if true or not topOrder()'],
	runcapture => ['seul-tel', $F, 'mask.SetShown(state.screen, false)', 'state.screen.Enabled = false'],
	runrepere => ['seul-tel', $F, "\tendChaseFade(false) -- L-1045", "\t-- L-1045"],
	objetramene => ['paires-tel', $F, "\tendChaseFade(true) -- L-1045 : l'objet", "\t-- L-1045 : l'objet"],
	# WANTED
	wantedzone => ['paires-tel', $W, "\t\twaiting = zone\n", "\t\twaiting = false\n"],
	wantedrangee => ['paires-pc', $W, 'if lower then', 'if false then'],
	wantedcroix => ['seul-tel', $W, 'local FADE_CROSS_TIME = 1.2', 'local FADE_CROSS_TIME = 0.8'],
	wantedfondu => ['seul-tel', $W, 'TweenService:Create(group, LEAVE_INFO, { GroupTransparency = 1 }):Play()', ''],
	wanteddescente => ['seul-tel', $W, 'local LEAVE_DROP = 0.25', 'local LEAVE_DROP = 0'],
	wantedplace => ['seul-tel', $W, "\tgroup.Parent = holder\n", "\tgroup.Parent = holder\n\tholder.Size = UDim2.fromScale(0.001, 1)\n"],
	wantedglisse => ['seul-tel', $W, 'if glide and before and not Motion.IsReduced() then', 'if false then'],
	wantedarrivee => ['seul-tel', $W, 'Motion.Pop(object, 0, GLIDE_INFO)', ''],
	wantedrevenu => ['seul-tel', $W, 'if current.Leaving then', 'if false then'],
	# L-1042
	auteur => ['seul-tel', $A, '(if ordered then ":" else "")', '""'],
	capitales => ['seul-tel', $N, 'who, itemName = string.upper(who), string.upper(itemName)', ''],
	# coupé = comme avant
	coupeordre => ['coupe-tel', $L, 'return LiveFeatures.On(ORDER_SWITCH)', 'return true'],
	coupewanted => ['coupe-tel', $W, 'fading = LiveFeatures.On("WantedFade")', 'fading = true'],
	coupetrace => ['trace-tel', $L, 'if TopSpace.OrderOn() then Players', 'if true then Players'],
);
my ($nom, $src) = @ARGV;
if ($nom eq 'liste') { print join(' ', map { "$_:$m{$_}[0]" } sort keys %m), "\n"; exit 0; }
my (undef, $file, $old, $new) = @{ $m{$nom} or die "mutant inconnu : $nom\n" };
open(my $in, '<:raw', "$src/$file") or die; local $/; my $t = <$in>; close $in; $t =~ s/\r//g;
my $n = () = $t =~ /\Q$old\E/g; exit 1 unless $n == 1;
$t =~ s/\Q$old\E/$new/; open(my $out, '>:raw', "$src/$file") or die; print $out $t; close $out;
