#!/usr/bin/perl
# Outillage des bancs, 1re livraison (28/11) : extrait du lanceur ACTUEL (run-all-bancs.*.sh) sa préparation, c'est-à-dire
# tout ce qui précède sa boucle d'exécution (correctifs globaux du lanceur, variables, tableau BANCS, filtre ONLY), pour la
# lire avec « source » sans rien lancer. Une seule substitution : la ligne H=… (dossier du lanceur, lu par dirname "$0")
# devient H="<dossier du lanceur>". Chaque repère doit être trouvé exactement une fois, sinon arrêt (code 3) avec le motif :
# le lanceur a changé de forme et l'outil ne doit pas deviner.
#   perl extrait.pl <lanceur> <dossier du lanceur> <fichier des correctifs globaux à écrire>   (préparation sur la sortie)
# Vérifie aussi que la boucle d'exécution du lanceur a toujours la forme que bancs.sh reproduit (découpage d'une entrée,
# commande jeton + timeout + bash script argument) : sinon arrêt, car le plan ne correspondrait plus à ce qu'il exécute.
use strict;
use warnings;
my ($lanceur, $dir, $globaux) = @ARGV;
open(my $in, '<', $lanceur) or die "extrait.pl : lanceur illisible : $lanceur\n";
my @l = map { s/\r?\n\z//r } <$in>;
close $in;
my @err;
sub une { # (motif, nom) -> index de l'unique ligne qui correspond
	my ($re, $nom) = @_;
	my @i = grep { $l[$_] =~ $re } 0 .. $#l;
	push @err, "repère « $nom » trouvé " . scalar(@i) . " fois au lieu d'une" if @i != 1;
	return $i[0];
}
my $iH = une(qr/^H="\$\(cd "\$\(dirname "\$0"\)" && pwd\)"\s*$/, 'H="$(cd "$(dirname "$0")" && pwd)"');
my $iJ = une(qr/^JOBS=/, 'JOBS= (début de la boucle d exécution)');
my $iB = une(qr/^BANCS=\(\s*$/, 'BANCS=(');
une(qr/^\trest="\$\{entry#\*:\}"; script="\$\{rest%%:\*\}"; arg="\$\{rest#\*:\}"\s*$/, 'découpage d une entrée nom:script:argument');
une(qr/^\t\( bash "\$H\/r1-outils\/jeton\.sh" timeout "\$\{F104_DELAI:-600\}" bash "\$script" "\$arg" > "\$OUTDIR\/\$i\.out" 2>&1 \) &/, 'commande d un banc (jeton, timeout, bash script argument)');
une(qr/^if \[ -n "\$\{ONLY:-\}" \]; then\s*$/, 'filtre ONLY');
if (!@err && !($iH < $iB && $iB < $iJ)) { push @err, "ordre inattendu : H (ligne " . ($iH + 1) . "), BANCS (" . ($iB + 1) . "), JOBS (" . ($iJ + 1) . ")"; }
if (@err) { print STDERR "ERREUR_LANCEUR (préparation du plan) : $_\n" for @err; exit 3; }
(my $q = $dir) =~ s/(["\\\$`])/\\$1/g;
$l[$iH] = "H=\"$q\" # bancs/lanceur/extrait.pl : ligne H du lanceur, dossier écrit en dur";
print "$l[$_]\n" for 0 .. $iJ - 1;
# Correctifs globaux : blocs « X_T="" … fi » de la préparation, avec les .pl qu'ils posent.
open(my $g, '>', $globaux) or die "extrait.pl : $globaux\n";
my $var;
for my $i (0 .. $iB - 1) {
	my $s = $l[$i];
	next if $s =~ /^\s*#/;
	if ($s =~ /^(\w+_T)=""\s*$/) { $var = $1; next; }
	if (defined $var && $s =~ /^fi\s*$/) { undef $var; next; }
	if (defined $var) { while ($s =~ /\$H\/([^"\\ ]+\.pl)/g) { print $g "$var\t$dir/$1\n"; } }
}
close $g;
