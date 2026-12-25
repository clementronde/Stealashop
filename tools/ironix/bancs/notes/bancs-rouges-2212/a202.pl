# Plus de retour au rayon après trois captures (Chase.ReturnToShelfAfterCatches = 0, Cantin 25/12 : « l'item à chaque fois il tombe par
# terre ») : R12 attend l'objet au sol la troisième fois aussi, avec son poids, et rien sur le rayon.
if (s/\ncheck\(waitFor\(function\(\)\n\tlocal it = itemAt\(STORE_A, 6\)\n[^\n]*\nend, 10\), "R12 après la 3e capture[^\n]*\n/\ndo\n\tlocal _, last = lastDropOf()\n\tcheck(last ~= nil and last.Weight == 500, "R12 au sol après la 3e capture aussi, Weight 500")\n\tadvance(5)\n\tlocal it = itemAt(STORE_A, 6)\n\tcheck(it == nil or it:GetAttribute("Weight") ~= 500, "R12 l'objet ne revient pas sur le rayon 6")\nend\n/) {
	open(my $o, ">>", $ENV{PATCH_OK});
}
