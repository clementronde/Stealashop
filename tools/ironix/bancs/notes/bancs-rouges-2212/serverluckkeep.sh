#!/usr/bin/env bash
# Une seule famille d'offres de serveur : le faux DataStore de ce banc ne sépare pas les DataStores, Server Cash et Server Speed (RobuxCatalogL950, Cantin 17/12) y liraient
# les crédits de la Server Luck. Allumé, avec leurs propres DataStores et un arrêt de serveur : banc catalogue950.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" serverluckkeep serverluckkeep-banc/run.sh "RobuxCatalogL950" "$@"
