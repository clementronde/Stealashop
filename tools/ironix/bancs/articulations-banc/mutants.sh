#!/usr/bin/env bash
# Mutants du banc articulations (L-1049) : chaque règle retirée d'une copie de src doit faire rougir run.sh.
#   bash mutants.sh [racine du dépôt]     code 0 : tous rougis (src du dépôt n'est jamais touché)
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
R=shared/Ragdoll.luau; F=server/Services/Guard/Flashlight.luau; T=server/Services/TruckEventService.luau
bad=0; n=0
# mutant <règle> <fichier> <texte exact> <remplacement>
mutant() {
	n=$((n + 1))
	rm -rf "$TMP/src"; cp -r "$ROOT/src" "$TMP/src"
	if ! F_="$TMP/src/$2" A_="$3" B_="$4" perl -0777 -e '
		my ($f, $a, $b) = @ENV{qw(F_ A_ B_)}; open(my $h, "<", $f) or die; my $t = <$h>; close $h; $t =~ s/\r//g;
		my $c = () = $t =~ /\Q$a\E/g; exit 3 unless $c == 1; $t =~ s/\Q$a\E/$b/; open($h, ">", $f) or die; print $h $t; close $h;'; then
		echo "  mutant $n ($1) : PAS POSÉ, texte absent ou en double"; bad=$((bad + 1)); return
	fi
	local out line reds
	out=$(bash "$H/run.sh" "$TMP")
	line=$(printf '%s\n' "$out" | tail -1)
	reds=$(printf '%s\n' "$out" | grep -c "ÉCHEC")
	if [ "$reds" -gt 0 ]; then
		echo "  mutant $n ($1) : rougi, $reds échec(s) ; $(printf '%s\n' "$out" | grep -m1 'ÉCHEC' | sed 's/ *ÉCHEC //' | cut -c1-120)"
	else
		echo "  mutant $n ($1) : SURVIT ou banc planté ($line)"; bad=$((bad + 1))
	fi
}
mutant "AnimationConstraint pas coupée" $R $'\tconstraint.Enabled = false\n' ""
mutant "Root et Neck lâchés" $R 'if motor.Name == "Root" or motor.Name == "Neck" then' 'if motor:IsA("Motor6D") and (motor.Name == "Root" or motor.Name == "Neck") then'
mutant "rotule de l'avatar ignorée, une 2e posée" $R 'if not hasSocket(character, part0, part1) then' 'if true then'
mutant "rotule d'épaule rangée dans un Attachment pas reconnue" $R 'attachment:FindFirstAncestorWhichIsA("BasePart")' '(attachment.Parent :: any)'
mutant "sans rotule, rien de posé" $R 'if not hasSocket(character, part0, part1) then' 'if false then'
mutant "rotule éteinte comptée" $R 'inst:IsA("BallSocketConstraint") and inst.Enabled' 'inst:IsA("BallSocketConstraint")'
mutant "articulation déjà coupée rallumée au relevé" $R 'part1 == nil or not constraint.Enabled then' 'part1 == nil then'
mutant "relevé : articulations laissées coupées" $R '(joint.Motor :: any).Enabled = true' 'local _ = joint'
mutant "relevé : rotules oubliées" $R $'\t\t\tmade:Destroy()\n' ""
mutant "relevé : collisions pas rendues" $R 'part.CanCollide = collide' 'local _ = collide'
mutant "angles de la rotule posée" $R 'socket.UpperAngle = settings.UpperAngle' 'socket.UpperAngle = 45'
mutant "Motor6D plus coupé" $R $'\t\tm.Enabled = false\n' ""
mutant "propriétaire réseau" $R '(part :: BasePart):SetNetworkOwner(owner)' 'local _ = owner'
mutant "lampe : AnimationConstraint pas lue" $F 'elseif inst:IsA("AnimationConstraint") then' 'elseif false then'
mutant "lampe : attaches dans l'autre sens" $F 'Offset = a0.CFrame * a1.CFrame:Inverse()' 'Offset = a1.CFrame * a0.CFrame:Inverse()'
mutant "lampe : l'AnimationConstraint passe devant le Motor6D" $F ' and joints[part1] == nil then' ' then'
mutant "lampe : HitPoint loin de la lampe gardé" $F ' and gapTo(torch, tip.WorldPosition) <= c.LensMaxGap then' ' then'
mutant "lampe : HitPoint jamais lu" $F 'gapTo(torch, tip.WorldPosition) <= c.LensMaxGap' 'gapTo(torch, tip.WorldPosition) < 0'
mutant "camion : AnimationConstraint pas lue" $T 'instance:IsA("AnimationConstraint") or instance:IsA("RigidConstraint")' 'instance:IsA("RigidConstraint")'
mutant "camion : accessoire laissé ancré" $T 'instance:IsA("AnimationConstraint") or instance:IsA("RigidConstraint")' 'instance:IsA("AnimationConstraint")'
mutant "camion : Motor6D plus lu" $T 'if instance:IsA("JointInstance") then' 'if instance:IsA("Weld") then'
echo "mutants articulations ($((n - bad)) rougis sur $n) : $n vérification(s), $bad échec(s)"
exit $((bad > 0))
