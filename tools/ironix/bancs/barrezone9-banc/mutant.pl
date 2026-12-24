# Mutants du banc barrezone9 : un par règle. « liste » : nom:partie ; <nom> <src> : le pose ; code 1 si la ligne visée n'y est pas une fois.
use strict; use warnings;
my $c = 'client/Controllers/';
my ($X, $G, $R, $T, $S) = ("${c}UI/ZoneGoalFx.luau", "${c}TreadmillGoalController.luau", "${c}TreadmillRhythmController.luau", 'shared/Config/TreadmillFX.luau', "${c}UI/TopSpace.luau");
my %m = (
	# les « + »
	cinqparseconde => ['vol-tel', $T, 'PerSecond = 5,', 'PerSecond = 8,'],
	groupeperdu => ['vol-tel', $X, 'flight.amount, flight.at, flight.fadeAt = group, now, nil', 'flight.amount, flight.at, flight.fadeAt = group / 2, now, nil'],
	texteseul => ['vol-tel', $R, 'if zoneGoal == nil or not zoneGoal.TakeGain(emit.value) then', 'if zoneGoal == nil or not zoneGoal.TakeGain(1) then'],
	doublon => ['vol-tel', $R, 'if zoneGoal == nil or not zoneGoal.TakeGain(emit.value) then', 'if zoneGoal == nil or zoneGoal.TakeGain(emit.value) or true then'],
	memecote => ['vol-tel', $X, "\t\tside = -side\n", ''],
	loin => ['vol-tel', $T, 'FarX = 104,', 'FarX = 140,'],
	apparition => ['vol-tel', $T, "PopPeak = 1.28,\n\t\t\tPopOver", "PopPeak = 1.1,\n\t\t\tPopOver"],
	pause => ['vol-tel', $T, 'Hold = 0.24,', 'Hold = 0.4,'],
	montee => ['vol-tel', $T, 'Rise = 10,', 'Rise = 0,'],
	taillefin => ['vol-tel', $T, 'EndScale = 0.38,', 'EndScale = 0.8,'],
	courbure => ['vol-tel', $X, 'flight.bend = random:NextNumber(0, FLIGHT.Bend) * side', 'flight.bend = -FLIGHT.Bend * side'],
	cible => ['vol-tel', $G, 'Vector2.new(fill.AbsoluteSize.X, fill.AbsoluteSize.Y / 2)', 'Vector2.new(0, fill.AbsoluteSize.Y / 2)'],
	devant => ['vol-tel', $X, 'local lift = math.max(0, highest + 1 - low)', 'local lift = 0 * low'],
	taillecopie => ['vol-tel', $X, 'model.Size.X.Scale * frame.Size.X.Offset + model.Size.X.Offset', 'model.Size.X.Scale * screen.AbsoluteSize.X + model.Size.X.Offset'],
	echellepc => ['vol-pc', $T, 'PcScale = 1.75,', 'PcScale = 1.57,'],
	echelledesvols => ['vol-pc', $X, 'flight.scale.Scale = size * base' . "\n\t\t\tend", 'flight.scale.Scale = size' . "\n\t\t\tend"],
	copiesneuves => ['vol-tel', $X, 'table.remove(free) or copyPlus(model)', 'copyPlus(model)'],
	copieallumee => ['vol-tel', $X, "\t\tflight.scale.Scale = 0 -- UI/HudMask", "\t\t-- UI/HudMask"],
	joueurhorsimage => ['vol-tel', $X, 'host.Start() or Vector2.new(screen.AbsoluteSize.X / 2, screen.AbsoluteSize.Y / 2)', 'host.Start() :: Vector2'],
	# le compte
	compteurlibre => ['vol-tel', $G, 'return if counter then counter.HoldSpeed(base) else function() end', 'return function() end'],
	retenueoubliee => ['vol-tel', $X, 'hold(if value == speed then nil else value)', 'hold(value)'],
	sansattente => ['vol-tel', $X, 'local waiting = owed + group + air', 'local waiting = 0'],
	remplissage => ['vol-tel', $T, 'FillTime = 0.12,', 'FillTime = 0.3,'],
	poussee => ['vol-tel', $T, 'Peak = 1.045 }', 'Peak = 1.1 }'],
	eclat => ['vol-tel', $X, "\t\t\tglintAt = now\n", ''],
	boucle => ['limites-tel', $X, 'if #flights == 0 and #stars == 0 and', 'if false and #stars == 0 and'],
	rythmecoupe => ['limites-tel', $X, 'if owed > 0 and now - owedAt > SPEC.Stale then', 'if false then'],
	rythme => ['rythme-tel', $R, "\tclock:Deliver(amount, os.clock())\n", "\tclock:Deliver(if zoneGoal and zoneGoal.Opening() == false then amount / 2 else amount, os.clock())\n"],
	# la fête
	fetetrop => ['zones-tel', $T, 'Delay = 0.1, -- après', 'Delay = 1, -- après'],
	dernierplus => ['zones-tel', $X, "\t\t\tclosing = true\n", ''],
	flash => ['zones-tel', $T, 'FlashTime = 0.16,', 'FlashTime = 0.4,'],
	grossit => ['zones-tel', $T, "\t\t\tPeak = 1.2,", "\t\t\tPeak = 1.1,"],
	respire => ['zones-tel', $T, 'Breath = 0.012,', 'Breath = 0.03,'],
	etoiles => ['zones-tel', $T, 'Count = 46,', 'Count = 30,'],
	modeste => ['zones-tel', $X, 'if host.Weak() then STAR.CountWeak else STAR.Count', 'STAR.Count'],
	ellipse => ['zones-tel', $T, 'StartX = 130,', 'StartX = 60,'],
	derriere => ['zones-tel', $X, 'copyStar(model, STAR_COPY, lowest - 1)', 'copyStar(model, STAR_COPY, highest + 1)'],
	couleurs => ['zones-tel', $X, 'object.ImageColor3 = STAR.Colors[random:NextInteger(1, #STAR.Colors)]', 'object.ImageColor3 = STAR.Colors[1]'],
	theme => ['zones-tel', $G, '{ "Panel.Progress.Fill.Art", "BandOpen.OpenBar.OpenArt" }', '{ "Panel.Progress.Fill.Art" }'],
	grandtexte => ['zones-tel', $G, "\tsetVisible(current, \"Title\", not alone)\n", ''],
	motspeed => ['vol-tel', $G, 'setText(current, "Panel.Goal", Format.short(goal.speed :: number))', 'setText(current, "Panel.Goal", string.format(TEXT.Speed, Format.short(goal.speed :: number)))'],
	entree => ['zones-tel', $T, 'Over = 1.9 }', 'Over = 0 }'],
	entreesuite => ['zones-tel', $G, 'fx.Enter() -- la zone d\'après', 'local _ = nil'],
	toutouvert => ['zones-tel', $G, 'if result.countdown then string.format(TEXT_V9.NewZone, result.countdown) else TEXT_V9.Soon', 'TEXT_V9.Soon'],
	consigneouverte => ['zones-tel', $G, "\t\t\tsetVisible(current, \"Panel.Hint\", false)\n", ''],
	ouvertvole => ['zones-tel', $G, "\t\tif bar then\n\t\t\tneed = nil\n", "\t\tif bar then\n\t\t\tneed = 1e30\n"],
	centre => ['zones-tel', $G, 'frame.AnchorPoint = Vector2.new(0.5, 0.5) -- elle', 'frame.AnchorPoint = Vector2.new(0.5, 0) -- elle'],
	# les limites
	descente => ['limites-tel', $G, 'local waited = fx ~= nil and hudShown and fx.Busy()', 'local waited = false'],
	horstapis => ['limites-tel', $G, "\t\tand localPlayer:GetAttribute(MACHINE_ATTRIBUTE) == TREADMILL and not calm()", "\t\tand not calm()"],
	effetsreduits => ['limites-tel', $G, 'localPlayer:GetAttribute(MACHINE_ATTRIBUTE) == TREADMILL and not calm()', 'localPlayer:GetAttribute(MACHINE_ATTRIBUTE) == TREADMILL'],
	fetereduite => ['limites-tel', $X, "\t\thideGlint()\n\t\tif host.Calm() then\n", "\t\thideGlint()\n\t\tif false then\n"],
	fetedeuxfois => ['limites-tel', $G, 'partied = if opened then partied else nil', 'partied = nil'],
	fuite => ['limites-tel', $X, "\t\tdropStars()\n\t\tscale.Scale = base\n\t\tsettle()\n", "\t\tscale.Scale = base\n\t\tsettle()\n"],
	efface => ['limites-tel', $X, "\t\t\tflight.fadeAt = flight.fadeAt or now\n", ''],
	coupeenroute => ['limites-tel', $G, 'and hudV8 == v8 and hudV9 == v9 then', 'and hudV8 == v8 then'],
	tailleaurepos => ['limites-tel', $G, 'space.Taken(hud, hudRest, if fx then fx.Factor() else nil)', 'space.Taken(hud, hudRest)'],
	modele => ['coupe-tel', $G, 'asset:GetAttribute("Design") ~= module.Spec.Design or ', ''],
	interrupteur => ['coupe-tel', $G, 'local v9 = v8 and always() and LiveFeatures.On("ZoneGoalV9")', 'local v9 = v8 and always()'],
);
my ($name, $src) = @ARGV;
if ($name eq 'liste') { print "$_:$m{$_}[0]\n" for sort keys %m; exit 0; }
my $rule = $m{$name} or do { print "mutant inconnu : $name\n"; exit 1; };
my (undef, $file, $old, $new) = @$rule;
open(my $in, '<:raw', "$src/$file") or exit 1; local $/; my $text = <$in>; close $in;
$text =~ s/\r//g;
my $n = () = $text =~ /\Q$old\E/g;
if ($n != 1) { print "mutant $name : ligne visée trouvée $n fois\n"; exit 1; }
$text =~ s/\Q$old\E/$new/;
open(my $out, '>:raw', "$src/$file") or exit 1; print $out $text; close $out;
