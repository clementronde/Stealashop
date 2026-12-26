# Mutants du banc annonces2512 : un par règle. « liste » : nom:partie ; <nom> <src> : le pose ; code 1 si la ligne visée n'y est pas une fois.
use strict; use warnings;
my $c = 'client/Controllers/';
my ($Z, $E, $A, $V, $U, $M, $P, $S, $L, $T, $D, $B) = map { "$c$_.luau" } ('ZoneBannerController', 'EventTopController', 'EventTop/Announce', 'EventTop/View', 'EventTop/Under', 'EventTop/Model', 'EventPillsController', 'UI/TopSlot', 'UI/TopSpace', 'UI/TopMotion', 'UI/HudDevice', 'EventBannerController');
my $K = 'shared/Config/EventTop.luau';
my %m = (
	# entrée de zone
	orange => ['zone-tel', $Z, 'speedLevel = if speedLevel == "Orange" then "Red" else speedLevel', ''],
	facile => ['zone-tel', $Z, 'local worst: Level = if RANK[damageLevel] >= RANK[speedLevel] then damageLevel else speedLevel', 'local worst: Level = damageLevel'],
	nomcouleur => ['zone-tel', $Z, 'neat.Look.Color = if typeof(color) == "ColorSequence" then color else neat.LookColor', ''],
	ombre => ['zone-tel', $Z, 'neat.Shadow.Text = target.ZoneName.Text', ''],
	quartdeseconde => ['zone-tel', $K, 'ZoneSettle = 0.25', 'ZoneSettle = 0'],
	dixsecondes => ['zone-tel', $K, 'ZoneAgain = 10', 'ZoneAgain = 1'],
	dernieregagne => ['zone-tel', $Z, 'if asked == mine then', 'if true then'],
	copie => ['zone-tel', $Z, 'if before and before.Started then', 'if false then'],
	hub => ['zone-tel', $Z, "\t\t\tasked += 1\n\t\t\tpending = nil\n\t\t\tleave()", "\t\t\tpending = nil"],
	alerteeteint => ['zone-tel', $Z, "\telseif blocked() or heistShown() then\n\t\thide()", "\telseif false then\n\t\thide()"],
	alertebloque => ['zone-tel', $Z, "\tif blocked() then\n\t\ttrace(`zone {zoneIndex} : rien (RUN!, alerte", "\tif false then\n\t\ttrace(`zone {zoneIndex} : rien (RUN!, alerte"],
	offredabord => ['zone-tel', $Z, 'current.Waited < LEAVE_WAIT and (unknown or current.Space.Leaving(current.Banner))', 'false'],
	arriveevue => ['zone-tel', $L, 'local mine = arrivalRect(object) or rectOf(object)', 'local mine = rectOf(object)'],
	# mouvements
	descente => ['zone-tel', $K, 'DropTime = 0.36', 'DropTime = 0.05'],
	montee => ['zone-tel', $T, '- from) * u * u', '- from) * (1 - (1 - u) * (1 - u))'],
	depassement => ['zone-tel', $K, 'DropBack = 1.2', 'DropBack = 0'],
	reduits => ['zone-tel', $T, "\tlocal move: Move = { Rest = rest, Away = 0, Entering = true }\n\tlocal reduced = Motion.IsReduced()", "\tlocal move: Move = { Rest = rest, Away = 0, Entering = true }\n\tlocal reduced = false"],
	rendues => ['evenement-tel', $T, "\tif tints[object] then\n\t\ttint(object, 1)\n\tend", ''],
	# annonce
	sixsecondes => ['evenement-tel', $K, 'AnnounceTime = 6', 'AnnounceTime = 3'],
	titre => ['evenement-tel', $A, 'body.EventTitle.Text = announced', ''],
	degrade => ['evenement-tel', $A, 'local color = if look then look:FindFirstChild("Announce") else nil', 'local color = nil'],
	zonedite => ['evenement-tel', $A, 'return if zone then (string.gsub(action, "%%d", tostring(zone))) else nil', 'return action'],
	sansnom => ['evenement-tel', $A, 'copy.Pop.FactorLabel.Text = line.Factor or ""', ''],
	bordgauche => ['evenement-tel', $A, 'UDim2.new(0, left + list.AnchorPoint.X * width,', 'UDim2.new(0, left,'],
	largeur => ['evenement-tel', $A, 'numberOf(look, "AnnounceWidth") or view.width', 'view.width'],
	huitpixels => ['evenement-tel', $K, 'NoMutationDrop = 8', 'NoMutationDrop = 0'],
	echelle => ['evenement-pc', $K, '{ 1920, 1.6 }', '{ 1920, 1.75 }'],
	scenecamion => ['evenement-tel', $E, "\tif ok and playing == true then\n\t\treturn true", "\tif false then\n\t\treturn true"],
	volcoupe => ['evenement-tel', $E, 'return current == view and not stealing()', 'return current == view'],
	fourgonbanniere => ['evenement-tel', $B, 'if van and Players.LocalPlayer:GetAttribute("EventTopV4") ~= true then', 'if van then'],
	coffretot => ['evenement-tel', $M, 'if (endsAt or coming) and', 'if endsAt and'],
	coffrechute => ['coffre-tel', $E, 'now() < spawnedAt + FortuneTower.Cutscene.Length', 'now() < spawnedAt'],
	coffrepaslong => ['coffre-tel', $E, 'return type(spawnedAt) ~= "number" or', 'return type(spawnedAt) == "number" and'],
	coffrelance => ['coffre-tel', $E, 'local spawnedAt = Workspace:GetAttribute("VaultSpawnedAt")', 'local endsAt = Workspace:GetAttribute("VaultEndsAt") local spawnedAt = if endsAt then endsAt - FortuneTower.Lifetime else nil'],
	coffredeuxfois => ['coffre-tel', $E, 'while running(launch.Key) and inScene(launch)', 'while inScene(launch)'],
	coffrecoupe => ['coffre-tel', $E, 'or not LiveFeatures.On("VaultCutscene")', ''],
	coffrezone => ['evenement-tel', $M, 'zone or (if name == "Vault" then FortuneTower.Zone else nil)', 'zone'],
	coffreici => ['evenement-tel', $E, "\t\t\tif launch.Here then", "\t\t\tif true then"],
	arrivee => ['arrivee-pc', $K, 'JoinGrace = 2', 'JoinGrace = -1'],
	# l'emblème et sa pastille
	vol => ['evenement-tel', $A, "\t\tAnnounce.Fly(view, body.EventIcon, target, plan.Landed)", "\t\tplan.Landed()"],
	arc => ['evenement-tel', $K, 'FlyBend = 0.8', 'FlyBend = 0.5'],
	avantlheure => ['evenement-tel', $P, 'entry.Event, entry.Empty, entry.Look = true, state == "Fly", look', 'entry.Event, entry.Empty, entry.Look = true, false, look'],
	uneseule => ['evenement-tel', $P, 'if not given[entry.Key] then', 'if true then'],
	tempsapres => ['evenement-tel', $P, "\tif ui.Time then\n\t\tui.Time.Visible = false\n\tend", ''],
	uneheure => ['evenement-tel', $P, 'return if seconds >= 3600 then `{math.floor(seconds / 3600)}h` else LiveEvents.FormatTimer(seconds)', 'return LiveEvents.FormatTimer(seconds)'],
	adroite => ['evenement-tel', $P, 'ui.Frame.LayoutOrder = -index', 'ui.Frame.LayoutOrder = index'],
	troiscases => ['evenement-tel', $K, 'Cells = 3,', 'Cells = 9,'],
	barredoutils => ['evenement-petit', $D, 'out.Cells = math.clamp((out.Right - bar.Right - gap + out.Gap) // (out.Size + out.Gap), corner.MinCells, out.Cells)', ''],
	saut => ['arrivee-tard', $D, "\t\tout.Right = jump.Left - gap", ''],
	sautnuit => ['arrivee-tard', $D, 'x = math.min(x, jump.Left - small.Corner.JumpGap - right)', ''],
	sauttard => ['arrivee-tard', $D, 'if eventCorner and object.Name == "JumpButton" then', 'if false then'],
	nuitenhaut => ['evenement-tel', 'shared/Config/Hud.luau', 'OffsetY = -79', 'OffsetY = 6'],
	nuittele => ['evenement-tele', $D, "\t\tout.Bottom = night.Top - gap - out.Under", ''],
	bulle => ['evenement-tel', $P, 'Line = table.concat(names, " · ")', 'Line = ""'],
	# ensemble
	remplace => ['ensemble-tel', $S, "\tleave()\n\treturn true\n", "\treturn false\n"],
	remplacezone => ['ensemble-tel', $S, 'local leave = if held ~= nil and jobs[1].Swap then heldLeave else nil', 'local leave = nil'],
	offrecede => ['ensemble-tel', $L, "\t\tif events and panel and shown(panel, events) then\n\t\t\treturn true", "\t\tif false then\n\t\t\treturn true"],
	offreattend => ['ensemble-tel', $E, 'return frame.AbsoluteSize.X <= 0 or TopSpace.Leaving(frame)', 'return false'],
	revenge => ['ensemble-tel', $L, 'rect.Bottom += below(object, card.Under)', ''],
	# écran d'aujourd'hui, ou coupé
	reconnu => ['trace-tel', $V, 'if type(look:GetAttribute("AnnounceTitle")) == "string" then', 'if true then'],
	reconnuzone => ['trace-tel', $Z, 'if banner and banner:IsA("GuiObject") and look and look:IsA("UIGradient") and banner:GetAttribute("Name_Zone1") ~= nil then', 'if banner and banner:IsA("GuiObject") then look = { Color = 0 }'],
	coupe => ['coupe-tel', $E, 'return LiveFeatures.On("TopAnnounceV4") and View.IsV4(gui)', 'return View.IsV4(gui)'],
	coupezone => ['coupe-tel', $L, 'return LiveFeatures.On("TopAnnounceV4")', 'return true'],
);
my ($nom, $src) = @ARGV;
if ($nom eq 'liste') { print join(' ', map { "$_:$m{$_}[0]" } sort keys %m), "\n"; exit 0; }
my (undef, $file, $old, $new) = @{ $m{$nom} or die "mutant inconnu : $nom\n" };
open(my $in, '<:raw', "$src/$file") or die; local $/; my $t = <$in>; close $in; $t =~ s/\r//g;
my $n = () = $t =~ /\Q$old\E/g; exit 1 unless $n == 1;
$t =~ s/\Q$old\E/$new/; open(my $out, '>:raw', "$src/$file") or die; print $out $t; close $out;
