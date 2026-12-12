#!/usr/bin/perl
# Outillage des bancs (28/11) : résumé d'un lancement, reconstruit depuis son seul dossier (meta.txt, plan.tsv, recus/,
# fin.txt). Ne modifie rien. Un scénario du plan sans reçu est INCOMPLET (lancement interrompu, tué ou encore en cours).
#   perl resume.pl <dossier du lancement>
use strict;
use warnings;
my $run = shift or die "resume.pl : dossier du lancement manquant\n";
$run =~ s{/+$}{};
sub lit { my $f = shift; open(my $h, '<', $f) or return (); my @r = map { s/\r?\n\z//r } <$h>; close $h; return @r; }
-f "$run/plan.tsv" or die "resume.pl : pas de plan.tsv dans $run (ce n'est pas un dossier de lancement)\n";
my %meta = map { /^([^:]+):\s?(.*)$/ ? ($1 => $2) : () } lit("$run/meta.txt");
my @plan = map { [split /\t/] } grep { !/^#/ && length } lit("$run/plan.tsv");
my @fin = lit("$run/fin.txt");
my (%recu, %compte, @nonSucces, @vides, @incomplets);
for my $p (@plan) {
	my ($cle, $id) = @$p;
	my $f = "$run/recus/$cle.recu";
	my %r = map { /^([^:]+):\s?(.*)$/ ? ($1 => $2) : () } lit($f);
	if (!-f $f || ($r{fin_du_recu} // '') ne 'oui') { push @incomplets, $cle; $compte{INCOMPLET}++; next; }
	$recu{$cle} = \%r;
	$compte{ $r{verdict} }++;
	if ($r{verdict} ne 'SUCCES') { push @nonSucces, "$cle\t$r{verdict}\t$r{motif}\t$r{journal}"; }
	elsif (($r{verifications} // 0) == 0) { push @vides, "$cle ($r{motif})"; }
}
my $etat;
if (@fin) { $etat = $fin[0]; }
elsif (($meta{pid} // '') =~ /^\d+$/ && kill(0, $meta{pid})) { $etat = "en cours (lanceur vivant, pid $meta{pid})"; }
else { $etat = "arrêté sans fin écrite (lanceur tué brutalement ?) : résumé reconstruit depuis le dossier"; }
my $n = scalar @plan;
print "RÉSUMÉ DU LANCEMENT $run\n";
print "État : $etat\n";
print "Commit testé : " . ($meta{commit} // '?') . ($meta{src_modifie} ? " (src modifié : $meta{src_modifie})" : '') . "\n";
# Code réellement testé (13/12) : arbre git du contenu de src au début, comparé à celui du commit et à celui de la fin.
if ($meta{arbre_src}) {
	print "Code testé : arbre src $meta{arbre_src} "
		. (($meta{arbre_commit} // '') eq $meta{arbre_src} ? "(identique au commit)" : "(DIFFÉRENT du commit : le verdict ne vaut pas pour le commit)") . "\n";
	print "src changé pendant : " . ($meta{src_change_pendant} // (defined $meta{arbre_src_fin} ? 'non' : 'inconnu (lancement pas fini)')) . "\n";
} else {
	print "Code testé : inconnu (lancement d'avant le 13/12, sans arbre src)\n";
}
print "Dépôt : " . ($meta{depot} // '?') . "\n";
print "Lanceur : " . ($meta{lanceur} // '?') . " (sha256 " . substr($meta{lanceur_sha256} // '?', 0, 16) . "…, copie : lanceur.sh)\n";
print "Début : " . ($meta{debut} // '?') . (@fin > 1 ? " ; $fin[1]" : '') . "\n";
print "SIMULATION : $meta{simulation}\n" if $meta{simulation};
print "Plan : $n scénario(s) (plan.txt, plan.tsv ; sélection : " . ($meta{selection} || 'toutes les entrées') . ")\n";
print "Verdicts : " . join(', ', map { "$_ " . ($compte{$_} // 0) } qw(SUCCES ECHEC_JEU ERREUR_LANCEUR INCOMPLET)) . "\n";
if (@nonSucces) {
	print "\nNon-succès (id, verdict, motif, journal) :\n";
	for (@nonSucces) { my @c = split /\t/; print "  $c[0]  $c[1]\n    motif : $c[2]\n    journal : $c[3]\n"; }
}
if (@incomplets) { print "\nINCOMPLET (scénarios du plan sans reçu final) : " . join(' ', @incomplets) . "\n"; }
if (@vides) { print "\nSUCCES sans aucune vérification : " . join(' ; ', @vides) . "\n"; }
print "\nReçus : $run/recus/<id>.recu ; journaux bruts : $run/journaux/\n";
