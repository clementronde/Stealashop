#!/usr/bin/env bash
# Banc articulations (L-1049, 24/12) : la chute, le relevé et la lampe des vigiles, que le corps ait des Motor6D ou des
# AnimationConstraint. Vrai : BatService (Fling, knockDown, standUp), Guard/CatchRagdoll, Guard/Flashlight, Guard/Switch et tout
# shared/ (Ragdoll, RagdollCap, Config). Bouchons : services voisins (comme a503). Faux Roblox : notes/a315-banc/stubs.luau
# complété ici (AnimationConstraint, NoCollisionConstraint, Attachment rangé dans un Attachment, FindFirstAncestorWhichIsA,
# ServerStorage).
# Rigs R15 à 15 articulations, noms, attaches et contraintes relevés sur NPC_Police du DEV (24/12). Le faux Roblox n'a pas de
# physique des membres : « mou » = plus aucun lien rigide allumé entre les deux pièces et exactement une rotule allumée.
#   bash run.sh [racine du dépôt]     VERBOSE=1 : toutes les lignes ; mutants : mutants.sh
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
SRC="$ROOT/src"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
FILES="server/Services/BatService.luau server/Services/Guard/CatchRagdoll.luau server/Services/Guard/Flashlight.luau server/Services/Guard/Switch.luau"
OUT="$TMP/run.luau"
tr -d '\r' < "$H/../notes/a315-banc/stubs.luau" | perl -0777 -pe '
	my $n = 0;
	$n += s/(\n\tBallSocketConstraint = \{ "Constraint" \},)/$1\n\tAnimationConstraint = { "Constraint" },/;
	$n += s/(\nlocal PROPS = \{)/$1\n\tAnimationConstraint = function()\n\t\treturn { Attachment0 = NONE, Attachment1 = NONE, Enabled = true, IsKinematic = true, Transform = CFrame.identity }\n\tend,\n\tNoCollisionConstraint = function()\n\t\treturn { Part0 = NONE, Part1 = NONE, Enabled = true }\n\tend,/;
	$n += s/(TwistUpperAngle = 45, Enabled = true)/$1, MaxFrictionTorque = 0/;
	$n += s/(BottomSurface = Enum.SurfaceType.Smooth,)/$1\n\t\tShape = Enum.PartType.Block,/;
	$n += s/(\n\t\treturn rawget\(parent, "_props"\).CFrame\n\tend)(\n\treturn CFrame.identity\nend)/$1\n\tif parent and isA(parent, "Attachment") then\n\t\treturn attachmentParentCFrame(parent) * rawget(parent, "_props").CFrame\n\tend$2\nfunction Methods.FindFirstAncestorWhichIsA(self, class)\n\tlocal inst = rawget(self, "_parent")\n\twhile inst do\n\t\tif isA(inst, class) then\n\t\t\treturn inst\n\t\tend\n\t\tinst = rawget(inst, "_parent")\n\tend\n\treturn nil\nend/;
	$n += s/(\n\t\tReplicatedStorage = ReplicatedStorage,)/$1\n\t\tServerStorage = folder(nil, "ServerStorage"),/;
	die "stubs : $n compléments posés sur 6\n" unless $n == 6;
' > "$OUT" || { echo "banc articulations : faux Roblox pas complété"; exit 1; }
(cd "$SRC" && { find shared -name '*.luau'; for f in $FILES; do echo "$f"; done; } | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }' >> "$OUT"
tr -d '\r' < "$H/tests.luau" >> "$OUT"
out=$(timeout 300 "$HOME/.rokit/bin/luau.exe" "$(cygpath -w "$OUT")" 2>&1)
line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc articulations : arrêté avant la fin (erreur ci-dessus)"; exit 1; fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|^==|^--|^  mesure" || true; fi
echo "banc articulations (L-1049) : $line"
case "$line" in *" 0 échec(s)") exit 0 ;; *) exit 1 ;; esac
