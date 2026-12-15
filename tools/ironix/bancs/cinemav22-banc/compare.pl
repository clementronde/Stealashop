#!/usr/bin/perl
# Banc cinemav22, comparaison (L-912, « copie conforme ») : le module du jeu src/client/Controllers/ShelfOpen/CinemaV22.luau
# doit redonner, caractère pour caractère, le fichier de Clément tools/clement/colis_ouverture_v22_demo.luau quand on défait
# ses blocs « -- ADAPT L-912 (n) : raison » … « -- FIN ADAPT » (lignes « --| » = les siennes, remises ; autres lignes du
# bloc = le remplacement, retirées). Hors des blocs : aucune différence permise. Raisons permises : (1) à (6) du brief.
# Auto-contrôle : une seule valeur changée hors des blocs (et une dans une ligne « --| ») doit rougir la comparaison.
#   perl compare.pl <démo> <module>      VERBOSE=1 : liste des blocs
use strict;
use warnings;

my ($demoPath, $modPath) = @ARGV;
my ($checks, $fails) = (0, 0);
sub check {
	my ($ok, $label) = @_;
	$checks++;
	if ($ok) { print "  ok   $label\n" if $ENV{VERBOSE}; }
	else { $fails++; print "  ÉCHEC $label\n"; }
}
sub lines {
	my ($path) = @_;
	open my $fh, "<:raw", $path or die "lecture impossible : $path\n";
	local $/;
	my $text = <$fh>;
	close $fh;
	$text =~ s/\r\n/\n/g;
	my @l = split /\n/, $text, -1;
	pop @l if @l && $l[-1] eq ""; # fin de fichier
	return @l;
}
# Défait les blocs ADAPT ; rend (lignes reconstruites, blocs, erreurs de forme).
sub rebuild {
	my @mod = @_;
	my (@out, @blocks, @errors);
	my $in = undef;
	for my $i (0 .. $#mod) {
		my $line = $mod[$i];
		my $n = $i + 1;
		if ($line =~ /^-- ADAPT L-912 \((\d)\) : (.+)$/) {
			push @errors, "ligne $n : bloc ADAPT ouvert dans un autre (ligne $in->{line})" if $in;
			push @errors, "ligne $n : raison ($1) hors de la liste (1) à (6)" if $1 < 1 || $1 > 6;
			$in = { line => $n, code => $1, reason => $2, orig => 0, new => 0 };
			next;
		}
		if ($line =~ /ADAPT L-912/ && $line !~ /^-- ADAPT L-912 \(\d\) : .+$/ && !$in) {
			push @errors, "ligne $n : en-tête ADAPT mal formé";
		}
		if ($line eq "-- FIN ADAPT") {
			if (!$in) { push @errors, "ligne $n : FIN ADAPT sans bloc"; next; }
			push @blocks, { %$in, end => $n };
			$in = undef;
			next;
		}
		if ($in) {
			if ($line =~ /^--\|(?: (.*))?$/) {
				push @out, defined $1 ? $1 : "";
				$in->{orig}++;
			} else {
				$in->{new}++;
			}
			next;
		}
		push @errors, "ligne $n : ligne « --| » hors d'un bloc ADAPT" if $line =~ /^--\|/;
		push @out, $line;
	}
	push @errors, "bloc ADAPT de la ligne $in->{line} jamais fermé" if $in;
	return (\@out, \@blocks, \@errors);
}
sub firstDiff {
	my ($a, $b) = @_;
	my $max = @$a > @$b ? scalar @$a : scalar @$b;
	for my $i (0 .. $max - 1) {
		my $x = $a->[$i] // "<fin>";
		my $y = $b->[$i] // "<fin>";
		return ($i + 1, $x, $y) if $x ne $y;
	}
	return ();
}

