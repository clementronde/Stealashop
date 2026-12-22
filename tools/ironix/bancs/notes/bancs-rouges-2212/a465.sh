#!/usr/bin/env bash
# Chevrons montrés dès qu'on porte un objet : seulement pour le retour d'un vol identifié depuis StealReturnChevrons (L-959, Clément 18/12), une seule flèche au tuto depuis SingleGuideArrow (L-933, Clément 16/12). Allumé : banc l959.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a465 a465-banc/run.sh "StealReturnChevrons SingleGuideArrow" "$@"
