#!/usr/bin/env bash
# Vigile qui repère le voleur à la prise, en zone 1 : pas de lampe en zone 1 (GuardZoneLight, Cantin 16/12, L-941 : prise = poursuite, sortie = poursuite) ; 1,5 s sans repérage après le film (GuardGraceAfterFilm, Cantin 18/12).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" chaseexit chaseexit-banc/run.sh "GuardGraceAfterFilm GuardZoneLight" "$@"
