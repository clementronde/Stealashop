#!/usr/bin/env perl
# Générateur du profil de fonctions « V1Candidate » (Cantin, 07/12) : écrit src/shared/Config/LaunchProfile.luau à partir
#   - de la liste des interrupteurs de src/shared/Config/Features.luau (ce qui est allumé dans le DEV) ;
#   - des exclusions, outils de test, ajouts et décisions ouvertes de tools/ironix/profil-lancement.exceptions.tsv ;
#   - du tableau de lancement docs/claude/liste-lancement.md (colonne « Au lancement ? » : oui, non, ?, vide), qui ne
#     sert plus qu'à dire ce que l'ancienne règle aurait éteint (liste « était non » du rapport).
# Aucune valeur n'est inventée : tout vient de ces trois fichiers. Le jeu ne lit que le module généré.
#
# Usage, depuis la racine du dépôt (perl de Git Bash) :
#   perl tools/ironix/profil-lancement.pl              écrit le module, dit ce qui a changé et liste les « non » d'avant
#                                                      allumés par la règle, les outils de test et les exclusions
#   perl tools/ironix/profil-lancement.pl --verifier   n'écrit rien ; sortie 1 si le module n'est plus à jour
#   perl tools/ironix/profil-lancement.pl --sortie F   écrit dans F (« - » : la sortie standard)
#   perl tools/ironix/profil-lancement.pl --racine D   autre racine de dépôt (worktree d'un agent, banc)
# La date et les commits écrits dans le module ne comptent pas pour « à jour » (seul le contenu compte).
#
# Règle du profil (Cantin, 10/12 : « ce qu'il y a dans le V1 candidate, il faut que tu mettes tout ce qu'on a fait dans
# le DEV, la dernière version […] Sur le DEV il y a des choses qu'on ne veut pas forcément voir à la sortie : dans ce
# cas, c'est moi qui le dis […] Mais pas l'inverse. ») : « DEV moins les exclusions de Cantin ».
#   - Chaque fonction de Config/Features est rangée dans On ou dans Off (une paire X / XDev compte pour une fonction).
#   - Allumée dans le DEV (X = true, ou XDev = true) : On. Les clés Feature_X posées dans les Configs du jeu DEV ne sont
#     pas lues ici (le générateur ne les connaît pas) : le fichier seul fait foi.
#   - Off seulement si Cantin l'a exclue explicitement : statut « exclu » du fichier d'exceptions, source obligatoire
#     « Cantin JJ/MM : ses mots ». Les « non » d'avant (tableau, Clément, V0 du chef, absente du tableau) ne suffisent
#     plus : la fonction passe On et le rapport la liste (« était non selon … »), pour que Cantin l'exclue s'il le veut.
#   - Outils de test (statut « outil » : forçages d'admin, aides de Studio, soupapes de séance) : ils suivent le DEV,
#     sauf valeur « non » pour une raison technique écrite dans la note ; listés à part dans le rapport.
#   - Éteinte aussi dans le DEV : Off (rien n'est inventé), sauf une ligne « oui » du fichier d'exceptions dont la source
#     cite Cantin (décision explicite d'allumer hors du DEV : boutique Robux, ×3 Luck en attente).
#   - Shared/LaunchProfile pose X = la valeur du profil et lit TOUTE variante XDev à false : la candidate lit les X.
use strict;
use warnings;
use utf8;
use POSIX qw(strftime);
binmode(STDERR, ':encoding(UTF-8)');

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
my $REGLE = 'DEV moins les exclusions de Cantin (10/12)';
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
# Allumée dans le DEV : X, ou sa variante XDev (le fichier ; ProductIds.IsDev vrai sur le jeu DEV).
sub dev_allumee { my ($f) = @_; return $drapeau{$f} || $drapeau{"${f}Dev"} }
sub dev_par { my ($f) = @_; return $drapeau{$f} ? "$f = true" : "${f}Dev = true" }

