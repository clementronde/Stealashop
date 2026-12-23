#!/usr/bin/perl
# Banc l953casse, comparaison (L-953, décision de Cantin du 17/12 soir : « modules de rendu importés tels quels ») :
#   - les modules de rendu de Clément sont dans src/client/Controllers/StoreSmash (et Decor, PanneauxZ4 dans
#     src/shared/StoreSmash), identiques octet pour octet (fins de ligne à part), à l'empreinte de sa remise : F27 (commit
#     7d24343a) pour Ouvriers et Cadence ; F27-R2 (ab68663e) pour Fragments, Nuage, Son, Decoupe et Decor ; F27-Z4
#     (3b7fbdea) pour Navire (son NavireZ4.luau, « le nom consommé reste Navire »), FacadeZ4, SurfaceZ4 et PanneauxZ4 ;
#   - src/shared/StoreSmash/Volume.luau et Contacts.luau redonnent ses fichiers, ligne pour ligne, quand on défait leurs
#     blocs « -- ADAPT L-953 (n) : raison » … « -- FIN ADAPT » (lignes « --| » = les siennes, remises ; autres lignes du
#     bloc = le remplacement, retirées) ; chaque bloc est déclaré dans blocs-adapt.txt (même ordre, ligne pour ligne) ;
#     L-953 suite (Cantin 17/12 tard) : catégorie (5), Volume, chronologie du film V29 quand il est allumé (2 blocs) ;
#     raccords F27-R2 et F27-Z4 : catégorie (6), Contacts (forceFull, SurfacesZ4 et PanneauxZ4, 4 blocs), Decor dans (4) ;
#     L-1031 (23/12) : catégorie (7), Contacts, façade d'un seul maillage plus large que le magasin (1 bloc) ;
#   - auto-contrôle : une valeur changée hors bloc, dans une ligne « --| », dans un bloc déclaré, un bloc ajouté ou un
#     module de rendu retouché doivent rougir.
#   perl compare.pl <racine du dépôt>      VERBOSE=1 : détail
use strict;
use warnings;
use Digest::SHA qw(sha256_hex);

my ($root) = @ARGV;
my $F27 = "$root/tools/clement/ouverture-v29-f27/F27";
my $CL = "$root/tools/clement/ouverture-v29-f27";
my ($checks, $fails) = (0, 0);
sub check {
	my ($ok, $label) = @_;
	$checks++;
	if ($ok) { print "  ok   $label\n" if $ENV{VERBOSE}; }
	else { $fails++; print "  ÉCHEC $label\n"; }
}
sub lines {
	my ($path) = @_;
	open my $fh, "<:raw", $path or return ();
	local $/;
	my $text = <$fh>;
	close $fh;
	$text =~ s/\r\n/\n/g;
	my @l = split /\n/, $text, -1;
	pop @l if @l && $l[-1] eq "";
	return @l;
}
sub sha { return sha256_hex(join("\n", @_) . "\n"); }

