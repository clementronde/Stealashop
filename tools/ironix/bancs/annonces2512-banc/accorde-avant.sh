#!/usr/bin/env bash
# Accorde la version d'avant (commit BASE) des comparaisons image par image d'annonces2512 et de robbedcards2512.   accorde-avant.sh <src>
# Seuls changements voulus depuis (Clément 25/12, L-1053), posés ici dans la version d'avant : durées et textes en minuscules, la durée
# sous chaque boost même quand elles sont égales. Tout le reste doit rester identique, image par image.
perl -pi -e 's/"%d S"/"%d s"/; s/`\{minutes\} MIN`/`{minutes} min`/; s/`\{hours\} H` else `\{hours\} H \{rest\}`/`{hours} h` else `{hours} h {rest}`/' "$1/client/Controllers/EventTopController.luau"
perl -pi -e 's/STOLEN ITEMS CAN TURN %s/Stolen items can turn %s/' "$1/shared/Config/EventTop.luau"
perl -0777 -pi -e 's/\r//g; s/local same = spec\.Same == true/local same = false/ or die; s/\t\tsetText\(body\.EventTimer, spec\.Time or ""\)\n\t\tpart\(body\.EventTimer, Settings\.PartTime\)\n(?=\t\tlocal lines: \{ BoostLine \} = spec\.Lines or \{\}\n\t\tlocal list)// or die; s/setText\(frame\.BoostName, self:TitleOf\(line\.Look, nil\)\)/setText(frame.BoostName, (string.gsub(string.lower(self:TitleOf(line.Look, nil)), "^%l", string.upper)))/ or die; s/TEXTS\.Mutation, mutation\.Name\)/TEXTS.Mutation, string.lower(mutation.Name))/ or die' "$1/client/Controllers/EventTop/View.luau" || echo "version d'avant pas accordée" > "$1/client/Controllers/EventTop/View.luau"
