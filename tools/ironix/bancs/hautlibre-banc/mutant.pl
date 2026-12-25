# Pose le mutant <nom> dans la copie de src <dossier> ; code 1 si la ligne visée n'existe pas exactement une fois.
use strict; use warnings;
my ($nom, $src) = @ARGV;
my $S = 'client/Controllers/UI/TopSpace.luau'; my $U = 'client/Controllers/UnlockBannerController.luau'; my $B = 'client/Controllers/Escape/SecuredBanner.luau';
my $T = 'client/Controllers/TutorialV4Controller.luau'; my $Z = 'client/Controllers/ZoneBannerController.luau'; my $A = 'client/Controllers/AnnounceController.luau';
my %m = (
	bandeausourd => [$U, 'gateBusy = taken(view :: View, b.carrying) or gateBusy', 'local _ = taken'],
	apresportage => [$U, 'if carrying or os.clock() - freeAt < AFTER_CARRY then', 'if carrying then'],
	alerte => [$S, '{ Screen = "UI_TheftAlert", Path = "Banner" },', ''],
	dessous => [$S, 'if shift <= 0 or', 'if true or'],
	rangee => [$S, 'if type(row) == "number" and', 'if false and'],
	tropbas => [$S, 'or (screen and mine.Bottom + shift > origin + screen.AbsoluteSize.Y * LOWEST)', ''],
	reserve => [$B, 'if spaced and slot and slot.On() then', 'if false then'],
	suit => [$B, 'if want ~= target then', 'if false then'],
	consigne => [$T, 'local shift = V7S.TopSpace.Below(label, rest).Y.Offset - rest.Y.Offset', 'local shift = 0'],
	zone => [$Z, 'or escapeShown()', ''],
	caisse => [$A, 'boxCard.Position = bannerObject.Position', 'local _ = bannerObject'],
	caisserendue => [$A, "		boxCard.Position = place\n", ''],
);
if ($nom eq 'liste') { print join(' ', sort keys %m), "\n"; exit 0; }
my ($file, $old, $new) = @{ $m{$nom} or die "mutant inconnu : $nom\n" };
open(my $in, '<:raw', "$src/$file") or die; local $/; my $t = <$in>; close $in; $t =~ s/\r//g;
my $n = () = $t =~ /\Q$old\E/g; exit 1 unless $n == 1;
$t =~ s/\Q$old\E/$new/; open(my $out, '>:raw', "$src/$file") or die; print $out $t; close $out;
