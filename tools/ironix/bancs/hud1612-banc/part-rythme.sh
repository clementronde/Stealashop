# Partie rythme + branchement (sourcée par run.sh) : lecture du code (le rythme du tapis n'a pas de faux Roblox à lui ; son tic,
# la boucle du rythme et HudMenuController se lisent comme texte, comme les bancs sonsbulles et tapisrythme).
n=0
k=0
chk() { k=$((k+1)); if grep -qF -- "$3" "$SRC/$2"; then [ "${VERBOSE:-}" = "1" ] && echo "ok    lu : $1"; else echo "ÉCHEC lu : $1"; n=$((n+1)); fi; }
chkn() { k=$((k+1)); if grep -qF -- "$3" "$SRC/$2"; then echo "ÉCHEC lu : $1"; n=$((n+1)); else [ "${VERBOSE:-}" = "1" ] && echo "ok    lu : $1"; fi; }
T=client/Controllers/TreadmillRhythmController.luau
chk "rythme : le tic part à chaque gain du rythme quand l'interrupteur est allumé" $T 'if multiplier > 1 or hudFixesOn() then'
chk "rythme : l'interrupteur est lu par LiveFeatures.On" $T 'pcall(live.On, "HudFixes1612")'
chk "rythme : le tic garde BubbleSounds (même son, même plafond de 12 par seconde)" $T 'if not tickOn() then'
chk "rythme : le tic passe toujours par le plafond (ticker:Allow)" $T 'if not ticker:Allow(now) then'
chk "rythme : le tic se joue dans la boucle des gains du rythme (RhythmPop)" $T '(api.RhythmPop :: any)('
chk "HudMenu : les pastilles de Clément cachées quand les bonus sont déplacés" client/Controllers/HudMenuController.luau 'if moved then'
chk "HudMenu : BonusList lue par EventPills" client/Controllers/HudMenuController.luau 'function HudMenuController.BonusList('
chk "EventPills : pastilles de bonus lues dans HudMenuController" client/Controllers/EventPillsController.luau 'api.BonusList'
chk "Gain : plaque, ancrage de la pièce transparente à la position du remote" client/Controllers/GainController.luau 'anchor.CFrame = CFrame.new(pad.pos :: Vector3)'
chk "Gain : la position vient du 3e argument d'OnCollect" client/Controllers/GainController.luau 'local function onPadCollect(_amount: number?, slot: number?, position: Vector3?)'
chk "Features : HudFixes1612 allumé en PROD (alignement du 17/12 tard)" shared/Config/Features.luau 'HudFixes1612 = true,'
chk "Features : HudFixes1612Dev allumé" shared/Config/Features.luau 'HudFixes1612Dev = true,'
chk "Config : le son du tic des curseurs est celui de L-432" shared/Config/HudFixes1612.luau 'Sound = "UI_SliderTick"'
chk "Config : vitesses 0,9 à 1,15 de L-432" shared/Config/HudFixes1612.luau 'MinSpeed = 0.9, MaxSpeed = 1.15'
total=$((total + k))
failed=$((failed + n))
echo "  rythme et branchement (lu) : $k vérification(s), $n échec(s)"
