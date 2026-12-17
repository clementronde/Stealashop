#!/usr/bin/perl
# Banc l953casse, accroche (L-953) : dans StoreHeistService, le lot casse n'ajoute que l'accroche Smash, nil tant que
# StoreSmashService (interrupteur allumé) ne l'a pas posée : chaque appel est derrière « StoreHeistService.Smash ~= nil »,
# protégé (pcall), le début jamais sur un rayon d'événement ni sur un contenu imposé par le tuto, après RevealStarted.
#   perl accroche.pl <StoreHeistService.luau>
use strict;
use warnings;
my ($path) = @ARGV;
my ($checks, $fails) = (0, 0);
sub check {
	my ($ok, $label) = @_;
	$checks++;
	if ($ok) { print "  ok   $label\n" if $ENV{VERBOSE}; }
	else { $fails++; print "  ÉCHEC $label\n"; }
}
open my $fh, "<:raw", $path or die "lecture impossible : $path\n";
local $/;
my $text = <$fh>;
close $fh;
$text =~ s/\r\n/\n/g;
my @lines = split /\n/, $text;
my @smash = grep { $lines[$_] =~ /Smash/ && $lines[$_] !~ /^\s*--/ } 0 .. $#lines;
check(@smash == 5, "cinq lignes de code parlent de Smash (déclaration, deux gardes, deux appels), lu " . scalar(@smash));
check((grep { $lines[$_] eq "StoreHeistService.Smash = nil :: any" } @smash) == 1, "accroche déclarée à nil (coupé : rien)");
my @calls = grep { $lines[$_] =~ /pcall\(StoreHeistService\.Smash\.(Begin|Ended),/ } @smash;
check(@calls == 2, "deux appels protégés (pcall) : Begin et Ended");
for my $i (@calls) {
	check($lines[$i - 1] =~ /^\s*if StoreHeistService\.Smash ~= nil/ || $lines[$i - 2] =~ /^\s*if StoreHeistService\.Smash ~= nil/, "appel de la ligne " . ($i + 1) . " derrière « Smash ~= nil »");
}
my ($begin) = grep { $lines[$_] =~ /Smash\.Begin/ } @smash;
my ($guard) = grep { $lines[$_] =~ /^\s*if StoreHeistService\.Smash ~= nil and not store\.Event and not imposed then$/ } @smash;
check(defined $guard && defined $begin && $guard < $begin && $begin - $guard <= 2, "début : jamais sur un rayon d'événement (store.Event) ni sur un contenu imposé (tuto)");
my ($fire) = grep { $lines[$_] =~ /fireReveal\("RevealStarted", player, store\.Id, slot\.Name, final\.ItemId, final\.Rarity, effect, math\.min\(weight, 1_000_000\), math\.min\(scale, 100\), sizeClass, id, plan, revealIncome\(final\)\)$/ } 0 .. $#lines;
check(defined $fire && defined $guard && $guard == $fire + 2, "début juste après RevealStarted (envoi d'avant inchangé)");
my ($ended) = grep { $lines[$_] =~ /Smash\.Ended/ } @smash;
check(defined $ended && $lines[$ended - 2] =~ /fireReveal\("RevealEnded", session\.Id\)/, "fin juste après RevealEnded");
print "banc l953casse accroche : $checks vérification(s), $fails échec(s)\n";
exit($fails > 0 ? 1 : 0);