# --- tableau de lancement ---
my (%choix, %remarque, @lignes_tableau);
for my $ligne (split /\n/, lire($TABLEAU)) {
	next unless $ligne =~ /^\|\s*(oui|non|\?|)\s*\|\s*`([A-Za-z0-9_]+)`[^|]*\|[^|]*\|\s*(?:oui|non)\s*\|\s*(?:oui|non)\s*\|/;
	my ($c, $fonction) = ($1, $2);
	die "$TABLEAU : fonction en double $fonction\n" if exists $choix{$fonction};
	$choix{$fonction} = $c;
	my @cellules = split /\|/, $ligne, -1;
	my $r = defined $cellules[9] ? $cellules[9] : '';
	$r =~ s/^\s+|\s+$//g;
	$remarque{$fonction} = $r eq '—' ? '' : $r;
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
	die "$EXCEPTIONS:$n : statut inconnu « $statut »\n" unless $statut =~ /^(ajout|exception|condition|ouverte|exclu|outil)$/;
	if ($fonction eq '*') {
		die "$EXCEPTIONS:$n : une ligne « * » est une décision ouverte\n" unless $statut eq 'ouverte';
		push @ouvertes_generales, { source => $source, note => $note };
		next;
	}
	if ($statut eq 'exclu') {
		die "$EXCEPTIONS:$n : $fonction exclue : valeur « non » attendue\n" unless $valeur eq 'non';
		die "$EXCEPTIONS:$n : $fonction exclue sans la source de Cantin (« Cantin JJ/MM : ses mots »)\n" unless $source =~ /^Cantin \d\d\/\d\d : \S/;
	} elsif ($statut eq 'outil') {
		die "$EXCEPTIONS:$n : outil $fonction : valeur « - » (suit le DEV) ou « non » (raison technique) attendue\n" unless $valeur =~ /^(-|non)$/;
		die "$EXCEPTIONS:$n : outil $fonction coupé sans la raison technique (colonne note)\n" if $valeur eq 'non' && $note !~ /\S/;
	} else {
		die "$EXCEPTIONS:$n : valeur « $valeur » (oui ou non)\n" unless $valeur =~ /^(oui|non)$/;
	}
	die "$EXCEPTIONS:$n : $fonction en double\n" if exists $exception{$fonction};
	die "$EXCEPTIONS:$n : $fonction est une variante Dev (écrire la fonction sans « Dev »)\n" if est_variante($fonction);
	$exception{$fonction} = { valeur => $valeur, statut => $statut, source => $source, note => $note };
	push @ordre_exceptions, $fonction;
}

# --- cohérence du tableau et des exceptions ---
my (@sans_choix, @hors_tableau, @sans_interrupteur);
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

# --- ancienne règle (tableau, exceptions, X du fichier ; avant le 10/12) : seulement pour lister ce qui change ---
my (%ancien, %origine_ancienne);
for my $fonction (@bases) {
	my $e = $exception{$fonction};
	my $t = $choix{$fonction};
	my $r = defined $remarque{$fonction} && $remarque{$fonction} ne '' ? ", « $remarque{$fonction} »" : '';
	if ($e && $e->{statut} !~ /^(exclu|outil)$/) {
		$ancien{$fonction} = $e->{valeur};
		$origine_ancienne{$fonction} = "$e->{statut} : $e->{source}" . (defined $t && $t ne '' ? " ; tableau : $t$r" : defined $t ? ' ; tableau : sans choix' : ' ; absente du tableau');
	} elsif (!defined $t) {
		push @hors_tableau, $fonction unless $e;
		$ancien{$fonction} = $drapeau{$fonction} ? 'oui' : 'non';
		$origine_ancienne{$fonction} = 'absente du tableau : X du fichier = ' . ($drapeau{$fonction} ? 'true' : 'false') . ', variante Dev éteinte';
	} elsif ($t eq '' && $drapeau{$fonction}) {
		push @sans_choix, $fonction;
		$ancien{$fonction} = 'oui';
		$origine_ancienne{$fonction} = 'tableau : sans choix, déjà allumée en PROD';
	} elsif ($t eq '') {
		$ancien{$fonction} = 'non';
		$origine_ancienne{$fonction} = 'tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)';
	} elsif ($t eq '?') {
		$ancien{$fonction} = $drapeau{$fonction} ? 'oui' : 'non';
		$origine_ancienne{$fonction} = 'tableau : ?, V0 du chef : la valeur PROD du fichier';
	} else {
		$ancien{$fonction} = $t;
		$origine_ancienne{$fonction} = "tableau : $t$r";
	}
}

