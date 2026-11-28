#!/usr/bin/perl
# Outillage des bancs (28/11) : écrit le plan d'un lancement à partir des entrées BANCS du lanceur actuel (lues par
# bancs.sh en « source » de la préparation extraite, donc après le filtre ONLY du lanceur lui-même).
#   perl plan.pl <dossier du lanceur H> <entrées complètes> <entrées retenues> <ids demandés ou ""> <globaux> <sortie>
#   <globaux> : lignes « VAR<TAB>correctif.pl<TAB>actif|inactif ».
# Écrit <sortie>/plan.tsv (une ligne par scénario retenu : clé, id, script, argument, statut, chemin statique) et
# <sortie>/plan.txt (lisible). Chemin statique = scripts .sh que le script de l'entrée appelle ou passe en argument,
# suivis de proche en proche (branches conditionnelles comprises : le chemin réellement suivi est dans le reçu).
use strict;
use warnings;
my ($H, $fFull, $fSel, $demande, $fGlob, $out) = @ARGV;
sub lit { my $f = shift; open(my $h, '<', $f) or die "plan.pl : $f\n"; my @r = grep { length } map { s/\r?\n\z//r } <$h>; close $h; return @r; }
my @full = lit($fFull);
my @sel = lit($fSel);
my @glob = -s $fGlob ? lit($fGlob) : ();
sub decoupe { # même découpage que le lanceur : name=${entry%%:*} ; rest=${entry#*:} ; script=${rest%%:*} ; arg=${rest#*:}
	my $e = shift;
	my ($n, $rest) = $e =~ /^([^:]*):(.*)$/s or return ($e, '', '');
	my ($s, $a) = $rest =~ /^([^:]*):(.*)$/s ? ($1, $2) : ($rest, $rest);
	return ($n, $s, $a);
}
sub rel { my $p = shift; return $p =~ s/^\Q$H\E\///r; }
sub norm {
	my $p = shift;
	my @o;
	for my $c (split m{/}, $p) {
		next if $c eq '.' || ($c eq '' && @o);
		if ($c eq '..' && @o && $o[-1] ne '..' && $o[-1] ne '') { pop @o; next; }
		push @o, $c;
	}
	return join('/', @o);
}
my %vu_chaine;
sub refs { # scripts .sh référencés par un script (variables du script résolues quand c'est possible)
	my $f = shift;
	open(my $h, '<', $f) or return ([], []);
	my @lignes = map { s/\r?\n\z//r } <$h>;
	close $h;
	(my $dir = $f) =~ s{/[^/]*$}{};
	my %v;
	my $subst = sub {
		my $s = shift;
		for (1 .. 8) {
			my $avant = $s;
			$s =~ s/\$\(dirname "\$(?:0|\{BASH_SOURCE\[0\]\})"\)/$dir/g;
			$s =~ s/\$\{?([A-Za-z_]\w*)\}?/exists $v{$1} ? $v{$1} : "\$$1"/ge;
			$s =~ s/\$\(cd "([^"\$]*)" && pwd\)/norm($1)/ge;
			last if $s eq $avant;
		}
		return $s;
	};
	my (@ok, @nr);
	for my $s (@lignes) {
		next if $s =~ /^\s*#/;
		$s =~ s/\s+#\s.*$//;
		if ($s =~ /^\s*(?:export\s+|local\s+)?([A-Za-z_]\w*)="([^"]*(?:"[^"]*"[^"]*)*)"\s*$/) {
			my ($k, $val) = ($1, $subst->($2));
			$v{$k} = $val if $val !~ /\$/;
		}
		my $t = $subst->($s);
		while ($t =~ m{(/[^\s"'();|&<>]+\.sh)\b}g) { my $p = norm($1); push @ok, $p if -f $p && $p ne $f && $p !~ m{/r1-outils/jeton\.sh$}; }
		while ($t =~ m{(\$\{?\w+\}?/[^\s"'();|&<>]*\.sh)\b}g) { push @nr, $1; }
	}
	my %u; @ok = grep { !$u{$_}++ } @ok;
	my %w; @nr = grep { !$w{$_}++ } @nr;
	return (\@ok, \@nr);
}
sub arbre { # lignes indentées du chemin statique, et liste à plat
	my ($f, $prof, $vus, $lignes, $plat) = @_;
	my ($ok, $nr) = refs($f);
	for my $p (@$ok) {
		if ($vus->{$p}) { push @$lignes, ('  ' x $prof) . '> ' . rel($p) . ' (déjà vu)'; next; }
		$vus->{$p} = 1;
		push @$lignes, ('  ' x $prof) . '> ' . rel($p);
		push @$plat, rel($p);
		arbre($p, $prof + 1, $vus, $lignes, $plat) if $prof < 14;
	}
	push @$lignes, ('  ' x $prof) . "? non résolu : $_" for @$nr;
}
# Doublons d'identifiant dans le tableau complet.
my (%nFull, %ordre);
for my $e (@full) { my ($n) = decoupe($e); $nFull{$n}++; }
my @doublons = sort grep { $nFull{$_} > 1 } keys %nFull;
# Identifiants demandés inconnus du lanceur.
my @dem = grep { length } split /\s+/, $demande;
my %dvu; my @demDoubles = grep { $dvu{$_}++ == 1 } @dem;
my @inconnus = grep { !$nFull{$_} } do { my %u; grep { !$u{$_}++ } @dem };
# Écartées : entrées du lanceur que le filtre ONLY n'a pas retenues.
my %selN; for my $e (@sel) { my ($n) = decoupe($e); $selN{$n} = 1; }
my @ecartees = grep { my ($n) = decoupe($_); !$selN{$n} } @full;
# Même script et même argument sous deux identifiants : signalés, jamais fusionnés.
my %parCmd;
for my $e (@sel) { my ($n, $s, $a) = decoupe($e); push @{ $parCmd{"$s\t$a"} }, $n; }
my @memes = grep { @{ $parCmd{$_} } > 1 } sort keys %parCmd;
open(my $tsv, '>', "$out/plan.tsv") or die;
open(my $txt, '>', "$out/plan.txt") or die;
print $tsv "#cle\tid\tscript\targument\tstatut\tchemin_statique\n";
my (%cle, @corps, $nOk, $nProb);
$nOk = 0; $nProb = 0;
my $i = 0;
for my $e (@sel) {
	$i++;
	my ($n, $s, $a) = decoupe($e);
	my $k = $n; $cle{$n}++; $k .= "~$cle{$n}" if $cle{$n} > 1;
	my @st;
	push @st, 'SCRIPT_INTROUVABLE' unless -f $s;
	push @st, 'DOUBLON' if $nFull{$n} > 1;
	my $statut = @st ? join(',', @st) : 'OK';
	@st ? $nProb++ : $nOk++;
	my (@lignes, @plat);
	arbre($s, 1, { $s => 1 }, \@lignes, \@plat) if -f $s;
	print $tsv join("\t", $k, $n, $s, $a, $statut, join(' > ', rel($s), @plat)), "\n";
	push @corps, sprintf("%3d. %-10s %s  [%s]%s", $i, $k, rel($s), $statut, $a =~ m{/src$} ? '  (argument : racine src)' : '');
	push @corps, "       $_" for @lignes;
}
close $tsv;
my $nSel = scalar @sel;
print $txt "PLAN DU LANCEMENT (lanceur : $H)\n";
print $txt "Scénarios retenus : $nSel (sur " . scalar(@full) . " entrées du tableau BANCS)" . ($nProb ? " ; à problème : $nProb" : '') . "\n";
print $txt "Sélection demandée : " . (@dem ? join(' ', @dem) : '(aucune : toutes les entrées)') . "\n";
print $txt "Correctifs globaux du lanceur (posés sur chaque fichier .luau de chaque banc quand actifs) :\n";
print $txt "  " . join("\t", (split /\t/)[0, 2]) . "  " . rel((split /\t/)[1]) . "\n" for @glob;
print $txt "  (aucun)\n" unless @glob;
print $txt "Identifiants demandés inconnus du lanceur (ignorés en silence par son filtre ONLY) : " . (@inconnus ? join(' ', @inconnus) : 'aucun') . "\n";
print $txt "Identifiants demandés deux fois : " . (@demDoubles ? join(' ', @demDoubles) : 'aucun') . "\n";
print $txt "Identifiants en double dans le tableau BANCS (le lanceur lance chaque copie) : " . (@doublons ? join(' ', @doublons) : 'aucun') . "\n";
print $txt "Même script et même argument sous plusieurs identifiants (non fusionnés) : " . (@memes ? join(' ; ', map { join(' = ', @{ $parCmd{$_} }) } @memes) : 'aucun') . "\n";
print $txt "Entrées écartées : " . scalar(@ecartees) . (@ecartees ? " (raison : hors de la sélection ONLY)" : '') . "\n";
if (@ecartees && @ecartees <= 40) { print $txt "  " . join(' ', map { (decoupe($_))[0] } @ecartees) . "\n"; }
elsif (@ecartees) { print $txt "  (liste complète : ecartees.txt)\n"; }
open(my $ec, '>', "$out/ecartees.txt") or die;
print $ec join("\t", (decoupe($_))[0], 'hors de la sélection ONLY', rel((decoupe($_))[1])) . "\n" for @ecartees;
close $ec;
print $txt "Scripts introuvables : " . (join(' ', map { (split /\t/)[0] } grep { /SCRIPT_INTROUVABLE/ } map { my ($n, $s, $a) = decoupe($_); -f $s ? () : ("$n\tSCRIPT_INTROUVABLE") } @sel) || 'aucun') . "\n";
print $txt "\nScénarios (id, script de l'entrée relatif au lanceur, statut ; puis chemin statique : > script appelé ou passé en argument) :\n";
print $txt "$_\n" for @corps;
close $txt;
