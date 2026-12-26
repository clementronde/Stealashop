# Mutants du banc robbedcards2512 : un par règle. « liste » : nom:partie ; <nom> <src> : le pose ; code 1 si la ligne visée n'y est pas une fois.
use strict; use warnings;
my $c = 'client/Controllers/';
my ($W, $T, $L, $U) = ("${c}WantedController.luau", "${c}TheftAlertController.luau", "${c}LockTrapController.luau", 'shared/Contract/UI.luau');
my %m = (
	# les cartes
	bloc => ['verrou-tel', $W, "\tif alert then\n\t\tplaceUnder(alert, gui, list)\n\t\treturn\n\tend\n", ''],
	ecart => ['ordres-tel', $W, 'clearOf(math.ceil(bottom - top) + ALERT_GAP, ', 'clearOf(math.ceil(bottom - top), '],
	repos => ['ordres-pc', $W, 'banner.AnchorPoint.Y * size * (1 - 1 / factor) + size / factor', 'size'],
	porte => ['ordres-tel', $W, 'atDoor[theft.Thief.UserId] = theft.Thief.DisplayName', 'local _ = theft'],
	porteserveur => ['serveur', $W, 'atDoor[theft.Thief.UserId] = theft.Thief.DisplayName', 'local _ = theft'],
	objetdehors => ['ordres-tel', $W, 'if theft.ItemId == "" then', 'if true then'],
	objetserveur => ['serveur', $W, 'if theft.ItemId == "" then', 'if true then'],
	pasdelaporte => ['ordres-tel', $W, 'elseif entry and atDoor[userId] and not (entry.Crossed or entry.Leaving) then', 'elseif false then'],
	departporte => ['serveur', $W, 'if not entry.Inside and atDoor[userId] == nil then', 'if false then'],
	aveclui => ['ordres-tel', $W, 'waiting = zone or (not struck and (waiting or bottom == nil))', 'waiting = zone'],
	barreeseule => ['ordres-tel', $W, 'waiting = zone or (not struck and (waiting or bottom == nil))', 'waiting = true'],
	allumage => ['verrou-tel', $W, 'found:GetPropertyChangedSignal("Enabled"):Connect(placeAndShow)', 'local _ = placeAndShow'],
	masque => ['verrou-tel', $W, 'waiting = zone or bottom == nil or bottom <= top or', 'waiting = zone or'],
	rangee => ['voisins-tel', $W, 'waiting = zone or bottom == nil or bottom <= top or', 'waiting = zone or bottom == nil or'],
	glisse => ['ordres-pc', $W, 'if before == goal and (glide or not block) then', 'if before == goal then'],
	chrono => ['voisins-tel', $W, 'if from < y + height and y < to then', 'if false then'],
	nom => ['ordres-tel', $W, "\t\t\t\tholdName(label)\n", "\t\t\t\tlocal _ = holdName\n"],
	croix => ['ordres-tel', $W, 'if oneDisplay() and not entry.Hit then', 'if false then'],
	abonnement => ['ordres-tel', $W, '.OnChange(syncDoor)', '.OnChange(function() local _ = syncDoor end)'],
	# le bandeau et le décompte
	thiefname => ['ordres-tel', $T, 'timerPlate() == nil or not liveOn("WantedList")', 'true'],
	plaque => ['verrou-tel', $T, 'LockTrapController.AlertPlate = timerPlate', 'local _ = timerPlate'],
	place2 => ['verrou-tel', $T, 'LockTrapController.SecondPlace = secondPlace', 'local _ = secondPlace'],
	eteinte => ['verrou-tel', $L, "\t\tplate.Visible = state == STATES.Hunt\n", "\t\tplate.Visible = true\n"],
	secondes => ['verrou-tel', $L, 'local _, timer = LockTrapController.Text(state, endsAt, now)', 'local _, timer = LockTrapController.Text(state, endsAt, now - 2)'],
	secondesserveur => ['serveur', $L, 'local _, timer = LockTrapController.Text(state, endsAt, now)', 'local _, timer = LockTrapController.Text(state, endsAt, now - 2)'],
	ligne => ['verrou-tel', $L, 'not aside else plate ~= nil and state == STATES.Hunt)', 'not aside else false)'],
	dessous => ['verrou-pc', $L, '.Below(line, want)', '.Below(line, want) and want'],
	dessousV0 => ['verrouV0-tel', $L, "\t\tlocal moved = place(made)\n", "\t\tlocal moved = UDim2.new()\n"],
	secondesV0 => ['verrouV0-tel', $L, 'UDim2.fromScale(0.5, CHASE.TimerY) + moved', 'UDim2.fromScale(0.5, CHASE.TimerY)'],
	# l'écran d'avant, l'interrupteur, le contrat
	ecrandavant => ['ancien-tel', $T, 'local TIMER_PLATE = "Banner.TimerPlate"', 'local TIMER_PLATE = "Banner"'],
	interrupteur => ['coupe-tel', $T, 'if plate and liveOn("RobbedCards") and liveOn("RobbedOneDisplay") then', 'if plate and liveOn("RobbedOneDisplay") then'],
	facultatif => ['contrat', $U, '{ Path = "Banner.TimerPlate", Optional = true,', '{ Path = "Banner.TimerPlate",'],
);
if ($ARGV[0] eq 'liste') { print join("\n", map { "$_:$m{$_}[0]" } sort keys %m), "\n"; exit 0; }
my ($name, $src) = @ARGV;
my $mutant = $m{$name} or die "mutant $name inconnu\n";
my ($part, $file, $from, $to) = @$mutant;
open(my $f, '<:raw', "$src/$file") or die "$file\n"; local $/; my $text = <$f>; close $f;
$text =~ s/\r//g;
my $n = () = $text =~ /\Q$from\E/g;
exit 1 if $n != 1;
$text =~ s/\Q$from\E/$to/;
open($f, '>:raw', "$src/$file") or die; print $f $text; close $f;