# --- règle du 10/12 : décision par fonction ---
my (@allumees, @eteintes, %origine, %valeur, @exclues, @outils, @etaient_non, @hors_dev, @etaient_oui);
for my $fonction (@bases) {
	my $e = $exception{$fonction};
	my $dev = dev_allumee($fonction);
	my ($v, $o);
	if ($e && $e->{statut} eq 'exclu') {
		$v = 'non';
		$o = "EXCLUE par Cantin : $e->{source}" . ($dev ? ' (allumée dans le DEV)' : ' (éteinte aussi dans le DEV)');
		push @exclues, $fonction;
	} elsif ($e && $e->{statut} eq 'outil') {
		if ($e->{valeur} eq 'non') {
			$v = 'non';
			$o = 'outil de test, coupé pour une raison technique' . ($dev ? ' (allumé dans le DEV)' : '') . " : $e->{source}";
		} else {
			$v = $dev ? 'oui' : 'non';
			$o = 'outil de test, suit le DEV : ' . ($dev ? dev_par($fonction) : 'éteint aussi dans le DEV') . " ; $e->{source}";
		}
		push @outils, $fonction;
	} elsif ($dev) {
		$v = 'oui';
		$o = 'DEV : ' . dev_par($fonction);
		if ($ancien{$fonction} eq 'non') {
			$o .= " ; ÉTAIT NON ($origine_ancienne{$fonction}) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas";
			push @etaient_non, $fonction;
		} else {
			$o .= " ; avant : $origine_ancienne{$fonction}";
		}
	} elsif ($e && $e->{valeur} eq 'oui' && $e->{source} =~ /Cantin/) {
		$v = 'oui';
		$o = "éteinte dans le DEV, allumée sur décision de Cantin ($e->{statut} : $e->{source})";
		push @hors_dev, $fonction;
	} else {
		$v = 'non';
		$o = 'éteinte aussi dans le DEV';
		if ($ancien{$fonction} eq 'oui') {
			$o .= " ; était oui ($origine_ancienne{$fonction}) : rien n'est inventé";
			push @etaient_oui, $fonction;
		} else {
			$o .= " ; avant : $origine_ancienne{$fonction}";
		}
	}
	$o =~ s/\n/ /g;
	$valeur{$fonction} = $v;
	$origine{$fonction} = $o;
	if ($v eq 'oui') { push @allumees, $fonction } else { push @eteintes, $fonction }
}

