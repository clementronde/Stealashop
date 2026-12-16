#!/usr/bin/env perl
# paires.pl (F-041, chantier de fidélité du 16/12 ; contrôle UI-11 de docs/claude/chantier-fidelite/PROCEDURE-PROD.md) :
# confronte le contenu d'une place (relevé de releve-place.luau) et la configuration d'un jeu (Config/Features + clés
# Configs « Feature_X ») aux tables paires.tsv (écran présent ⇒ interrupteurs) et prerequis.tsv (clé ⇒ ses prérequis).
# Lecture seule. Aucune valeur de jeu calculée ici : seules les tables et les fichiers donnés font foi.
#
#   perl paires.pl --features <Features.luau> --place <relevé> [--cles <fichier>]… [--env prod|dev] [--tables <dossier>]
#
#   --env prod (défaut) : valeur d'un interrupteur X = clé Configs Feature_X si donnée, sinon le fichier (X). C'est la
#                         configuration de la PROD, et celle du TEST quand on le joue « avec les clés de la PROD ».
#   --env dev           : X ou XDev (chacun : clé Configs, sinon le fichier), comme le jeu DEV, TEST et LAB.
#   --cles <fichier>    : clés Configs posées dans le jeu (répétable, la dernière gagne). Toute ligne qui contient
#                         « Feature_<Nom> » puis plus loin « true » ou « false » (ex. « Feature_UnboxCamera = false », ou
#                         une ligne de tableau « | `Feature_UnboxCamera` | false | 14/12 | … ») ; ignorées : lignes qui
#                         commencent par « # » et lignes qui contiennent « retirée » (clé retirée du jeu).
#   --place <relevé>    : une ligne par objet (« StarterGui/UI_Index/Root/ItemPanel »), par attribut
#                         (« StarterGui/UI_Admin/Root@F2R=true ») ou par fait (« FAIT/CouloirCourt ») ; « # » = commentaire.
#
# Sortie : une ligne « INCOHÉRENT … » par paire ou prérequis non tenu, puis « paires.pl : N contrôle(s), M incohérence(s) ».
# Code : 0 = cohérent ; 1 = au moins une incohérence (ne pas publier tel quel) ; 2 = entrée ou table invalide.
use strict;
use warnings;
use utf8;
use File::Basename qw(dirname);
binmode STDOUT, ':encoding(UTF-8)';
binmode STDERR, ':encoding(UTF-8)';

my ($features, $place, $env, $tables) = (undef, undef, 'prod', dirname(__FILE__));
my @cles;
while (@ARGV) {
	my $a = shift @ARGV;
	if ($a eq '--features') { $features = shift @ARGV }
	elsif ($a eq '--place') { $place = shift @ARGV }
	elsif ($a eq '--cles') { push @cles, shift @ARGV }
	elsif ($a eq '--env') { $env = shift @ARGV }
	elsif ($a eq '--tables') { $tables = shift @ARGV }
	else { meurt("argument inconnu : $a") }
}
sub meurt { print STDERR "paires.pl : $_[0]\n"; exit 2 }
meurt("--features <Features.luau> manquant") unless defined $features;
meurt("--place <relevé> manquant") unless defined $place;
meurt("--env prod ou dev, pas « $env »") unless $env eq 'prod' || $env eq 'dev';