my @demo = lines($demoPath);
my @mod = lines($modPath);
check(@demo == 1712, "fichier de Clément : 1 712 lignes (version 974707dd), lu : " . scalar(@demo));
{
	use Digest::SHA qw(sha256_hex);
	my $sha = sha256_hex(join("\n", @demo) . "\n");
	check($sha eq "6a07037b4dc98f8bff24ef482d8d3146de6e9a823cb343537aa52d2c2981d2b4",
		"fichier de Clément : empreinte SHA-256 de la version validée (974707dd), lue $sha");
	my $declared = grep { /6a07037b4dc98f8bff24ef482d8d3146de6e9a823cb343537aa52d2c2981d2b4/ } @mod;
	check($declared == 1, "module : la révision de la démo (commit et empreinte) écrite en en-tête");
}
# Blocs déclarés (blocs-adapt.txt) : chaque bloc du module, dans l'ordre, ligne pour ligne.
my $manifestPath = $ARGV[2] // do { (my $d = $0) =~ s{[^/\\]*$}{}; "${d}blocs-adapt.txt" };
my @declared;
for my $line (lines($manifestPath)) {
	next if $line =~ /^# / && !@declared;
	if ($line =~ /^=== (A\d\d) catégorie \((\d)\)$/) {
		push @declared, { id => $1, code => $2, lines => [] };
		next;
	}
	push @{ $declared[-1]{lines} }, $line if @declared;
}
sub moduleBlocks {
	my @m = @_;
	my (@list, $cur);
	for my $line (@m) {
		$cur = { lines => [] } if $line =~ /^-- ADAPT L-912 /;
		push @{ $cur->{lines} }, $line if $cur;
		if ($line eq "-- FIN ADAPT" && $cur) { push @list, $cur; $cur = undef; }
	}
	return @list;
}
my @actual = moduleBlocks(@mod);
check(@declared > 0 && @actual == @declared, "blocs ADAPT : " . scalar(@actual) . " dans le module, " . scalar(@declared) . " déclarés");
for my $i (0 .. ($#actual > $#declared ? $#actual : $#declared)) {
	my $a = $actual[$i];
	my $d = $declared[$i];
	if (!$d) { check(0, "bloc ADAPT non déclaré : " . $a->{lines}[0]); next; }
	if (!$a) { check(0, "bloc déclaré $d->{id} absent du module"); next; }
	check($d->{code} >= 1 && $d->{code} <= 6, "$d->{id} : catégorie ($d->{code}) parmi les six du brief");
	my $same = join("\n", @{ $a->{lines} }) eq join("\n", @{ $d->{lines} });
	my ($code) = $a->{lines}[0] =~ /^-- ADAPT L-912 \((\d)\)/;
	check($same && defined $code && $code == $d->{code}, "$d->{id} : bloc identique à sa déclaration ($a->{lines}[0])");
}
my ($out, $blocks, $errors) = rebuild(@mod);
check(!@$errors, "blocs ADAPT bien formés" . (@$errors ? " : " . join(" ; ", @$errors) : ""));
check(@$blocks > 0, "au moins un bloc ADAPT");
my %codes;
for my $b (@$blocks) {
	$codes{$b->{code}}++;
	printf "  bloc (%d) lignes %d-%d : %d ligne(s) de Clément remplacée(s) par %d : %s\n", $b->{code}, $b->{line}, $b->{end}, $b->{orig}, $b->{new}, $b->{reason} if $ENV{VERBOSE};
	check(length($b->{reason}) >= 10, "bloc de la ligne $b->{line} : raison écrite");
}
# Ligne à ligne : chaque ligne reconstruite = celle de Clément.
my $same = 0;
for my $i (0 .. $#demo) {
	my $ok = defined $out->[$i] && $out->[$i] eq $demo[$i];
	$same++ if $ok;
	$checks++;
	if (!$ok) {
		$fails++;
		my $got = $out->[$i] // "<fin>";
		print "  ÉCHEC ligne $i+1 de Clément différente hors des blocs ADAPT :\n    attendu : $demo[$i]\n    module  : $got\n" if $fails <= 5;
	}
}
check(@$out == @demo, "même nombre de lignes après reconstruction (" . scalar(@$out) . " / " . scalar(@demo) . ")");
printf "  %d ligne(s) de Clément sur %d retrouvées ; %d bloc(s) ADAPT (%s)\n", $same, scalar(@demo), scalar(@$blocks),
	join(", ", map { "($_) ×$codes{$_}" } sort keys %codes);

# Auto-contrôle : la comparaison rougit si une seule valeur change.
my @mutants = (
	["hors bloc : QTE.perfect 100 → 101", qr/^local QTE=\{perfect=100,/, sub { $_[0] =~ s/perfect=100/perfect=101/ }],
	["hors bloc : durée du flash 11 → 12", qr/^\s+local a=math\.max\(0,\.68\*\(1-\(f-q\.eclat\)\/11\)\)/, sub { $_[0] =~ s/\/11\)\)/\/12))/ }],
	["hors bloc : couleur orClair", qr/^\s+local orClair=hex\("FFE054"\)/, sub { $_[0] =~ s/FFE054/FFE055/ }],
	["ligne « --| » : graine de tournage", qr/^--\|\s+local rng=Random\.new\(q\.graines\[1\]\)/, sub { $_[0] =~ s/graines\[1\]/graines[2]/ }],
	["ligne ajoutée hors bloc", qr/^local CAS="Commun"$/, sub { $_[0] .= "\nlocal ajout=true" }],
);
# Auto-contrôle des déclarations : un bloc changé (une valeur de remplacement) ou un bloc ajouté doit rougir.
for my $m (["valeur changée dans un bloc déclaré", qr/^local NOM = "CinemaV22"$/, sub { $_[0] = 'local NOM = "CinemaV23"' }],
	["bloc ajouté non déclaré", qr/^local CAS="Commun"$/, sub { $_[0] .= "\n-- ADAPT L-912 (5) : bloc ajouté sans déclaration\n-- FIN ADAPT" }]) {
	my ($label, $re, $edit) = @$m;
	my @copy = @mod;
	my $hit = 0;
	for my $l (@copy) {
		if (!$hit && $l =~ $re) { $edit->($l); $hit = 1; }
	}
	@copy = map { split /\n/, $_, -1 } @copy;
	my @b = moduleBlocks(@copy);
	my $differs = @b != @declared;
	for my $i (0 .. $#b) {
		$differs ||= !$declared[$i] || join("\n", @{ $b[$i]{lines} }) ne join("\n", @{ $declared[$i]{lines} });
	}
	check($hit && $differs, "auto-contrôle ($label) : les déclarations rougissent");
}
for my $m (@mutants) {
	my ($label, $re, $edit) = @$m;
	my @copy = @mod;
	my $hit = 0;
	for my $l (@copy) {
		if (!$hit && $l =~ $re) { $edit->($l); $hit = 1; }
	}
	@copy = map { split /\n/, $_, -1 } @copy;
	my ($o2) = rebuild(@copy);
	my @d = firstDiff($o2, \@demo);
	check($hit && @d > 0, "auto-contrôle ($label) : la comparaison rougit" . ($hit ? "" : " (ligne visée introuvable)"));
}
print "banc cinemav22 comparaison : $checks vérification(s), $fails échec(s)\n";
exit($fails > 0 ? 1 : 0);