# Empreintes SHA-256 (fins de ligne LF) des remises de Clément du 17/12 : F27 (commit 7d24343a7f41dd031d871fee55f2c0888eba16c5),
# F27-R2 (ab68663efa6a55cfdbb41ee490b52231fae07d7f), F27-Z4 (3b7fbdea24fe4d8e9241b61e01e49972d58c38d7).
my %SHA = (
	Navire => "b4e1599de9b35fb0b365af74965d252f6a312e589722717af2f500b88871840b", # F27-Z4/NavireZ4
	Fragments => "7bed3fe8f31221cbbf1715e3d37b11770c333544e2ac10bb837cbc9c55726ca8", # F27-R2
	Nuage => "a0d1f61e245d636dd5eaea37b5a1a204565f45ba430e7e3138f21a39a1b82088", # F27-R2
	Son => "0c4bc582330004727c9e85488497daa7852db58e76712e5aba5e5c9f7dc845af", # F27-R2
	Decoupe => "a9c3fc6c4ebaaedf280b0b4be6b91f8b883e55523767b9dd199fe30f57a6abfa", # F27-R2
	FacadeZ4 => "7d5059ff2d25a2c09d21cb2053eacd8d030923c6d1b82a9876134c64e39de180", # F27-Z4
	SurfaceZ4 => "cd324418371618b5d985768805154b0d1d2ec8c84b8915a253e9f0e59cd81708", # F27-Z4
	Ouvriers => "14efb60acce040724551f40e4c5ce8fa35dbc99cd15f38ae9c594730e5883023", # F27
	Cadence => "d9de6a9bb6bb323e1bf9c9d4a95014f61e4228af84492b366661fa3545b69010", # F27
	Decor => "e32d621b4b3ec1ddd27487a42fbc88ae039005b6541007167ac04493c4713370", # F27-R2 (partagé)
	PanneauxZ4 => "4d7281732919fcfa97d36698231ac4c648820315dbb91112b87bf01115827b46", # F27-Z4 (partagé)
	Volume => "0a5e171b787db667b6821d46f33cc77dbf5d033ecf75bad38cf83b6fb0905989",
	Contacts => "99cbd5fa9866f2e8af725260fdc1e3c9711a426894cc0b1e324f9e5fa888a6ec",
);
# Module du jeu => [fichier de Clément, dossier du jeu].
my %SRC = (
	Navire => ["F27-Z4/NavireZ4", "client/Controllers/StoreSmash"],
	Fragments => ["F27-R2/Fragments", "client/Controllers/StoreSmash"],
	Nuage => ["F27-R2/Nuage", "client/Controllers/StoreSmash"],
	Son => ["F27-R2/Son", "client/Controllers/StoreSmash"],
	Decoupe => ["F27-R2/Decoupe", "client/Controllers/StoreSmash"],
	FacadeZ4 => ["F27-Z4/FacadeZ4", "client/Controllers/StoreSmash"],
	SurfaceZ4 => ["F27-Z4/SurfaceZ4", "client/Controllers/StoreSmash"],
	Ouvriers => ["F27/Ouvriers", "client/Controllers/StoreSmash"],
	Cadence => ["F27/Cadence", "client/Controllers/StoreSmash"],
	Decor => ["F27-R2/Decor", "shared/StoreSmash"],
	PanneauxZ4 => ["F27-Z4/PanneauxZ4", "shared/StoreSmash"],
);

# 1. Modules de rendu : tels quels.
my $sameLines = 0;
for my $name (qw(Navire Fragments Nuage Son Decoupe FacadeZ4 SurfaceZ4 Ouvriers Cadence Decor PanneauxZ4)) {
	my @his = lines("$CL/$SRC{$name}[0].luau");
	my @ours = lines("$root/src/$SRC{$name}[1]/$name.luau");
	check(@his > 0 && sha(@his) eq $SHA{$name}, "$name : fichier de Clément à l'empreinte de sa remise");
	check(@ours > 0 && sha(@ours) eq $SHA{$name}, "$name : module du jeu identique au fichier de Clément (" . scalar(@ours) . " lignes)");
	$sameLines += @ours if @ours && sha(@ours) eq $SHA{$name};
	# Auto-contrôle : une seule valeur changée rougit.
	my @copy = @ours;
	$copy[$#copy / 2] .= " " if @copy;
	check(@copy > 0 && sha(@copy) ne $SHA{$name}, "$name : auto-contrôle (une ligne retouchée change l'empreinte)");
}
my @folder = sort map { s{.*/}{}r } glob("$root/src/client/Controllers/StoreSmash/*.luau");
check("@folder" eq "Cadence.luau Contacts.luau Decoupe.luau FacadeZ4.luau Fragments.luau Navire.luau Nuage.luau Ouvriers.luau Son.luau SurfaceZ4.luau Volume.luau",
	"dossier du rendu : les neuf modules de Clément et les deux renvois (Volume, Contacts), rien d'autre (lu @folder)");
my @shared = sort grep { $_ ne "SurfacesZ4.luau" } map { s{.*/}{}r } glob("$root/src/shared/StoreSmash/*.luau");
# Cantin 18/12 (banc cassecolis, Features.SmashKeepShelves) : Shelves, raccord de Contacts (colis et étagères jamais cassés),
# au serveur et dans le renvoi Contacts ; copie d'avant : compare.pl.avant-cassecolis.
check("@shared" eq "Contacts.luau Decor.luau Film.luau Frame.luau PanneauxZ4.luau Shelves.luau Volume.luau",
	"Shared/StoreSmash : Contacts, Decor, Film, Frame, PanneauxZ4, Shelves, Volume (et SurfacesZ4 généré, hors dépôt), rien d'autre (lu @shared)");
for my $name (qw(Volume Contacts)) {
	my @fwd = grep { !/^\s*--/ && /\S/ } lines("$root/src/client/Controllers/StoreSmash/$name.luau");
	check((grep { /Shared\.StoreSmash\.$name\)/ } @fwd) == 1 && @fwd <= 12, "renvoi $name : lit Shared/StoreSmash/$name, sans autre logique (" . scalar(@fwd) . " lignes de code)");
	if ($name eq "Contacts") {
		check((grep { /Shared\.StoreSmash\.Shelves\)/ } @fwd) == 1 && (grep { /return Shelves\.Wrap\(shop, contacts\(shop\)\)/ } @fwd) == 1,
			"renvoi Contacts : ses retours passent par Shared/StoreSmash/Shelves.Wrap, comme au serveur, rien d'autre");
	}
}

