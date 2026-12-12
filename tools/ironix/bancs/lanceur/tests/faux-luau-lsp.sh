#!/usr/bin/env bash
# Faux luau-lsp (13/12) pour rejouer.sh : « analyze » plante avec le code FAUX_LSP_CODE (139 par défaut ; 124 = analyse coupée
# par le délai) et n'écrit aucune erreur de type : l'ancien typecheck y lisait « 0 erreurs ».
case "${1:-}" in
	--version) echo "faux-luau-lsp 0.0" ;;
	analyze) echo "Segmentation fault (faux luau-lsp)" >&2; exit "${FAUX_LSP_CODE:-139}" ;;
esac
