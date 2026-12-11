#!/usr/bin/env perl
# Branche de sortie « V1 candidate » (Cantin, 10/12 au soir : « tu refais la branche de sortie pour qu'elle allume
# exactement ce que montre la V1 candidate, comme ça on reste good. »).
#
# RECETTE : refaire la branche sortie/v1-candidate sur le main du jour (une commande par ligne, depuis un worktree à soi ;
# jamais dans C:\StealAShop lui-même si quelqu'un y travaille) :
#   git fetch
#   git branch -f sortie/v1-candidate-avant sortie/v1-candidate   (garde la précédente, pour y reprendre le générateur)
#   git checkout -B sortie/v1-candidate origin/main          (la branche se refait sur main, elle ne se met pas à jour)
#   git checkout sortie/v1-candidate-avant -- tools/ironix/sortie-depuis-candidate.pl   (seulement s'il n'est pas encore
#            sur main ; le banc sortiecand est hors du dépôt, dans le dossier des bancs : rien à reprendre)
#   perl tools/ironix/sortie-depuis-candidate.pl              applique le profil à Config/Features, écrit le relevé
#   perl tools/ironix/sortie-depuis-candidate.pl --verifier   doit dire « conforme »
#   git add src/shared/Config/Features.luau tools/ironix/sortie-depuis-candidate.pl tools/ironix/sortie-v1-candidate.changements.tsv
#   git commit -m "Code : sortie V1 candidate refaite sur main <commit>, …"
#   bash <dossier des bancs>/sortiecand-banc/run.sh <racine>  banc sortiecand vert, puis la suite complète (suite.sh lancer)
# Si le générateur refuse (« LaunchProfile n'est pas à jour ») : sur main, relancer d'abord
# perl tools/ironix/profil-lancement.pl et commiter le module (c'est le chef code qui le fait à la fusion).
#
# Ce qu'il fait (rien d'autre dans src) : à partir du profil V1Candidate du dépôt (src/shared/Config/LaunchProfile.luau,
# généré par tools/ironix/profil-lancement.pl, règle « DEV moins les exclusions de Cantin »), il écrit dans
# src/shared/Config/Features.luau :
#   - X = true  pour chaque fonction de Profiles.V1Candidate.On (RobuxShop et Luck3OnHold compris : le profil les range
#               dans On, liste BeyondDev, allumées hors du DEV par décision de Cantin du 07/12) ;
#   - X = false pour chaque fonction de Profiles.V1Candidate.Off ;
#   - sauf les outils de test que le profil coupe pour une raison technique (liste Tools, Value = "non") : ils prennent
#     leur valeur normale de PROD, écrite ci-dessous (%PROD_OUTIL) ; aujourd'hui la seule soupape V1CandidatePurchases =
#     true (achats permis ; Config/ProductIds ne coupe jamais les achats en PROD). Un nouvel outil coupé sans valeur PROD
#     connue ici : refus (rien n'est inventé).
# Les variantes XDev ne changent pas ; les commentaires des lignes restent ; fins de ligne CRLF gardées.
# En PROD, le profil ne se charge jamais (Config/LaunchMode.Games) : ce sont les X du fichier qui comptent (les XDev ne
# valent que dans les jeux DEV, TEST et LAB). Après ce script, un serveur PROD a donc les mêmes fonctions en vigueur
# qu'une séance V1 candidate du DEV, la soupape mise à part (preuve : banc sortiecand).
#
# Il écrit aussi tools/ironix/sortie-v1-candidate.changements.tsv : chaque ligne de Config/Features changée, avec sa
# valeur d'avant (main) et d'après. Les bancs qui supposent la PROD de main (sortie-lot1-banc/coupe.sh) le lisent pour
# rejouer l'état d'avant ; c'est aussi la liste à relire dans le diff.
#
# Usage, depuis la racine du dépôt (perl de Git Bash) :
#   perl tools/ironix/sortie-depuis-candidate.pl              applique (refuse si LaunchProfile n'est pas à jour, ou si
#                                                             le relevé existe déjà : branche déjà faite, refaire depuis main)
#   perl tools/ironix/sortie-depuis-candidate.pl --verifier   n'écrit rien ; sortie 1 si Config/Features ne correspond pas
#                                                             exactement au profil (chaque fonction en trop ou en moins nommée)
#   perl tools/ironix/sortie-depuis-candidate.pl --racine D   autre racine de dépôt (worktree, banc)
# « LaunchProfile à jour » : perl tools/ironix/profil-lancement.pl --verifier (exit 0). Sur une branche déjà appliquée,
# ce contrôle strict ne peut plus passer (le module dit « DEV : XDev = true » là où le fichier a maintenant X = true :
# seuls les commentaires changent) ; --verifier y accepte alors le contrôle de fond : le module régénéré depuis l'arbre
# de la branche a la même empreinte et les mêmes listes On et Off que le module du dépôt.
use strict;
use warnings;
use File::Temp qw(tempfile);