# 2. Volume et Contacts : blocs ADAPT déclarés, le reste ligne pour ligne.
sub rebuild {
	my @mod = @_;
	my (@out, @blocks, @errors);
	my $in = undef;
	for my $i (0 .. $#mod) {
		my $line = $mod[$i];
		my $n = $i + 1;
		if ($line =~ /^-- ADAPT L-953 \((\d)\) : (.+)$/) {
			push @errors, "ligne $n : bloc ADAPT ouvert dans un autre" if $in;
			push @errors, "ligne $n : catégorie ($1) hors de (1) à (7)" if $1 < 1 || $1 > 7;
			$in = { line => $n, code => $1, reason => $2, lines => [$line] };
			next;
		}
		push @errors, "ligne $n : en-tête ADAPT mal formé" if $line =~ /ADAPT L-953/ && !$in && $line !~ /« ADAPT L-953 »/;
		if ($line eq "-- FIN ADAPT") {
			if (!$in) { push @errors, "ligne $n : FIN ADAPT sans bloc"; next; }
			push @{ $in->{lines} }, $line;
			push @blocks, $in;
			$in = undef;
			next;
		}
		if ($in) {
			push @{ $in->{lines} }, $line;
			push @out, defined $1 ? $1 : "" if $line =~ /^--\|(?: (.*))?$/;
			next;
		}
		push @errors, "ligne $n : ligne « --| » hors d'un bloc ADAPT" if $line =~ /^--\|/;
		push @out, $line;
	}
	push @errors, "bloc ADAPT de la ligne $in->{line} jamais fermé" if $in;
	return (\@out, \@blocks, \@errors);
}
(my $dir = $0) =~ s{[^/\\]*$}{};
my %declared;
{
	my $cur;
	for my $line (lines("${dir}blocs-adapt.txt")) {
		if ($line =~ /^=== (Volume|Contacts) (A\d\d) catégorie \((\d)\)$/) {
			$cur = { id => "$1 $2", code => $3, lines => [] };
			push @{ $declared{$1} }, $cur;
			next;
		}
		push @{ $cur->{lines} }, $line if $cur;
	}
}
sub differs { # blocs du module contre blocs déclarés
	my ($blocks, $decl) = @_;
	return 1 if @$blocks != @$decl;
	for my $i (0 .. $#$blocks) {
		return 1 if join("\n", @{ $blocks->[$i]{lines} }) ne join("\n", @{ $decl->[$i]{lines} }) || $blocks->[$i]{code} != $decl->[$i]{code};
	}
	return 0;
}
my %EXPECT = (Volume => { lines => 126, blocks => 9 }, Contacts => { lines => 88, blocks => 7 });
for my $name (qw(Volume Contacts)) {
	my @his = lines("$F27/$name.luau");
	my @mod = lines("$root/src/shared/StoreSmash/$name.luau");
	my $decl = $declared{$name} // [];
	check(@his == $EXPECT{$name}{lines} && sha(@his) eq $SHA{$name}, "$name : fichier de Clément à l'empreinte de sa remise ($EXPECT{$name}{lines} lignes)");
	check((grep { /$SHA{$name}/ } @mod) == 1, "$name : révision de Clément (commit et empreinte) écrite en en-tête du module");
	my ($out, $blocks, $errors) = rebuild(@mod);
	check(!@$errors, "$name : blocs ADAPT bien formés" . (@$errors ? " : " . join(" ; ", @$errors) : ""));
	check(@$blocks == $EXPECT{$name}{blocks} && @$decl == @$blocks, "$name : " . scalar(@$blocks) . " bloc(s) ADAPT, " . scalar(@$decl) . " déclaré(s), attendu $EXPECT{$name}{blocks}");
	for my $i (0 .. ($#$blocks > $#$decl ? $#$blocks : $#$decl)) {
		my ($b, $d) = ($blocks->[$i], $decl->[$i]);
		if (!$d) { check(0, "$name : bloc ADAPT non déclaré : $b->{lines}[0]"); next; }
		if (!$b) { check(0, "$name : bloc déclaré $d->{id} absent du module"); next; }
		check(join("\n", @{ $b->{lines} }) eq join("\n", @{ $d->{lines} }) && $b->{code} == $d->{code}, "$d->{id} : bloc identique à sa déclaration, catégorie ($d->{code})");
		check(length($b->{reason}) >= 10, "$d->{id} : raison écrite");
		check($name eq "Volume" ? ($b->{code} <= 3 || $b->{code} == 5) : ($b->{code} == 1 || $b->{code} == 4 || $b->{code} >= 6), "$d->{id} : catégorie permise pour $name");
	}
	my $same = 0;
	for my $i (0 .. $#his) {
		my $ok = defined $out->[$i] && $out->[$i] eq $his[$i];
		$same++ if $ok;
		$checks++;
		if (!$ok) {
			$fails++;
			my $got = $out->[$i] // "<fin>";
			print "  ÉCHEC $name : ligne " . ($i + 1) . " de Clément différente hors des blocs ADAPT :\n    attendu : $his[$i]\n    module  : $got\n" if $fails <= 5;
		}
	}
	check(@$out == @his, "$name : même nombre de lignes après reconstruction (" . scalar(@$out) . " / " . scalar(@his) . ")");
	$sameLines += $same;
	# Auto-contrôle.
	my %mutants = (
		Volume => [
			["hors bloc : clé de la courbe 4.57 → 4.58", qr/\{4\.41,99\},\{4\.57,100\}/, sub { $_[0] =~ s/\{4\.57,100\}/{4.58,100}/ }, "lignes"],
			["hors bloc : avance « lock » 1.76 → 1.77", qr/^ local lead=if variant=="snap"/, sub { $_[0] =~ s/1\.76/1.77/ }, "lignes"],
			["ligne « --| » : table de Clément", qr/^--\| local times=/, sub { $_[0] =~ s/3\.15/3.16/ }, "lignes"],
			["bloc déclaré : recherche du repère changée", qr/^   for _=1,40 do/, sub { $_[0] =~ s/1,40/1,4/ }, "blocs"],
			["bloc déclaré (5) : instant du film décalé", qr/^   kg,k=film\.at\(t-2\.38\+lead\)/, sub { $_[0] =~ s/2\.38/2.39/ }, "blocs"],
			["bloc ajouté non déclaré", qr/^return shape$/, sub { $_[0] = "-- ADAPT L-953 (2) : bloc ajouté sans déclaration\n-- FIN ADAPT\n" . $_[0] }, "blocs"],
		],
		Contacts => [
			["hors bloc : seuil de la coque 22 → 23", qr/e\.X>22/, sub { $_[0] =~ s/e\.X>22/e.X>23/ }, "lignes"],
			["ligne « --| » : nom d'un magasin", qr/^--\|  if id=="Superette"/, sub { $_[0] =~ s/Superette/Superete/ }, "lignes"],
			["bloc déclaré : tag du décor ignoré", qr/GetTagged\(cfg\.DecorTag\)/, sub { $_[0] =~ s/cfg\.DecorTag/"NPCStore"/ }, "blocs"],
			["bloc déclaré (4) : Decor de Clément retiré", qr/^ require\(script\.Parent\.Decor\)/, sub { $_[0] = "" }, "blocs"],
			["bloc déclaré (6) : forceFull ignoré", qr/^  if forceFull~=nil then full=forceFull end/, sub { $_[0] =~ s/full=forceFull/full=false/ }, "blocs"],
			["bloc déclaré (6) : interrupteur Z4 changé", qr/On\("StoreSmashZ4"\)/, sub { $_[0] =~ s/StoreSmashZ4/StoreSmash/ }, "blocs"],
			["bloc déclaré (7) : largeur du magasin changée", qr/^  shell=shell or/, sub { $_[0] =~ s/\.5/.25/ }, "blocs"],
			["ligne « --| » : retour R2", qr/^--\|  return scan,total,all,seen/, sub { $_[0] =~ s/seen/vu/ }, "lignes"],
		],
	);
	for my $m (@{ $mutants{$name} }) {
		my ($label, $re, $edit, $kind) = @$m;
		my @copy = @mod;
		my $hit = 0;
		for my $l (@copy) {
			if (!$hit && $l =~ $re) { $edit->($l); $hit = 1; }
		}
		@copy = map { split /\n/, $_, -1 } @copy;
		my ($o2, $b2) = rebuild(@copy);
		my $red = $kind eq "lignes" ? join("\n", @$o2) ne join("\n", @his) : differs($b2, $decl);
		check($hit && $red, "$name : auto-contrôle ($label) : la comparaison rougit" . ($hit ? "" : " (ligne visée introuvable)"));
	}
}
print "  $sameLines ligne(s) de Clément retrouvées dans src (onze modules tels quels, Volume et Contacts hors blocs)\n";
print "banc l953casse comparaison : $checks vérification(s), $fails échec(s)\n";
exit($fails > 0 ? 1 : 0);
