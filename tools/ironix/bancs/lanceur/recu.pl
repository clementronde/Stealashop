#!/usr/bin/perl
# Outillage des bancs (28/11) : reçu d'un scénario, d'après son journal brut et sa trace (bancs.sh l'écrit dans un
# fichier temporaire puis le renomme : un reçu présent est toujours complet).
#   perl recu.pl <dossier du lancement> <clé> <id> <script> <argument> <code de sortie> <début s> <fin s> <dossier du lanceur>
# Verdicts :
#   ERREUR_LANCEUR : la préparation du banc a échoué : script introuvable ou illisible (code 127, « Can't open perl
#                    script »), correctif arrêté (code non nul), message du lanceur « pas appliqué » / « introuvable ».
#                    Motif = la ligne d'erreur. Les comptes du banc ne sont pas retenus. Un correctif sans effet n'est
#                    qu'une « info ».
#   ECHEC_JEU      : une assertion du banc est fausse (règle du lanceur a291 : toutes les lignes de comptes, scénario
#                    arrêté avant la fin = échec, pas de résumé = échec, délai dépassé = échec, code de sortie non
#                    nul = échec même avec des comptes sans échec).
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
my %meta = map { /^([^:]+):\s?(.*)$/ ? ($1 => $2) : () } lit("$run/meta.txt");
# Chemin réellement suivi : scripts .sh lancés par bash (trace des cales), sans le jeton.
my (@chemin, %cv, $tScript);
for (@tr) {
	my @c = split /\t/;
	next unless $c[0] eq 'script';
	$tScript //= $c[1];
	next if $c[2] =~ m{/r1-outils/jeton\.sh$};
	push @chemin, rel($c[2]) unless $cv{ $c[2] }++;
}
# Correctifs vus : par fichier de correctif, cibles et nombre de fichiers changés (info seulement).
my (%corr, @ordreCorr, @leTrace, @leJournal);
for (@tr) {
	my @c = split /\t/;
	next unless $c[0] eq 'correctif';
	my (undef, $t, $outil, $f, $cible, $chg, $code) = @c;
	push @ordreCorr, $f unless $corr{$f};
	$corr{$f}{n}++;
	$corr{$f}{chg}++ if $chg eq '1';
	$corr{$f}{tete}++ if $chg eq '2';
	push @{ $corr{$f}{sans} }, base($cible) . ($chg eq '2' ? ' (en-tête seul)' : '') unless $chg eq '1';
	if ($code ne '0') { push @leTrace, "correctif " . rel($f) . " arrêté (code $code) sur " . base($cible); }
}
# ERREUR_LANCEUR = le correctif ou la préparation ÉCHOUE (code non nul, script introuvable ou illisible, message du
# lanceur « pas appliqué », « motif … introuvable »). Un correctif qui tourne sans erreur et ne change rien n'est PAS une
# erreur (ex. a262-banc/patch.pl pour a126 : ni lecture de Tier ni patches/a126.pl, rien à faire ; il s'arrête de
# lui-même quand un motif requis manque) : c'est noté en « info ».
for (@out) {
	if (/^ÉCHEC \S+ : .*(correctif|pas appliqué|introuvable|illisible)/ || /patch\.pl : .*(introuvable|illisible)/
		|| /Can't open perl script/ || /: cd: null directory/ || /\.(sh|pl|sed): No such file or directory/) {
		(my $l = $_) =~ s/^\s+//; push @leJournal, substr($l, 0, 300);
	}
}
push @leJournal, "script de l'entrée introuvable : " . rel($script) if !-f $script;
push @leJournal, "commande introuvable (code 127)" if $rc eq '127' && -f $script;
# Motif = les lignes d'erreur du journal ; à défaut, les codes non nuls relevés par les cales.
my %u; my @le = grep { !$u{$_}++ } (@leJournal ? @leJournal : @leTrace);
my @comptes = grep { /vérification\(s\)|réussi\(s\)/ } @out;
# Autres formats de résumé (chef code, 28/11), ramenés à « N vérification(s), M échec(s) » :
#   « a539 : 9 OK, 0 KO »  (OK + KO vérifications, KO échecs) ;
#   « a540-banc OK »       (dernière ligne du journal, code 0, aucune ligne « KO … » : succès sans nombre, 0 vérification).
# Sans ligne de comptes reconnue, toujours pas un succès.
my $sansNombre;
for (@out) {
	push @comptes, "$1 : " . ($2 + $3) . " vérification(s), $3 échec(s) (résumé « $2 OK, $3 KO »)" if /^\s*(\S.*?) : (\d+) OK, (\d+) KO\s*$/;
}
my ($derniere) = grep { /\S/ } reverse @out;
if (defined $derniere && $derniere =~ /^(\S+) OK\s*$/ && $rc eq '0' && !grep { /^\s*KO\b/ } @out) {
	$sansNombre = $1;
	push @comptes, "$1 : 0 vérification(s), 0 échec(s) (résumé « $1 OK » sans nombre)";
}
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
} elsif ($rc ne '0') {
	# chef code (28/11) : un code de sortie non nul n'est jamais un succès, même avec des comptes sans échec (ex. a31 :
	# erreur Luau après son résumé).
	my ($err) = grep { /^\S+\.luau:\d+: / || /^stacktrace:/ } @out;
	$verdict = 'ECHEC_JEU';
	$motif = "code de sortie $rc malgré des comptes sans échec ; $resumeComptes" . (defined $err ? " ; " . substr($err, 0, 200) : '');
} else {
	$verdict = 'SUCCES';
	$motif = defined $sansNombre ? "résumé sans nombre (« $sansNombre OK »)"
		: $tv == 0 ? '0 vérification' . ((grep { /SAUTÉ/ } @out) ? ' (banc SAUTÉ)' : (grep { /remplacé par le banc/ } @out) ? ' (banc remplacé)' : '') : '';
}
my @infos;
for my $f (@ordreCorr) {
	next if $glob{$f};
	if (@{ $corr{$f}{sans} || [] }) { push @infos, "correctif " . rel($f) . " sans substitution (pas une erreur) sur " . join(', ', @{ $corr{$f}{sans} }); }
}
my $fmt = sub { my @t = localtime(shift); sprintf('%04d-%02d-%02d %02d:%02d:%02d', $t[5] + 1900, $t[4] + 1, @t[3, 2, 1, 0]); };
print "id: $id\n";
print "cle: $cle\n";
print "commit: " . ($meta{commit} // "?") . "\n";
print "arbre_src: " . ($meta{arbre_src} // "?") . "\n";
print "src_modifie: $meta{src_modifie}\n" if $meta{src_modifie};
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
