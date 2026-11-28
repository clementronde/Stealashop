#!/usr/bin/perl
# Outillage des bancs (28/11) : reçu d'un scénario, d'après son journal brut et sa trace (bancs.sh l'écrit dans un
# fichier temporaire puis le renomme : un reçu présent est toujours complet).
#   perl recu.pl <dossier du lancement> <clé> <id> <script> <argument> <code de sortie> <début s> <fin s> <dossier du lanceur>
# Verdicts :
#   ERREUR_LANCEUR : la préparation du banc a raté : script introuvable (code 127), correctif qui s'arrête ou qui
#                    annonce « pas appliqué » / « introuvable », ou correctif (.pl, .sed d'un banc) qui n'a rien substitué
#                    dans aucun des fichiers qu'il a reçus (sa cible n'existe plus). Les comptes du banc ne sont pas
#                    retenus ; les assertions ont pu tourner (les cales observent, elles n'arrêtent pas le banc).
#   ECHEC_JEU      : une assertion du banc est fausse (règle du lanceur a291 : toutes les lignes de comptes, scénario
#                    arrêté avant la fin = échec, pas de résumé = échec, délai dépassé = échec).
#   SUCCES         : sinon (un banc « SAUTÉ » ou à 0 vérification est un SUCCES signalé comme tel dans le motif).
# INCOMPLET n'est jamais écrit dans un reçu : c'est l'absence de reçu (voir resume.pl).
use strict;
use warnings;
my ($run, $cle, $id, $script, $arg, $rc, $t0, $t1, $H) = @ARGV;
sub rel { my $p = shift; $p =~ s/(^|\+)\Q$H\E\//$1/g; return $p; }
sub base { my $p = shift; $p =~ s{.*[/\\]}{}; return $p; }
sub lit { my $f = shift; my $h; open($h, '<', $f) or return (); my @r = map { s/\r?\n\z//r } <$h>; close $h; return @r; }
my $log = "$run/journaux/$cle.log";
my $trace = "$run/journaux/$cle.trace";
my @out = lit($log);
my @tr = lit($trace);
my %glob = map { (split /\t/)[1] => 1 } lit("$run/globaux.tsv");
# Chemin réellement suivi : scripts .sh lancés par bash (trace des cales), sans le jeton.
my (@chemin, %cv, $tScript);
for (@tr) {
	my @c = split /\t/;
	next unless $c[0] eq 'script';
	$tScript //= $c[1];
	next if $c[2] =~ m{/r1-outils/jeton\.sh$};
	push @chemin, rel($c[2]) unless $cv{ $c[2] }++;
}
# Correctifs vus : par fichier de correctif, cibles et nombre de fichiers changés.
my (%corr, @ordreCorr, @le);
for (@tr) {
	my @c = split /\t/;
	next unless $c[0] eq 'correctif';
	my (undef, $t, $outil, $f, $cible, $chg, $code) = @c;
	push @ordreCorr, $f unless $corr{$f};
	$corr{$f}{n}++;
	$corr{$f}{chg}++ if $chg eq '1';
	$corr{$f}{tete}++ if $chg eq '2';
	push @{ $corr{$f}{sans} }, base($cible) . ($chg eq '2' ? ' (en-tête seul)' : '') unless $chg eq '1';
	push @{ $corr{$f}{cibles} }, base($cible);
	if ($code ne '0') { push @le, "correctif " . rel($f) . " arrêté (code $code) sur " . base($cible); }
}
# Règle de cette livraison : un correctif propre au banc (pas un global du lanceur) qui ne substitue rien dans AUCUN des
# fichiers qu'il reçoit n'a plus de cible. « Rien » = fichier inchangé, ou seulement du texte ajouté en tête (le fichier
# d'avant intact à la fin : par exemple a262-banc/patch.pl qui pose son prélude même sans aucune lecture de Tier).
# Un correctif sans effet sur une partie seulement des fichiers est noté en « info » (il peut ne viser qu'un scénario).
for my $f (@ordreCorr) {
	next if $glob{$f} || $f !~ /\.(pl|sed)$/;
	if (!$corr{$f}{chg}) {
		my %u; my @c = grep { !$u{$_}++ } @{ $corr{$f}{cibles} };
		my $quoi = $corr{$f}{tete} ? "seulement son en-tête ajouté, aucune substitution" : "aucun changement";
		push @le, "préparation impossible pour $id (" . join(', ', @c) . ") : correctif " . rel($f) . " sans cible ($quoi dans ses $corr{$f}{n} fichier(s)) : substitution requise absente";
	}
}
for (@out) {
	if (/^ÉCHEC \S+ : .*(correctif|pas appliqué|introuvable|illisible)/ || /patch\.pl : .*(introuvable|illisible)/ || /\.sh: No such file or directory/) {
		(my $l = $_) =~ s/^\s+//; push @le, "journal : " . substr($l, 0, 300);
	}
}
push @le, "script de l'entrée introuvable : " . rel($script) if !-f $script;
push @le, "commande introuvable (code 127)" if $rc eq '127' && -f $script;
my %u; @le = grep { !$u{$_}++ } @le;
my @comptes = grep { /vérification\(s\)|réussi\(s\)/ } @out;
my @enfants = grep { /^\s*\S.*? : \d+ (contrôles|vérification\(s\)|réussi\(s\))/ && !/^banc / } @out;
my $tv = 0;
for (@comptes) { $tv += $1 while /(\d+) (?:vérification|réussi)\(s\)/g; }
my $resumeComptes = join(' ', @comptes); $resumeComptes = substr($resumeComptes, 0, 300);
my ($verdict, $motif);
if (@le) {
	$verdict = 'ERREUR_LANCEUR';
	$motif = join(' ; ', @le);
	$motif .= " ; comptes du banc non retenus" . (@comptes ? " ($resumeComptes)" : " (aucun)");
} elsif ($rc eq '124' || $rc eq '137') {
	$verdict = 'ECHEC_JEU'; $motif = "délai dépassé (code $rc, timeout du lanceur) ; " . (@comptes ? $resumeComptes : 'pas de résumé');
} elsif (!@comptes) {
	$verdict = 'ECHEC_JEU'; $motif = "pas de résumé (aucune ligne de comptes, code $rc)";
} elsif (grep { /[1-9][0-9]* échec/ } @comptes) {
	$verdict = 'ECHEC_JEU';
	my @f = grep { /ÉCHEC|ERREUR/ } @out;
	$motif = "assertion fausse : $resumeComptes" . (@f ? " ; " . join(' | ', map { substr(s/^\s+//r, 0, 160) } @f[0 .. ($#f < 2 ? $#f : 2)]) : '');
} elsif (grep { /arrêtée? avant la fin/ } @out) {
	$verdict = 'ECHEC_JEU'; $motif = "scénario arrêté avant la fin (erreur Luau) ; $resumeComptes";
} else {
	$verdict = 'SUCCES';
	$motif = $tv == 0 ? '0 vérification' . ((grep { /SAUTÉ/ } @out) ? ' (banc SAUTÉ)' : '') : '';
}
my @infos;
for my $f (@ordreCorr) {
	next if $glob{$f};
	if ($corr{$f}{chg} && @{ $corr{$f}{sans} || [] }) { push @infos, "correctif " . rel($f) . " sans effet sur " . join(', ', @{ $corr{$f}{sans} }); }
}
my $fmt = sub { my @t = localtime(shift); sprintf('%04d-%02d-%02d %02d:%02d:%02d', $t[5] + 1900, $t[4] + 1, @t[3, 2, 1, 0]); };
print "id: $id\n";
print "cle: $cle\n";
print "verdict: $verdict\n";
print "motif: $motif\n";
print "duree_s: " . ($t1 - $t0) . "\n";
print "attente_jeton_s: " . (defined $tScript ? ($tScript - $t0) : '?') . "\n";
print "code_sortie: $rc\n";
print "debut: " . $fmt->($t0) . "\n";
print "fin: " . $fmt->($t1) . "\n";
print "script: " . rel($script) . "\n";
print "argument: $arg\n";
print "journal: journaux/$cle.log\n";
print "trace: journaux/$cle.trace\n";
print "verifications: $tv\n";
print "chemin_suivi: " . join(' > ', @chemin) . "\n";
print "correctifs: " . join(' ; ', map { rel($_) . ($glob{$_} ? ' (global)' : '') . " substitution " . ($corr{$_}{chg} // 0) . "/$corr{$_}{n}" . ($corr{$_}{tete} ? ", en-tête seul $corr{$_}{tete}" : "") } @ordreCorr) . "\n";
print "info: $_\n" for @infos;
print "compte: $_\n" for @comptes;
print "enfant: " . s/^\s+//r . "\n" for @enfants;
print "fin_du_recu: oui\n";
