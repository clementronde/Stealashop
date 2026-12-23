#!/usr/bin/env bash
# C9 : angle des rayons remis à 0 à chaque tour ; il tourne en continu depuis SmallScreens2212 (L-337, 22/12) : 349° au lieu de −11°, la même image. Allumé : banc petitsecrans.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a209 a438-bancs/e/a209.sh "SmallScreens2212" "$@"