my ($racine, $verifier) = ('.', 0);
while (@ARGV) {
	my $a = shift @ARGV;
	if ($a eq '--verifier') { $verifier = 1 }
	elsif ($a eq '--racine') { $racine = shift @ARGV // die "--racine sans dossier\n" }
	else { die "argument inconnu : $a\n" }
}
$racine =~ s{/src/?$}{};
my $FEATURES = "$racine/src/shared/Config/Features.luau";
my $MODULE = "$racine/src/shared/Config/LaunchProfile.luau";
my $GENERATEUR = "$racine/tools/ironix/profil-lancement.pl";
my $RELEVE = "$racine/tools/ironix/sortie-v1-candidate.changements.tsv";
my $PROFIL = 'V1Candidate';
# Valeur normale de PROD des outils que le profil coupe pour une raison technique (liste Tools, Value = "non").
my %PROD_OUTIL = (
	# Soupape de séance (chef code et Cantin 07/12, Config/ProductIds) : true = achats permis, la valeur du fichier de
	# toujours ; en PROD, ProductIds ne coupe jamais les achats quelle que soit sa valeur.
	V1CandidatePurchases => 'false', # Cantin 11/12 : achats coupés dans le DEV publié (« dans le dev publié, on s'en fout, tu peux couper ») ; Studio garde ses achats de test, la PROD n'est jamais coupée (ProductIds.purchasesCut)
);

sub lire {
	my ($p) = @_;
	open(my $f, '<:raw', $p) or die "$p illisible : $!\n";
	local $/;
	my $t = <$f>;
	close $f;
	return $t;
}

# --- profil du module généré ---
sub profil {
	my ($texte) = @_;
	$texte =~ s/\r//g;
	my ($bloc) = $texte =~ /\n\t\t$PROFIL = \{(.*?)\n\t\t\},\n\t\} ::/s or die "profil $PROFIL introuvable dans le module\n";
	my ($on) = $bloc =~ /\n\t\t\tOn = \{\n(.*?)\n\t\t\t\},/s or die "liste On introuvable\n";
	my ($off) = $bloc =~ /\n\t\t\tOff = \{\n(.*?)\n\t\t\t\},/s or die "liste Off introuvable\n";
	my (@on, @off);
	push @on, $1 while $on =~ /^\t\t\t\t"([A-Za-z0-9_]+)",/mg;
	push @off, $1 while $off =~ /^\t\t\t\t"([A-Za-z0-9_]+)",/mg;
	my ($empreinte) = $texte =~ /^\tFingerprint = "([0-9a-f]{8})",/m or die "empreinte introuvable\n";
	my ($outils) = $texte =~ /\n\tTools = \{\n(.*?)\n\t\} :: \{ Tool \},/s;
	my %outil;
	if (defined $outils) {
		$outil{$1} = $2 while $outils =~ /^\t\t\{ Switch = "([A-Za-z0-9_]+)", Value = "([^"]*)",/mg;
	}
	return { on => \@on, off => \@off, empreinte => $empreinte, outils => \%outil };
}

# FNV-1a 32 bits (même calcul que profil-lancement.pl et Shared/LaunchProfile.Fingerprint).
sub fnv {
	my ($texte) = @_;
	my $h = 2166136261;
	for my $o (unpack('C*', $texte)) {
		$h ^= $o;
		$h = ($h * 16777619) & 0xFFFFFFFF;
	}
	return sprintf('%08x', $h);
}

# --- 1. LaunchProfile à jour ---
my $module_texte = lire($MODULE);
my $p = profil($module_texte);
die "profil vide\n" unless @{ $p->{on} } && @{ $p->{off} };
my $strict = system('perl', $GENERATEUR, '--racine', $racine, '--verifier') == 0;
my $releve_existe = -e $RELEVE;
if (!$strict) {
	die "LaunchProfile n'est pas à jour (perl tools/ironix/profil-lancement.pl --verifier) : le régénérer sur main d'abord ; refus\n"
		unless $verifier && $releve_existe;
	# Branche déjà appliquée : contrôle de fond (empreinte et listes du module régénéré depuis cet arbre).
	my ($fh, $tmp) = tempfile();
	close $fh;
	system(qq{perl "$GENERATEUR" --racine "$racine" --sortie "$tmp" 2>/dev/null}) == 0 or die "profil-lancement.pl a échoué ; refus\n";
	my $r = profil(lire($tmp));
	unlink $tmp;
	my $meme = $r->{empreinte} eq $p->{empreinte}
		&& join(',', @{ $r->{on} }) eq join(',', @{ $p->{on} })
		&& join(',', @{ $p->{off} }) eq join(',', @{ $r->{off} });
	die "LaunchProfile n'est pas à jour, même sur le fond (régénéré depuis cet arbre : empreinte $r->{empreinte}, module $p->{empreinte}) : refaire la branche depuis main ; refus\n" unless $meme;
	print STDERR "LaunchProfile : contrôle strict impossible sur une branche appliquée (commentaires « DEV : … ») ; régénéré depuis cet arbre : même empreinte $p->{empreinte}, mêmes listes On et Off : à jour sur le fond\n";
}

