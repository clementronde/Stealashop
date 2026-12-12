#!/usr/bin/perl
# Outillage des bancs (28/11) : reçu d'un scénario, d'après son journal brut et sa trace (bancs.sh l'écrit dans un
# fichier temporaire puis le renomme : un reçu présent est toujours complet).
#   perl recu.pl <dossier du lancement> <clé> <id> <script> <argument> <code de sortie> <début s> <fin s> <dossier du lanceur>
# Verdicts (13/12 : un reçu n'est SUCCES que si le banc a vraiment vérifié quelque chose) :
#   ERREUR_INFRA : l'outillage casse, pas le banc : script de l'entrée introuvable, commande introuvable (code 126/127,
#                  luau.exe absent), fork raté sous charge (« cd: null directory », perl "/x.pl" sans dossier).
#   ERREUR_BANC  : le banc lui-même casse : correctif arrêté ou « pas appliqué » / « introuvable », fichier du banc
#                  absent (.sh, .pl, .sed, .luau), require manquant, erreur Luau de mise en place (« introuvable »,
#                  « absent », « membre inconnu »…).
#                  Les comptes du banc ne sont pas retenus. Un correctif sans effet n'est qu'une « info ».
#   DELAI        : délai dépassé (code 124 ou 137, timeout du lanceur) : jamais un échec du jeu, à relancer au calme.
#   ECHEC_JEU    : une assertion du banc est fausse (une ligne de comptes à N échec(s), une ligne « ÉCHEC » non comptée),
#                  une erreur Luau dans le code du jeu ou non attribuée, ou un code de sortie non nul malgré des comptes
#                  sans échec.
#   INCOMPLET    : le banc s'arrête avant la fin (« arrêté avant la fin » sans erreur lue), sans ligne de comptes, ou fait
#                  0 vérification sans dire pourquoi. (Côté résumé, un scénario sans reçu est aussi INCOMPLET.)
#   DESACTIVE    : 0 vérification, volontairement : le banc dit « SAUTÉ » ou « remplacé », avec sa raison (dans le motif).
#   SUCCES       : au moins une vérification réelle, aucun échec, code 0 (« X OK » sans nombre compte pour 1).
# Anciens reçus : ERREUR_LANCEUR (avant le 13/12) = ERREUR_INFRA ou ERREUR_BANC ; ECHEC_JEU « délai dépassé » = DELAI.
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
my (%corr, @ordreCorr, @leTrace);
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
# Erreurs lues dans le journal (13/12) : de l'outillage (ERREUR_INFRA) ou du banc lui-même (ERREUR_BANC). Un correctif qui
# tourne sans erreur et ne change rien n'est PAS une erreur (ex. a262-banc/patch.pl pour a126 : ni lecture de Tier ni
# patches/a126.pl, rien à faire ; il s'arrête de lui-même quand un motif requis manque) : c'est noté en « info ».
my (@infra, @banc);
for (@out) {
	(my $l = $_) =~ s/^\s+//; $l = substr($l, 0, 300);
	if (/: cd: null directory/ || /Can't open perl script "\/[^\/"]*"/ || /: command not found/ || /luau\.exe: No such file/) { push @infra, $l; }
	elsif (/^ÉCHEC \S+ : .*(correctif|pas appliqué|introuvable|illisible)/ || /patch\.pl : .*(introuvable|illisible)/
		|| /Can't open perl script/ || /\.(sh|pl|sed|luau): No such file or directory/) { push @banc, $l; }
}
push @infra, "script de l'entrée introuvable : " . rel($script) if !-f $script;
push @infra, "commande introuvable (code $rc)" if ($rc eq '127' || $rc eq '126') && -f $script && !@infra;
@banc = @leTrace unless @banc; # à défaut de ligne du journal, les correctifs arrêtés (code non nul) relevés par les cales
my %u; @infra = grep { !$u{$_}++ } @infra; @banc = grep { !$u{$_}++ } @banc;
# Erreurs Luau non rattrapées : la ligne qui précède « stacktrace: ». Dans un module de src = le jeu ; require manquant ou
# mise en place du banc (faux Roblox, motif de correctif) = le banc ; sinon non attribuée (comptée contre le jeu).
my (@luaJeu, @luaBanc, @luaAutre);
for my $i (1 .. $#out) {
	next unless $out[$i] =~ /^stacktrace:/ && $out[$i - 1] =~ /\S/ && $out[$i - 1] !~ /^stacktrace:/;
	my $m = substr($out[$i - 1] =~ s/^\s+//r, 0, 240);
	if ($m =~ /Error requiring module|could not resolve|Unknown require|module not found/i) { push @luaBanc, "require manquant : $m"; }
	elsif ($m =~ /\[string "(?:src\/)?(?:server|client|shared|first)\/[^"]+"\]:\d+:/ || $m =~ /(?:^|[\s:])src\/\S+\.luau:\d+:/) { push @luaJeu, $m; }
	elsif ($m =~ /introuvable|absente?s?\b|remplacement|membre inconnu|motif|\bsans \S+$/) { push @luaBanc, $m; }
	else { push @luaAutre, $m; }
}
# Lignes « ÉCHEC … » d'une assertion (pas celles du lanceur sur un correctif) : elles doivent se retrouver dans les comptes.
my @echecs = grep { /^\s*ÉCHEC\b/ && !/^ÉCHEC \S+ : .*(correctif|pas appliqué|introuvable|illisible)/ } @out;
my @comptes = grep { /vérification\(s\)|réussi\(s\)/ } @out;
# Autres formats de résumé (chef code, 28/11), ramenés à « N vérification(s), M échec(s) » :
#   « a539 : 9 OK, 0 KO »  (OK + KO vérifications, KO échecs) ;
#   « a540-banc OK »       (dernière ligne du journal, code 0, aucune ligne « KO … » : succès sans nombre, compté pour 1).
# Sans ligne de comptes reconnue, toujours pas un succès.
my $sansNombre;
for (@out) {
	push @comptes, "$1 : " . ($2 + $3) . " vérification(s), $3 échec(s) (résumé « $2 OK, $3 KO »)" if /^\s*(\S.*?) : (\d+) OK, (\d+) KO\s*$/;
}
my ($derniere) = grep { /\S/ } reverse @out;
if (defined $derniere && $derniere =~ /^(\S+) OK\s*$/ && $rc eq '0' && !grep { /^\s*KO\b/ } @out) {
	$sansNombre = $1;
	push @comptes, "$1 : 1 vérification(s), 0 échec(s) (résumé « $1 OK » sans nombre, compté pour 1)";
}
my @enfants = grep { /^\s*\S.*? : \d+ (contrôles|vérification\(s\)|réussi\(s\))/ && !/^banc / } @out;
my $tv = 0;
for (@comptes) { $tv += $1 while /(\d+) (?:vérification|réussi)\(s\)/g; }
my $resumeComptes = join(' ', @comptes); $resumeComptes = substr($resumeComptes, 0, 300);
my @sautes = map { substr(s/^\s+//r, 0, 240) } grep { /SAUTÉ|remplacé par le banc/ } @out;
my $trois = sub { my @l = @_; join(' | ', @l[0 .. ($#l < 2 ? $#l : 2)]); };
my ($verdict, $motif);
if (@infra) {
	$verdict = 'ERREUR_INFRA';
	$motif = join(' ; ', @infra) . " ; comptes du banc non retenus" . (@comptes ? " ($resumeComptes)" : " (aucun)");
} elsif (@banc) {
	$verdict = 'ERREUR_BANC';
	$motif = join(' ; ', @banc) . " ; comptes du banc non retenus" . (@comptes ? " ($resumeComptes)" : " (aucun)");
} elsif ($rc eq '124' || $rc eq '137') {
	$verdict = 'DELAI'; $motif = "délai dépassé (code $rc, timeout du lanceur, pas un échec du jeu) ; " . (@comptes ? $resumeComptes : 'pas de résumé');
} elsif (grep { /[1-9][0-9]* échec/ } @comptes) {
	$verdict = 'ECHEC_JEU';
	my @f = grep { /ÉCHEC|ERREUR/ } @out;
	$motif = "assertion fausse : $resumeComptes" . (@f ? " ; " . $trois->(map { substr(s/^\s+//r, 0, 160) } @f) : '');
} elsif (@luaJeu) {
	$verdict = 'ECHEC_JEU'; $motif = "erreur Luau dans le code du jeu : " . $trois->(@luaJeu);
} elsif (@luaBanc) {
	$verdict = 'ERREUR_BANC'; $motif = "erreur Luau du banc : " . $trois->(@luaBanc) . (@comptes ? " ; comptes non retenus ($resumeComptes)" : '');
} elsif (@luaAutre) {
	$verdict = 'ECHEC_JEU'; $motif = "erreur Luau non attribuée (banc ou jeu : lire le journal) : " . $trois->(@luaAutre);
} elsif (@echecs) {
	$verdict = 'ECHEC_JEU'; $motif = scalar(@echecs) . " ligne(s) ÉCHEC absentes des comptes : " . $trois->(map { substr(s/^\s+//r, 0, 160) } @echecs) . (@comptes ? " ; $resumeComptes" : '');
} elsif (grep { /arrêtée? avant la fin/ } @out) {
	$verdict = 'INCOMPLET'; $motif = "scénario arrêté avant la fin ; " . (@comptes ? $resumeComptes : 'pas de résumé');
} elsif (!@comptes) {
	$verdict = 'INCOMPLET'; $motif = "pas de résumé (aucune ligne de comptes, code $rc)";
} elsif ($rc ne '0') {
	# chef code (28/11) : un code de sortie non nul n'est jamais un succès, même avec des comptes sans échec.
	my ($err) = grep { /^\S+\.luau:\d+: / } @out;
	$verdict = 'ECHEC_JEU';
	$motif = "code de sortie $rc malgré des comptes sans échec ; $resumeComptes" . (defined $err ? " ; " . substr($err, 0, 200) : '');
} elsif ($tv == 0) {
	if (@sautes) { $verdict = 'DESACTIVE'; $motif = "0 vérification, volontairement : " . $trois->(@sautes); }
	else { $verdict = 'INCOMPLET'; $motif = "0 vérification, sans raison donnée (ni « SAUTÉ » ni « remplacé ») ; $resumeComptes"; }
} else {
	$verdict = 'SUCCES';
	$motif = defined $sansNombre ? "résumé sans nombre (« $sansNombre OK », compté pour 1 vérification)" : '';
}
my @infos;
push @infos, "partie sautée : $_" for ($verdict eq "SUCCES" ? @sautes : ());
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