sub lignes {
	my ($f) = @_;
	open(my $h, '<:encoding(UTF-8)', $f) or meurt("illisible : $f");
	my @l = map { s/\r?\n\z//r } <$h>;
	close $h;
	return @l;
}

# Config/Features : « <TAB>Nom = true|false, » au premier niveau de la table (première occurrence).
my %fichier;
for (lignes($features)) {
	next unless /^\t([A-Za-z_][A-Za-z0-9_]*) = (true|false)\b/;
	$fichier{$1} = $2 eq 'true' ? 1 : 0 unless exists $fichier{$1};
}
meurt("aucun interrupteur lu dans $features") unless %fichier;

my %configs;
for my $f (@cles) {
	for (lignes($f)) {
		next if /^\s*#/ || /retir[ée]e/;
		next unless /Feature_([A-Za-z_][A-Za-z0-9_]*)\b(.*)$/;
		my ($nom, $reste) = ($1, $2);
		next unless $reste =~ /\b(true|false)\b/;
		$configs{$nom} = $1 eq 'true' ? 1 : 0;
	}
}

# Valeur d'une clé seule (clé Configs, sinon le fichier ; absente des deux : éteinte) et sa source.
sub valeur {
	my ($n) = @_;
	return ($configs{$n}, 'clé Configs') if exists $configs{$n};
	return ($fichier{$n} // 0, 'fichier');
}
sub allume {
	my ($n) = @_;
	my ($v, $s) = valeur($n);
	return (1, $s) if $v;
	if ($env eq 'dev') {
		my ($vd, $sd) = valeur("${n}Dev");
		return (1, "$sd, ${n}Dev") if $vd;
	}
	return (0, $s);
}

# Relevé de la place.
my @releve = grep { $_ ne '' && !/^\s*#/ } map { s/^\s+|\s+$//gr } lignes($place);

sub motif_re {
	my ($m) = @_;
	my ($chemin, $attr) = split /@/, $m, 2;
	my @segs = split m{/}, $chemin;
	my $re = '';
	for my $i (0 .. $#segs) {
		my $s = $segs[$i];
		if ($s eq '**') { $re .= '(?:[^/@]+/)*'; next }
		$re .= join('[^/@]*', map { quotemeta } split /\*/, $s, -1);
		$re .= '/' if $i < $#segs;
	}
	if (defined $attr) {
		$re .= '@' . ($attr =~ /=/ ? quotemeta($attr) : quotemeta($attr) . '=.*');
	}
	return qr/^$re$/;
}
sub present {
	my ($m) = @_;
	my $re = motif_re($m);
	for (@releve) { return 1 if $_ =~ $re }
	return 0;
}

sub table {
	my ($f, $cols) = @_;
	my @rows;
	for (lignes($f)) {
		next if /^\s*#/ || /^\s*$/;
		my @c = split /\t/;
		meurt("$f : $cols colonnes attendues : $_") unless @c == $cols;
		push @rows, [map { s/^\s+|\s+$//gr } @c];
	}
	return @rows;
}
my @paires = table("$tables/paires.tsv", 4);
my @prereq = table("$tables/prerequis.tsv", 4);

# Une clé des tables absente de Config/Features : table fausse (clé renommée ou retirée).
my %vu;
for my $r (@paires) { $vu{$_} = 1 for split /\s*,\s*/, $r->[2] }
for my $r (@prereq) { $vu{$r->[1]} = 1; $vu{$_} = 1 for split /\s*,\s*/, $r->[2] }
my @inconnues = grep { !exists $fichier{$_} } sort keys %vu;
meurt("clé(s) des tables absente(s) de Config/Features : @inconnues") if @inconnues;

my ($n, $k) = (0, 0);
for my $r (@paires) {
	my ($id, $motifs, $cles) = @$r;
	my $trouve;
	for my $alt (split /\s*\|\s*/, $motifs) {
		my @tous = split /\s*&\s*/, $alt;
		if (!grep { !present($_) } @tous) { $trouve = $alt; last }
	}
	for my $c (split /\s*,\s*/, $cles) {
		$n++;
		next unless defined $trouve;
		my ($on, $src) = allume($c);
		next if $on;
		$k++;
		print "INCOHÉRENT paire $id : « $trouve » présent dans la place, $c éteint en $env ($src)\n";
	}
}
for my $r (@prereq) {
	my ($fn, $cle, $pre) = @$r;
	my ($on, $src) = allume($cle);
	for my $p (split /\s*,\s*/, $pre) {
		$n++;
		next unless $on;
		my ($pon, $psrc) = allume($p);
		next if $pon;
		$k++;
		print "INCOHÉRENT prérequis $fn : $cle allumé en $env ($src) sans $p ($psrc)\n";
	}
}
print "paires.pl : $n contrôle(s), $k incohérence(s) (env $env, " . scalar(@releve) . " ligne(s) de relevé, "
	. scalar(keys %configs) . " clé(s) Configs)\n";
exit($k ? 1 : 0);