# --- 2. valeurs voulues en PROD ---
my $features = lire($FEATURES);
my %fichier;
$fichier{$1} = $2 while $features =~ /^\t([A-Za-z0-9_]+) = (true|false),/mg;
die "$FEATURES : aucun interrupteur lu\n" unless %fichier;
my (%voulu, @gardes);
for my $x (@{ $p->{on} }) { $voulu{$x} = 'true' }
for my $x (@{ $p->{off} }) {
	my $o = $p->{outils}{$x};
	if (defined $o && $o eq 'non') {
		die "outil $x coupé dans le profil sans valeur PROD connue dans ce script (%PROD_OUTIL) : à décider ; refus\n" unless exists $PROD_OUTIL{$x};
		$voulu{$x} = $PROD_OUTIL{$x};
		push @gardes, $x;
	} else {
		$voulu{$x} = 'false';
	}
}
my @manque = grep { !exists $fichier{$_} } sort keys %voulu;
die "fonction(s) du profil sans interrupteur dans Config/Features : @manque ; refus\n" if @manque;
# Chaque fonction de Features (une paire X / XDev = une fonction) doit être rangée par le profil.
my @hors = grep { !exists $voulu{$_} && !(/^(.+)Dev$/ && exists $fichier{$1}) } sort keys %fichier;
die "interrupteur(s) de Config/Features absent(s) du profil : @hors ; relancer profil-lancement.pl ; refus\n" if @hors;

my $allumees = grep { $voulu{$_} eq 'true' } keys %voulu;
my $canon = "$PROFIL\n" . join('', map { "$_=1\n" } sort @{ $p->{on} }) . join('', map { "$_=0\n" } sort @{ $p->{off} });
my $empreinte = fnv($canon);
die "empreinte recalculée $empreinte, module $p->{empreinte} : module retouché à la main ? refus\n" unless $empreinte eq $p->{empreinte};
my $resume = sprintf('profil %s (empreinte %s) : %d fonctions allumées en PROD, dont %d du profil (On)%s ; %d éteintes',
	$PROFIL, $empreinte, $allumees, scalar(@{ $p->{on} }),
	(@gardes ? ' et ' . join(', ', map { "$_ = $voulu{$_} (outil coupé dans le profil, valeur PROD)" } @gardes) : ''),
	scalar(keys %voulu) - $allumees);

# --- 3. --verifier ---
if ($verifier) {
	my (@en_trop, @en_moins);
	for my $x (sort keys %voulu) {
		next if $fichier{$x} eq $voulu{$x};
		if ($fichier{$x} eq 'true') { push @en_trop, $x } else { push @en_moins, $x }
	}
	print STDERR "$resume\n";
	if (@en_trop || @en_moins) {
		print STDERR "Config/Features NE correspond PAS au profil :\n";
		print STDERR "  allumée(s) en trop (X = true, le profil veut false) : $_\n" for @en_trop;
		print STDERR "  allumée(s) en moins (X = false, le profil veut true) : $_\n" for @en_moins;
		print STDERR scalar(@en_trop) . " en trop, " . scalar(@en_moins) . " en moins\n";
		exit 1;
	}
	print STDERR "Config/Features conforme au profil : chaque X vaut sa valeur du profil (outils coupés : valeur PROD)\n";
	exit 0;
}

# --- 4. application ---
die "$RELEVE existe déjà : branche déjà appliquée ; la refaire depuis origin/main (recette en tête), ou --verifier ; refus\n" if $releve_existe;
my @changes;
for my $x (sort keys %voulu) {
	next if $fichier{$x} eq $voulu{$x};
	my $v = $voulu{$x};
	my $n = ($features =~ s/^(\t\Q$x\E = )(?:true|false)(,)/$1$v$2/mg);
	die "$x : $n ligne(s) remplacée(s), 1 attendue ; refus\n" unless $n == 1;
	push @changes, [$x, $fichier{$x}, $v];
}
open(my $f, '>:raw', $FEATURES) or die "$FEATURES : $!\n";
print $f $features;
close $f;
my $base = `git -C "$racine" rev-parse --short=8 HEAD 2>/dev/null` // '';
chomp $base;
open(my $r, '>:raw', $RELEVE) or die "$RELEVE : $!\n";
print $r "# Écrit par tools/ironix/sortie-depuis-candidate.pl (ne pas modifier à la main) : lignes X de src/shared/Config/Features.luau\n";
print $r "# changées par la sortie V1 candidate, sur main $base (profil $PROFIL, empreinte $empreinte).\n";
print $r "# Colonnes (tabulation) : interrupteur, valeur sur main, valeur sur la branche de sortie. Lu par sortie-lot1-banc/coupe.sh.\n";
print $r "$_->[0]\t$_->[1]\t$_->[2]\n" for @changes;
close $r;
my $vers_true = grep { $_->[2] eq 'true' } @changes;
print STDERR "$resume\n";
printf STDERR "Config/Features : %d ligne(s) changée(s) (%d false → true, %d true → false), relevé : %s\n", scalar(@changes), $vers_true, scalar(@changes) - $vers_true, $RELEVE;
print STDERR "  true → false : $_->[0]\n" for grep { $_->[2] eq 'false' } @changes;
