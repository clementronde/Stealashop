#!/usr/bin/env perl
# Générateur du profil de fonctions « V1Candidate » (Cantin, 07/12) : écrit src/shared/Config/LaunchProfile.luau à partir
#   - du tableau de lancement docs/claude/liste-lancement.md (colonne « Au lancement ? » : oui, non, ?, vide) ;
#   - des exceptions, ajouts et décisions ouvertes de tools/ironix/profil-lancement.exceptions.tsv ;
#   - de la liste des interrupteurs de src/shared/Config/Features.luau (pour dire ce qui ne correspond plus).
# Aucune valeur n'est inventée : tout vient de ces trois fichiers. Le jeu ne lit que le module généré.
#
# Usage, depuis la racine du dépôt (perl de Git Bash) :
#   perl tools/ironix/profil-lancement.pl              écrit le module et dit ce qui a changé
#   perl tools/ironix/profil-lancement.pl --verifier   n'écrit rien ; sortie 1 si le module n'est plus à jour
#   perl tools/ironix/profil-lancement.pl --sortie F   écrit dans F (« - » : la sortie standard)
#   perl tools/ironix/profil-lancement.pl --racine D   autre racine de dépôt (worktree d'un agent, banc)
# La date et les commits écrits dans le module ne comptent pas pour « à jour » (seul le contenu compte).
#
# Règle du profil (lue par Shared/LaunchProfile) : une fonction « oui » a X = true, une fonction « non » X = false, et
# TOUTE variante XDev est lue false : le DEV lit alors ce que la PROD lirait le jour de la sortie.
use strict;
use warnings;
use utf8;
use POSIX qw(strftime);

my ($racine, $sortie, $verifier) = ('.', undef, 0);
while (@ARGV) {
	my $a = shift @ARGV;
	if ($a eq '--verifier') { $verifier = 1 }
	elsif ($a eq '--sortie') { $sortie = shift @ARGV }
	elsif ($a eq '--racine') { $racine = shift @ARGV }
	else { die "argument inconnu : $a\n" }
}
my $TABLEAU = 'docs/claude/liste-lancement.md';
my $EXCEPTIONS = 'tools/ironix/profil-lancement.exceptions.tsv';
my $FEATURES = 'src/shared/Config/Features.luau';
my $PLAN = 'docs/claude/plan-de-sortie.md';
my $MODULE = 'src/shared/Config/LaunchProfile.luau';
my $PROFIL = 'V1Candidate';
$sortie = "$racine/$MODULE" unless defined $sortie;

sub lire {
	my ($chemin) = @_;
	open(my $f, '<:encoding(UTF-8)', "$racine/$chemin") or die "$chemin illisible : $!\n";
	local $/;
	my $t = <$f>;
	close $f;
	$t =~ s/\r//g;
	return $t;
}

# --- interrupteurs de Config/Features, dans l'ordre du fichier ---
my $features = lire($FEATURES);
my ($corps) = $features =~ /\nlocal Features = \{\n(.*?)\n\}\n\nexport type Features/s or die "$FEATURES : table Features introuvable\n";
my (%drapeau, @ordre);
for my $ligne (split /\n/, $corps) {
	next unless $ligne =~ /^\t([A-Za-z0-9_]+) = (true|false),/;
	die "$FEATURES : interrupteur en double $1\n" if exists $drapeau{$1};
	$drapeau{$1} = $2 eq 'true' ? 1 : 0;
	push @ordre, $1;
}
die "$FEATURES : aucun interrupteur lu\n" unless @ordre;
# Une variante XDev : un nom en « Dev » dont la base X existe.
sub est_variante { my ($n) = @_; return $n =~ /^(.+)Dev$/ && exists $drapeau{$1} }
my @bases = grep { !est_variante($_) } @ordre;

# --- tableau de lancement ---
my (%choix, @lignes_tableau);
for my $ligne (split /\n/, lire($TABLEAU)) {
	next unless $ligne =~ /^\|\s*(oui|non|\?|)\s*\|\s*`([A-Za-z0-9_]+)`[^|]*\|[^|]*\|\s*(?:oui|non)\s*\|\s*(?:oui|non)\s*\|/;
	my ($c, $fonction) = ($1, $2);
	die "$TABLEAU : fonction en double $fonction\n" if exists $choix{$fonction};
	$choix{$fonction} = $c;
	push @lignes_tableau, $fonction;
}
die "$TABLEAU : aucune ligne lue\n" unless @lignes_tableau;