# --- décisions ouvertes : lignes « ouverte » du fichier d'exceptions (V0 = la valeur du profil) et lignes « * » ---
my @ouvertes;
for my $fonction (@ordre_exceptions) {
	my $e = $exception{$fonction};
	next unless $e->{statut} eq 'ouverte' && exists $drapeau{$fonction};
	my $texte = $e->{note};
	if ($e->{valeur} ne $valeur{$fonction}) {
		$texte .= $valeur{$fonction} eq 'oui'
			? " [règle du 10/12 : allumée, comme dans le DEV ; l'ancienne V0 « $e->{valeur} » ne suffit plus à l'éteindre : à exclure par Cantin s'il ne la veut pas]"
			: " [règle du 10/12 : éteinte, comme dans le DEV ; l'ancienne V0 était « $e->{valeur} »]";
	}
	push @ouvertes, { fonction => $fonction, v0 => $valeur{$fonction}, source => $e->{source}, note => $texte };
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
my $dev_allumees = grep { dev_allumee($_) } @bases;

my @o;
push @o, '--!strict';
push @o, "-- GÉNÉRÉ par tools/ironix/profil-lancement.pl : ne jamais le modifier à la main. Pour le changer : Config/Features,";
push @o, "-- $EXCEPTIONS (exclusions de Cantin, outils de test) ou le tableau";
push @o, "-- $TABLEAU, puis relancer le script.";
push @o, '--';
push @o, "-- Profil de fonctions « $PROFIL » (Cantin, 07/12) : la configuration prévue pour la sortie de la V1, jouable sur le";
push @o, '-- jeu DEV pour une séance de validation sans toucher au DEV habituel. Choix du profil et règles : Config/LaunchMode ;';
push @o, '-- logique : Shared/LaunchProfile (branchée dans Shared/LiveFeatures, avant toute lecture de Config/Features) ; rapport';
push @o, '-- de démarrage : LaunchProfileService (serveur) et LaunchProfileController (client), lignes « [V1Candidate] ».';
push @o, "-- Règle : « $REGLE ». Toute fonction allumée dans le DEV (X ou XDev à true dans";
push @o, '-- Config/Features) est dans On ; elle n\'est dans Off que si Cantin l\'a exclue explicitement (Excluded), si c\'est un outil';
push @o, '-- de test coupé pour une raison technique (Tools), ou si elle est éteinte aussi dans le DEV (sauf décision de Cantin';
push @o, '-- d\'allumer hors du DEV : BeyondDev). Les « non » d\'avant (tableau, Clément, V0 du chef) n\'éteignent plus : WasOff les';
push @o, '-- liste. Shared/LaunchProfile pose X = la valeur du profil et lit TOUTE variante XDev à false : la candidate lit les X.';
push @o, '';
push @o, 'local DeepFreeze = require(script.Parent.DeepFreeze)';
push @o, '';
push @o, 'export type Note = { Status: string, Source: string, Note: string }';
push @o, 'export type OpenDecision = { Switch: string, V0: string, Source: string, Text: string }';
push @o, 'export type Profile = { On: { string }, Off: { string } }';
push @o, 'export type Excluded = { Switch: string, Source: string, Note: string }';
push @o, 'export type Tool = { Switch: string, Value: string, Dev: boolean, Source: string, Note: string }';
push @o, 'export type WasOff = { Switch: string, Was: string }';
push @o, 'export type BeyondDev = { Switch: string, Source: string }';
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
push @o, "\t-- La règle du profil, dite telle quelle au démarrage.";
push @o, "\tRule = " . lua($REGLE) . ',';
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
push @o, "\t-- Exclusions explicites de Cantin (statut « exclu ») : seules à éteindre une fonction allumée dans le DEV.";
push @o, "\tExcluded = {";
push @o, "\t\t{ Switch = " . lua($_) . ', Source = ' . lua($exception{$_}{source}) . ', Note = ' . lua($exception{$_}{note}) . ' },' for @exclues;
push @o, "\t} :: { Excluded },";
push @o, "\t-- Outils de test (statut « outil ») : Value = la valeur du profil ; Dev = allumé dans le DEV. À exclure par Cantin s'il le veut.";
push @o, "\tTools = {";
push @o, "\t\t{ Switch = " . lua($_) . ', Value = ' . lua($valeur{$_}) . ', Dev = ' . (dev_allumee($_) ? 'true' : 'false') . ', Source = ' . lua($exception{$_}{source}) . ', Note = ' . lua($exception{$_}{note}) . ' },' for @outils;
push @o, "\t} :: { Tool },";
push @o, "\t-- Fonctions que l'ancienne règle éteignait (« non » du tableau, V0 du chef, absente du tableau) et que la règle du 10/12";
push @o, "\t-- allume, parce qu'elles sont allumées dans le DEV : à exclure par Cantin s'il ne les veut pas.";
push @o, "\tWasOff = {";
push @o, "\t\t{ Switch = " . lua($_) . ', Was = ' . lua($origine_ancienne{$_}) . ' },' for @etaient_non;
push @o, "\t} :: { WasOff },";
push @o, "\t-- Fonctions éteintes dans le DEV mais allumées dans le profil sur décision de Cantin (ligne « oui » des exceptions).";
push @o, "\tBeyondDev = {";
push @o, "\t\t{ Switch = " . lua($_) . ', Source = ' . lua($exception{$_}{source}) . ' },' for @hors_dev;
push @o, "\t} :: { BeyondDev },";
push @o, "\t-- Valeurs qui ne viennent pas de la seule règle : ajout, exception, condition, décision ouverte, exclusion, outil.";
push @o, "\tNotes = {";
for my $fonction (@ordre_exceptions) {
	my $e = $exception{$fonction};
	push @o, "\t\t$fonction = { Status = " . lua($e->{statut}) . ', Source = ' . lua($e->{source}) . ', Note = ' . lua($e->{note}) . ' },';
}
push @o, "\t} :: { [string]: Note },";
push @o, "\t-- Décisions ouvertes : V0 = la valeur du profil (Switch vide : décision sans interrupteur).";
push @o, "\tOpen = {";
push @o, "\t\t{ Switch = " . lua($_->{fonction}) . ', V0 = ' . lua($_->{v0}) . ', Source = ' . lua($_->{source}) . ', Text = ' . lua($_->{note}) . ' },' for @ouvertes;
push @o, "\t} :: { OpenDecision },";
push @o, "\t-- Lignes du tableau ou des exceptions sans interrupteur dans Config/Features, le jour de la génération.";
push @o, "\tNoSwitch = {" . join(', ', map { lua($_) } @sans_interrupteur) . '} :: { string },';
push @o, "\t-- Interrupteurs de Config/Features absents du tableau et des exceptions, le jour de la génération (rangés par la règle).";
push @o, "\tNotInTable = {" . join(', ', map { lua($_) } @hors_tableau) . '} :: { string },';
push @o, "\t-- Fonctions du tableau sans choix à faire (déjà allumées en PROD), rangées par la règle.";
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
push @o, "\t\tDevOn = $dev_allumees, -- fonctions allumées dans le DEV (X ou XDev) le jour de la génération";
push @o, "\t\tExcluded = " . scalar(@exclues) . ',';
push @o, "\t\tTools = " . scalar(@outils) . ',';
push @o, "\t\tWasOff = " . scalar(@etaient_non) . ',';
push @o, "\t\tBeyondDev = " . scalar(@hors_dev) . ',';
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
my $ancien_module = '';
if (open(my $f, '<:encoding(UTF-8)', "$racine/$MODULE")) {
	local $/;
	$ancien_module = <$f>;
	close $f;
}
my $a_jour = contenu($ancien_module) eq contenu($texte);
my $resume = sprintf('profil %s (%s) : %d allumées, %d éteintes, %d allumées dans le DEV, %d exclusions de Cantin, %d outils de test, %d « non » d\'avant allumés par la règle, %d hors DEV sur décision de Cantin, %d sans interrupteur, %d décisions ouvertes, empreinte %s',
	$PROFIL, $REGLE, scalar(@allumees), scalar(@eteintes), $dev_allumees, scalar(@exclues), scalar(@outils), scalar(@etaient_non), scalar(@hors_dev), scalar(@sans_interrupteur), scalar(@ouvertes), $empreinte);
if ($verifier) {
	print STDERR "$resume\n";
	print STDERR ($a_jour ? "$MODULE est à jour\n" : "$MODULE n'est PLUS à jour : relancer perl tools/ironix/profil-lancement.pl\n");
	exit($a_jour ? 0 : 1);
}
# Rapport : ce que la règle du 10/12 change, pour que Cantin dise ce qu'il exclut.
my @rapport;
push @rapport, "« non » d'avant allumés par la règle du 10/12 (" . scalar(@etaient_non) . ") : à exclure par Cantin s'il ne les veut pas (statut « exclu »)";
push @rapport, "  - $_ : était non selon $origine_ancienne{$_}" for @etaient_non;
push @rapport, 'outils de test (' . scalar(@outils) . ') : à exclure par Cantin s\'il le veut';
push @rapport, "  - $_ = $valeur{$_} : $origine{$_}" for @outils;
push @rapport, 'exclusions de Cantin (' . scalar(@exclues) . ')' . (@exclues ? '' : ' : aucune');
push @rapport, "  - $_ : $exception{$_}{source}" for @exclues;
push @rapport, 'allumées hors du DEV sur décision de Cantin (' . scalar(@hors_dev) . ')' . (@hors_dev ? '' : ' : aucune');
push @rapport, "  - $_ : $exception{$_}{source}" for @hors_dev;
if (@etaient_oui) {
	push @rapport, '« oui » d\'avant éteints parce qu\'éteints aussi dans le DEV (' . scalar(@etaient_oui) . ')';
	push @rapport, "  - $_ : $origine_ancienne{$_}" for @etaient_oui;
}
my $liste = join("\n", @rapport) . "\n";
if ($sortie eq '-') {
	binmode(STDOUT, ':raw:encoding(UTF-8)');
	print $texte;
	print STDERR "$resume\n$liste";
} elsif ($a_jour && $sortie eq "$racine/$MODULE") {
	print STDERR "$resume\n$MODULE déjà à jour : pas réécrit\n$liste";
} else {
	open(my $f, '>:raw:encoding(UTF-8)', $sortie) or die "$sortie : $!\n";
	print $f $texte;
	close $f;
	print STDERR "$resume\n$sortie écrit\n$liste";
}
