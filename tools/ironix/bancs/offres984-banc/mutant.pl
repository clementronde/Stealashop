#!/usr/bin/env perl
# mutant.pl <n> <copie de src> : pose un défaut, échoue s'il ne se pose pas.
use strict; use warnings;
my ($n, $c) = @ARGV;
my $shop = "client/Controllers/RobuxShopController.luau"; my $mon = "shared/Config/Monetization.luau";
my %m = (
	1 => [$shop, 'and not Monetization.OfferHidden(offer.key) and not (offer.key', 'and not (offer.key'],
	2 => [$shop, "\tif Monetization.ServerOfferHidden(offer.key) then", "\tif false then"],
	3 => ["server/Services/MonetizationService.luau", ' or Monetization.ServerOfferHidden(product.Key)', ''],
	4 => ["client/Controllers/RobuxShop/ChanceView.luau", ' and not Monetization.ServerOfferHidden(key)', ''],
	5 => [$mon, '(product.Luck ~= nil or product.Server ~= nil)', 'product.Luck ~= nil'],
	6 => [$mon, 'Ready = SERVER_LUCK', 'Ready = SERVER_LUCK and Features.ServerOffersHidden ~= true'],
	8 => [$shop, 'not Monetization.OfferHidden(offer.key)', 'not Monetization.ServerOfferHidden(offer.key)'],
	9 => [$mon, 'or (product.ShieldSeconds ~= nil and product.Ready)', 'or product.ShieldSeconds ~= nil'],
	7 => [$shop, 'if stairsHidden(offer) or Monetization.ServerOfferHidden(offer.key) then', 'if stairsHidden(offer) then'],
);
my ($f, $a, $b) = @{ $m{$n} // die "mutant $n inconnu\n" };
open my $h, '<:raw', "$c/$f" or die; local $/; my $s = <$h>; close $h;
my $k = ($s =~ s/\Q$a\E/$b/g); die "mutant $n : texte absent\n" unless $k;
open $h, '>:raw', "$c/$f" or die; print $h $s; close $h;
