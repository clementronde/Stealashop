#!/usr/bin/perl
# Outillage des bancs (28/11) : résumé d'un lancement, reconstruit depuis son seul dossier (meta.txt, plan.tsv, recus/,
# fin.txt). Ne modifie rien. Un scénario du plan sans reçu est INCOMPLET (lancement interrompu, tué ou encore en cours).
#   perl resume.pl <dossier du lancement>
# Code de sortie (13/12) : 0 seulement si le lancement est fini, que chaque scénario est SUCCES ou DESACTIVE et que src
# n a pas changé pendant ; 1 sinon. Les verdicts sont décrits dans recu.pl.
use strict;
use warnings;
my $run = shift or die "resume.pl : dossier du lancement manquant\n";
$run =~ s{/+$}{};
sub lit { my $f = shift; open(my $h, '<', $f) or return (); my @r = map { s/\r?\n\z//r } <$h>; close $h; return @r; }
# Verdict d un reçu, anciens reçus compris (avant le 13/12) : un délai dépassé classé ECHEC_JEU est un DELAI ; un SUCCES à
# 0 vérification est DESACTIVE (« SAUTÉ », « remplacé ») ou INCOMPLET ; ERREUR_LANCEUR (infra ou banc) reste tel quel.
# Même règle dans historique.pl.
sub verdict {
	my $r = shift; my $v = $r->{verdict} // "?"; my $m = $r->{motif} // "";
	return "DELAI" if $v eq "ECHEC_JEU" && $m =~ /^délai dépassé/;
	return ($m =~ /SAUTÉ|remplacé/ ? "DESACTIVE" : "INCOMPLET") if $v eq "SUCCES" && ($r->{verifications} // 0) == 0 && $m !~ /sans nombre/;
	return $v;
}
-f "$run/plan.tsv" or die "resume.pl : pas de plan.tsv dans $run (ce n'est pas un dossier de lancement)\n";
my %meta = map { /^([^:]+):\s?(.*)$/ ? ($1 => $2) : () } lit("$run/meta.txt");
my @plan = map { [split /\t/] } grep { !/^#/ && length } lit("$run/plan.tsv");
my @fin = lit("$run/fin.txt");
my (%recu, %compte, @nonSucces, @desactives, @incomplets);
for my $p (@plan) {
	my ($cle, $id) = @$p;
	my $f = "$run/recus/$cle.recu";
	my %r = map { /^([^:]+):\s?(.*)$/ ? ($1 => $2) : () } lit($f);
	if (!-f $f || ($r{fin_du_recu} // '') ne 'oui') { push @incomplets, $cle; $compte{INCOMPLET}++; next; }
	$recu{$cle} = \%r;
	my $v = verdict(\%r);
	$compte{$v}++;
	if ($v eq "DESACTIVE") { push @desactives, "$cle ($r{motif})"; }
	elsif ($v ne "SUCCES") { push @nonSucces, "$cle\t$v\t$r{motif}\t$r{journal}"; }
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
print "Verdicts : " . join(', ', map { "$_ " . ($compte{$_} // 0) } (qw(SUCCES DESACTIVE ECHEC_JEU ERREUR_BANC ERREUR_INFRA DELAI INCOMPLET), $compte{ERREUR_LANCEUR} ? "ERREUR_LANCEUR" : ())) . "\n";
if (@nonSucces) {
	print "\nNon-succès (id, verdict, motif, journal) :\n";
	for (@nonSucces) { my @c = split /\t/; print "  $c[0]  $c[1]\n    motif : $c[2]\n    journal : $c[3]\n"; }
}
if (@incomplets) { print "\nINCOMPLET (scénarios du plan sans reçu final) : " . join(' ', @incomplets) . "\n"; }
if (@desactives) { print "\nDESACTIVE (0 vérification, volontairement ; raison dans le motif) : " . join(" ; ", @desactives) . "\n"; }
print "\nReçus : $run/recus/<id>.recu ; journaux bruts : $run/journaux/\n";
# Validation (13/12) : une seule ligne qui dit si ce lancement valide quelque chose, et quoi.
my @non;
push @non, "lancement pas fini ($etat)" unless @fin && $fin[0] =~ /^terminé/;
push @non, scalar(@nonSucces) . " scénario(s) ni SUCCES ni DESACTIVE" if @nonSucces;
push @non, scalar(@incomplets) . " scénario(s) sans reçu" if @incomplets;
push @non, "src changé pendant le lancement" if $meta{src_change_pendant};
push @non, "aucune vérification réelle (aucun SUCCES)" unless $compte{SUCCES};
if (@non) { print "Validation : NON (" . join(' ; ', @non) . ")\n"; exit 1; }
print "Validation : OUI pour l'arbre src " . ($meta{arbre_src} // '?')
	. (!$meta{arbre_src} ? " (inconnu : lancement d'avant le 13/12)" : ($meta{arbre_commit} // '') eq $meta{arbre_src} ? " = commit " . substr($meta{commit} // '?', 0, 8) : ", qui N'EST PAS le commit " . substr($meta{commit} // '?', 0, 8) . " (src modifié hors commit)")
	. " ($compte{SUCCES} SUCCES" . ($compte{DESACTIVE} ? ", $compte{DESACTIVE} DESACTIVE" : '') . ")\n";
exit 0;
