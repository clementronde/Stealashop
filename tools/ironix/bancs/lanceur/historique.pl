#!/usr/bin/perl
# Outillage des bancs (13/12) : historique d'un scénario dans tous les lancements (bancs.sh historique <id>).
#   perl historique.pl <racine des lancements> <id ou clé>
# Une ligne par reçu (date, commit, code testé, verdict, durée, motif), puis le bilan par code testé : rouge et vert sur
# le même code = INSTABLE (le verdict dépend de la charge ou du hasard, pas du code). Code testé = arbre src du reçu
# (depuis le 13/12) ; avant, le commit, seulement si src n'était pas modifié hors commit (sinon pas comparable).
# Verdicts des anciens reçus relus comme resume.pl (délai dépassé = DELAI ; SUCCES à 0 vérification = DESACTIVE ou
# INCOMPLET). Ne modifie rien.
use strict;
use warnings;
my ($racine, $id) = @ARGV;
defined $id or die "historique.pl <racine des lancements> <id>\n";
sub lit { my $f = shift; open(my $h, '<', $f) or return (); my @r = map { s/\r?\n\z//r } <$h>; close $h; return @r; }
sub kv { return map { /^([^:]+):\s?(.*)$/ ? ($1 => $2) : () } @_; }
# Même règle que resume.pl.
sub verdict {
	my $r = shift; my $v = $r->{verdict} // "?"; my $m = $r->{motif} // "";
	return "DELAI" if $v eq "ECHEC_JEU" && $m =~ /^délai dépassé/;
	return ($m =~ /SAUTÉ|remplacé/ ? "DESACTIVE" : "INCOMPLET") if $v eq "SUCCES" && ($r->{verifications} // 0) == 0 && $m !~ /sans nombre/;
	return $v;
}
opendir(my $d, $racine) or die "historique.pl : racine illisible : $racine\n";
my @lignes;
for my $run (sort grep { !/^\./ } readdir $d) {
	my @f = grep { -f } ("$racine/$run/recus/$id.recu");
	next unless @f;
	my %r = kv(lit($f[0]));
	next unless ($r{fin_du_recu} // '') eq 'oui';
	my %m = kv(lit("$racine/$run/meta.txt"));
	my $arbre = $r{arbre_src} // $m{arbre_src};
	my $cle = $arbre && $arbre ne '?' ? "arbre " . substr($arbre, 0, 8) : !$m{src_modifie} && $m{commit} ? "commit " . substr($m{commit}, 0, 8) : undef;
	push @lignes, { run => $run, debut => $r{debut} // '?', commit => substr($m{commit} // '?', 0, 8), cle => $cle,
		modifie => $m{src_modifie} ? 1 : 0, change => $m{src_change_pendant} ? 1 : 0, v => verdict(\%r),
		duree => $r{duree_s} // '?', motif => $r{motif} // '' };
}
@lignes or do { print "Aucun reçu « $id » dans $racine\n"; exit 1; };
@lignes = sort { $a->{debut} cmp $b->{debut} } @lignes;
print "HISTORIQUE DE « $id » : " . scalar(@lignes) . " reçu(s) dans $racine\n";
printf "%-19s  %-8s  %-15s  %-12s  %6s  %s\n", 'début', 'commit', 'code testé', 'verdict', 'durée', 'motif (dossier)';
for my $l (@lignes) {
	my $code = $l->{cle} // "commit+modifié";
	$code .= " !" if $l->{change};
	printf "%-19s  %-8s  %-15s  %-12s  %5ss  %s (%s)\n", $l->{debut}, $l->{commit}, $code, $l->{v}, $l->{duree}, substr($l->{motif}, 0, 110), $l->{run};
}
# Bilan par code testé : verdicts, durées ; rouge et vert sur le même code = INSTABLE.
my (%par, @ordre);
for my $l (grep { defined $_->{cle} && !$_->{change} } @lignes) {
	push @ordre, $l->{cle} unless $par{ $l->{cle} };
	push @{ $par{ $l->{cle} } }, $l;
}
my %n; $n{ $_->{v} }++ for @lignes;
print "\nTotal : " . join(', ', map { "$_ $n{$_}" } sort keys %n) . "\n";
my @instables;
print "Par code testé (« ! » = src changé pendant, « commit+modifié » = src hors commit : non comparés) :\n";
for my $k (@ordre) {
	my @l = @{ $par{$k} };
	my %c; $c{ $_->{v} }++ for @l;
	my $ok = ($c{SUCCES} // 0) + ($c{DESACTIVE} // 0);
	my $rouge = @l - $ok;
	my @d = sort { $a <=> $b } grep { /^\d+$/ } map { $_->{duree} } @l;
	my $etat = $ok && $rouge ? "INSTABLE (rouge puis vert sur le même code)" : $rouge ? "rouge" : "vert";
	push @instables, $k if $ok && $rouge;
	printf "  %-15s (commit %s)  %-45s  %s ; durées %s\n", $k, $l[0]{commit}, $etat, join(', ', map { "$_ $c{$_}" } sort keys %c),
		@d ? "$d[0] à $d[-1] s" : '?';
}
print "\n" . (@instables ? "INSTABLE sur " . scalar(@instables) . " code(s) : " . join(' ; ', @instables) . "\n" : "Aucune instabilité constatée (aucun code testé à la fois rouge et vert).\n");
exit 0;