# --- exceptions ---
my (%exception, @ouvertes_generales, @ordre_exceptions);
my $n = 0;
for my $ligne (split /\n/, lire($EXCEPTIONS)) {
	$n++;
	next if $ligne =~ /^\s*(#|$)/;
	my @c = split /\t/, $ligne, -1;
	die "$EXCEPTIONS:$n : 5 colonnes attendues, " . scalar(@c) . " lues\n" unless @c == 5;
	my ($fonction, $valeur, $statut, $source, $note) = @c;
	die "$EXCEPTIONS:$n : statut inconnu « $statut »\n" unless $statut =~ /^(ajout|exception|condition|ouverte)$/;
	if ($fonction eq '*') {
		die "$EXCEPTIONS:$n : une ligne « * » est une décision ouverte\n" unless $statut eq 'ouverte';
		push @ouvertes_generales, { source => $source, note => $note };
		next;
	}
	die "$EXCEPTIONS:$n : valeur « $valeur » (oui ou non)\n" unless $valeur =~ /^(oui|non)$/;
	die "$EXCEPTIONS:$n : $fonction en double\n" if exists $exception{$fonction};
	die "$EXCEPTIONS:$n : $fonction est une variante Dev (écrire la fonction sans « Dev »)\n" if est_variante($fonction);
	$exception{$fonction} = { valeur => $valeur, statut => $statut, source => $source, note => $note };
	push @ordre_exceptions, $fonction;
}

# --- décision par fonction ---
my (@allumees, @eteintes, @sans_choix, @sans_interrupteur, @hors_tableau, %origine);
my %compte = (oui => 0, non => 0, '?' => 0, '' => 0);
for my $fonction (@lignes_tableau) {
	$compte{ $choix{$fonction} }++;
	push @sans_interrupteur, $fonction unless exists $drapeau{$fonction};
}
my @incoherences;
for my $fonction (@ordre_exceptions) {
	my $e = $exception{$fonction};
	push @sans_interrupteur, $fonction unless exists $drapeau{$fonction} || grep { $_ eq $fonction } @sans_interrupteur;
	my $t = $choix{$fonction};
	if ($e->{statut} eq 'ajout' && defined $t && $t ne '') {
		push @incoherences, "$fonction : statut « ajout », mais le tableau dit « $t »";
	}
	if ($e->{statut} eq 'exception' && defined $t && $t eq $e->{valeur}) {
		push @incoherences, "$fonction : statut « exception », mais le tableau dit déjà « $t »";
	}
	if ($e->{statut} eq 'condition' && (!defined $t || $t ne $e->{valeur})) {
		push @incoherences, "$fonction : statut « condition » (valeur du tableau), mais le tableau dit « " . ($t // 'absente') . " »";
	}
}
die "exceptions incohérentes avec le tableau :\n  " . join("\n  ", @incoherences) . "\n" if @incoherences;
my @ouvertes;
for my $fonction (@bases) {
	my $e = $exception{$fonction};
	my $t = $choix{$fonction};
	my $valeur;
	if ($e) {
		$valeur = $e->{valeur};
		$origine{$fonction} = "$e->{statut} : $e->{source}" . (defined $t && $t ne '' ? " ; tableau : $t" : defined $t ? ' ; tableau : sans choix' : ' ; absente du tableau');
		push @ouvertes, { fonction => $fonction, v0 => $valeur, source => $e->{source}, note => $e->{note} } if $e->{statut} eq 'ouverte';
	} elsif (!defined $t) {
		push @hors_tableau, $fonction;
		next;
	} elsif ($t eq '' && $drapeau{$fonction}) {
		# Sans choix à faire : déjà allumée en PROD, le fichier.
		push @sans_choix, $fonction;
		next;
	} elsif ($t eq '') {
		# Ligne ajoutée au tableau, pas encore remplie : décision ouverte, V0 = éteinte (la valeur PROD du fichier).
		$valeur = 'non';
		$origine{$fonction} = 'tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)';
		push @ouvertes, { fonction => $fonction, v0 => $valeur, source => 'tableau', note => 'colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier' };
	} elsif ($t eq '?') {
		# « ? » du tableau : décision ouverte, V0 = la valeur PROD du fichier.
		$valeur = $drapeau{$fonction} ? 'oui' : 'non';
		$origine{$fonction} = 'tableau : ? (V0 : la valeur PROD du fichier)';
		push @ouvertes, { fonction => $fonction, v0 => $valeur, source => 'tableau', note => 'colonne « Au lancement ? » à « ? » : V0 = la valeur PROD du fichier' };
	} else {
		$valeur = $t;
		$origine{$fonction} = "tableau : $t";
	}
	if ($valeur eq 'oui') { push @allumees, $fonction } else { push @eteintes, $fonction }
}
push @ouvertes, map { { fonction => '', v0 => '', source => $_->{source}, note => $_->{note} } } @ouvertes_generales;

# --- empreinte (FNV-1a 32 bits) du contenu du profil : recalculée en jeu par Shared/LaunchProfile.Fingerprint ---
sub fnv {
	my ($texte) = @_;
	utf8::encode($texte);
	my $h = 2166136261;
	for my $o (unpack('C*', $texte)) {
		$h ^= $o;
		$h = ($h * 16777619) & 0xFFFFFFFF;
	}
	return sprintf('%08x', $h);
}
my $canon = "$PROFIL\n" . join('', map { "$_=1\n" } sort @allumees) . join('', map { "$_=0\n" } sort @eteintes);
my $empreinte = fnv($canon);

sub git {
	my $r = `git -C "$racine" @_ 2>/dev/null`;
	$r = '' unless defined $r;
	chomp $r;
	return $r;
}
sub lua {
	my ($t) = @_;
	$t =~ s/\\/\\\\/g;
	$t =~ s/"/\\"/g;
	return "\"$t\"";
}
my $date = strftime('%Y-%m-%d', localtime);
my $commit_tableau = git('log', '-1', '--format=%h', '--', $TABLEAU) || '?';
my $commit_base = git('rev-parse', '--short=8', 'HEAD') || '?';

my @o;
push @o, '--!strict';
push @o, "-- GÉNÉRÉ par tools/ironix/profil-lancement.pl : ne jamais le modifier à la main. Pour le changer : le tableau";
push @o, "-- $TABLEAU ou $EXCEPTIONS, puis relancer le script.";
push @o, '--';
push @o, "-- Profil de fonctions « $PROFIL » (Cantin, 07/12) : la configuration prévue pour la sortie de la V1, jouable sur le";
push @o, '-- jeu DEV pour une séance de validation sans toucher au DEV habituel. Choix du profil et règles : Config/LaunchMode ;';
push @o, '-- logique : Shared/LaunchProfile (branchée dans Shared/LiveFeatures, avant toute lecture de Config/Features) ; rapport';
push @o, '-- de démarrage : LaunchProfileService (serveur) et LaunchProfileController (client), lignes « [V1Candidate] ».';
push @o, '-- Règle : une fonction de On a X = true, une fonction de Off a X = false, et TOUTE variante XDev de Config/Features';
push @o, '-- est lue false : le DEV lit ce que la PROD lirait. Une fonction absente des deux listes garde le X du fichier.';
push @o, '';
push @o, 'local DeepFreeze = require(script.Parent.DeepFreeze)';
push @o, '';
push @o, 'export type Note = { Status: string, Source: string, Note: string }';
push @o, 'export type OpenDecision = { Switch: string, V0: string, Source: string, Text: string }';
push @o, 'export type Profile = { On: { string }, Off: { string } }';
push @o, '';
push @o, 'local LaunchProfile = {';
push @o, "\tGeneratedAt = " . lua($date) . ',';
push @o, "\tSource = {";
push @o, "\t\tTable = " . lua($TABLEAU) . ',';
push @o, "\t\tTableCommit = " . lua($commit_tableau) . ',';
push @o, "\t\tExceptions = " . lua($EXCEPTIONS) . ',';
push @o, "\t\tPlan = " . lua($PLAN) . ',';
push @o, "\t\tBaseCommit = " . lua($commit_base) . ', -- commit sur lequel le script a tourné (le module est dans le suivant)';
push @o, "\t},";
push @o, "\t-- Empreinte du contenu des profils (FNV-1a 32 bits), recalculée en jeu : un module retouché à la main se voit.";
push @o, "\tFingerprint = " . lua($empreinte) . ',';
push @o, "\tProfiles = {";
push @o, "\t\t$PROFIL = {";
push @o, "\t\t\t-- Fonctions allumées (" . scalar(@allumees) . ').';
push @o, "\t\t\tOn = {";
push @o, "\t\t\t\t" . lua($_) . ", -- $origine{$_}" for @allumees;
push @o, "\t\t\t},";
push @o, "\t\t\t-- Fonctions éteintes (" . scalar(@eteintes) . ').';
push @o, "\t\t\tOff = {";
push @o, "\t\t\t\t" . lua($_) . ", -- $origine{$_}" for @eteintes;
push @o, "\t\t\t},";
push @o, "\t\t},";
push @o, "\t} :: { [string]: Profile },";
push @o, "\t-- Valeurs qui ne viennent pas du seul tableau : ajout, exception, condition ou décision ouverte.";
push @o, "\tNotes = {";
for my $fonction (@ordre_exceptions) {
	my $e = $exception{$fonction};
	push @o, "\t\t$fonction = { Status = " . lua($e->{statut}) . ', Source = ' . lua($e->{source}) . ', Note = ' . lua($e->{note}) . ' },';
}
push @o, "\t} :: { [string]: Note },";
push @o, "\t-- Décisions ouvertes : la valeur du profil est une V0 (Switch vide : décision sans interrupteur).";
push @o, "\tOpen = {";
push @o, "\t\t{ Switch = " . lua($_->{fonction}) . ', V0 = ' . lua($_->{v0}) . ', Source = ' . lua($_->{source}) . ', Text = ' . lua($_->{note}) . ' },' for @ouvertes;
push @o, "\t} :: { OpenDecision },";
push @o, "\t-- Lignes du tableau ou des exceptions sans interrupteur dans Config/Features, le jour de la génération.";
push @o, "\tNoSwitch = {" . join(', ', map { lua($_) } @sans_interrupteur) . '} :: { string },';
push @o, "\t-- Interrupteurs de Config/Features absents du tableau et des exceptions, le jour de la génération : X du fichier.";
push @o, "\tNotInTable = {" . join(', ', map { lua($_) } @hors_tableau) . '} :: { string },';
push @o, "\t-- Fonctions du tableau sans choix à faire (déjà allumées en PROD) : X du fichier.";
push @o, "\tUntouched = {";
push @o, "\t\t" . lua($_) . ',' for @sans_choix;
push @o, "\t} :: { string },";
push @o, "\tCounts = {";
push @o, "\t\tTableRows = " . scalar(@lignes_tableau) . ',';
push @o, "\t\tTableYes = $compte{oui},";
push @o, "\t\tTableNo = $compte{non},";
push @o, "\t\tTableOpen = $compte{'?'},";
push @o, "\t\tTableBlank = $compte{''},";
push @o, "\t\tOn = " . scalar(@allumees) . ',';
push @o, "\t\tOff = " . scalar(@eteintes) . ',';
push @o, "\t\tSwitches = " . scalar(@ordre) . ', -- lignes de Config/Features le jour de la génération';
push @o, "\t\tFunctions = " . scalar(@bases) . ', -- une paire X / XDev compte pour une fonction';
push @o, "\t},";
push @o, '}';
push @o, '';
push @o, 'export type LaunchProfile = typeof(LaunchProfile)';
push @o, '';
push @o, 'return DeepFreeze(LaunchProfile)';
my $texte = join("\r\n", @o) . "\r\n";

# Contenu comparable d'un module : sans la date ni les commits.
sub contenu {
	my ($t) = @_;
	$t =~ s/\r//g;
	$t =~ s/^\tGeneratedAt = .*\n//m;
	$t =~ s/^\t\t(?:TableCommit|BaseCommit) = .*\n//mg;
	return $t;
}
my $ancien = '';
if (open(my $f, '<:encoding(UTF-8)', "$racine/$MODULE")) {
	local $/;
	$ancien = <$f>;
	close $f;
}
my $a_jour = contenu($ancien) eq contenu($texte);
binmode(STDERR, ':encoding(UTF-8)');
my $resume = sprintf('profil %s : %d allumées, %d éteintes, %d sans choix, %d hors tableau, %d sans interrupteur, %d décisions ouvertes, empreinte %s',
	$PROFIL, scalar(@allumees), scalar(@eteintes), scalar(@sans_choix), scalar(@hors_tableau), scalar(@sans_interrupteur), scalar(@ouvertes), $empreinte);
if ($verifier) {
	print STDERR "$resume\n";
	print STDERR ($a_jour ? "$MODULE est à jour\n" : "$MODULE n'est PLUS à jour : relancer perl tools/ironix/profil-lancement.pl\n");
	exit($a_jour ? 0 : 1);
}
if ($sortie eq '-') {
	binmode(STDOUT, ':raw:encoding(UTF-8)');
	print $texte;
} elsif ($a_jour && $sortie eq "$racine/$MODULE") {
	print STDERR "$resume\n$MODULE déjà à jour : pas réécrit\n";
} else {
	open(my $f, '>:raw:encoding(UTF-8)', $sortie) or die "$sortie : $!\n";
	print $f $texte;
	close $f;
	print STDERR "$resume\n$sortie écrit\n";
}
