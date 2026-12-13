#!/usr/bin/env bash
# Mesure de l'usage des skills, agents et règles (Cantin, 13/12). Hook de Claude Code sur PostToolUse (outils Skill
# et Agent), SubagentStart et InstructionsLoaded : ajoute une ligne JSON par événement dans
# ~/.claude/stealashop-usage-AAAA-MM.jsonl (propre à la machine, hors dépôt), résumé par tools/usage-skills.sh.
#
# Une ligne = date ISO, événement (Skill, Agent, SubagentStart, InstructionsLoaded), nom (skill, type d'agent, ou nom
# du fichier de règle suivi de sa portée), agent_type (sous-agent d'où vient l'appel, si présent), utilisateur git.
# Jamais d'arguments, de prompt, de chemin ni de contenu.
# Rapide : un seul awk, l'utilisateur git est lu dans les fichiers de config sans lancer git. Ne bloque jamais
# (sortie 0 même en erreur) et n'écrit rien sur stdout.
# Essai à la main (faux dossier personnel) :
#   printf '%s' '{"hook_event_name":"SubagentStart","agent_type":"Explore"}' | HOME=/tmp/essai bash .claude/hooks/mesure-usage.sh

awk '
function remplace(x, c, par,    n, p, i, r) {
	n = split(x, p, c); r = p[1]
	for (i = 2; i <= n; i++) r = r par p[i]
	return r
}
# Valeur d une cle, encore echappee comme dans le JSON (sans les guillemets).
function brut(k,    x) {
	x = V[k]
	if (x !~ /^"/) return x
	x = substr(x, 2, length(x) - 2)
	return remplace(remplace(x, "\002", "\\\""), "\001", "\\\\")
}
function json(x) { return remplace(remplace(x, "\\", "\\\\"), "\"", "\\\"") }
# user.name de la section [user] d un fichier de config git (vide si absent).
function nom_git(f,    l, sec, v, r) {
	r = ""
	while ((getline l < f) > 0) {
		sub(/\r$/, "", l)
		if (l ~ /^[ \t]*\[/) { sec = tolower(l); sub(/^[ \t]*\[[ \t]*/, "", sec); sub(/[ \t]*\].*/, "", sec); continue }
		if (sec == "user" && l ~ /^[ \t]*name[ \t]*=/) { v = l; sub(/^[^=]*=[ \t]*/, "", v); sub(/[ \t]+$/, "", v); gsub(/"/, "", v); r = v }
	}
	close(f)
	return r
}
# Fichier de config du depot qui contient dir (worktree compris : .git est alors un fichier « gitdir: »).
function config_depot(dir,    g, l, c) {
	g = dir "/.git"; l = ""
	if ((getline l < g) > 0 && l ~ /^gitdir:/) {
		close(dir "/.git")
		sub(/\r$/, "", l); sub(/^gitdir:[ \t]*/, "", l)
		g = (l ~ /^(\/|[A-Za-z]:)/) ? l : dir "/" l
		if ((getline c < (g "/commondir")) > 0) { sub(/\r$/, "", c); close(g "/commondir"); g = (c ~ /^(\/|[A-Za-z]:)/) ? c : g "/" c }
	} else close(g)
	return g "/config"
}
BEGIN { RS = "^$" }
{
	# JSON aplati jusqu a la profondeur 2 : V["cle"], V["cle.souscle"] (valeurs brutes).
	s = $0
	gsub(/\\\\/, "\001", s); gsub(/\\"/, "\002", s)
	n = patsplit(s, t, /"[^"]*"|[][{},:]|[^][{},:" \t\r\n]+/)
	d = 0; attend_cle = 0
	for (i = 1; i <= n; i++) {
		x = t[i]
		if (x == "{") { d++; obj[d] = 1; cle[d] = ""; attend_cle = 1; continue }
		if (x == "[") { d++; obj[d] = 0; cle[d] = ""; attend_cle = 0; continue }
		if (x == "}" || x == "]") { d--; attend_cle = 0; continue }
		if (x == ",") { attend_cle = obj[d]; continue }
		if (x == ":") { attend_cle = 0; continue }
		if (attend_cle) { cle[d] = substr(x, 2, length(x) - 2); continue }
		if (d == 1) V[cle[1]] = x
		else if (d == 2 && obj[2]) V[cle[1] "." cle[2]] = x
	}
}
END {
	ev = brut("hook_event_name"); outil = brut("tool_name"); appelant = brut("agent_type")
	if (ev == "PostToolUse" && outil == "Skill") { quoi = "Skill"; nom = brut("tool_input.skill"); sub(/^\//, "", nom) }
	else if (ev == "PostToolUse" && (outil == "Agent" || outil == "Task")) { quoi = "Agent"; nom = brut("tool_input.subagent_type"); if (nom == "") nom = "(defaut)" }
	else if (ev == "SubagentStart") { quoi = ev; nom = appelant; appelant = "" }
	else if (ev == "InstructionsLoaded") {
		quoi = ev; nom = brut("file_path"); sub(/.*(\\\\|\/)/, "", nom)
		if (brut("memory_type") != "") nom = nom " (" brut("memory_type") ")"
	}
	else exit 0
	if (nom == "") exit 0
	nom = substr(nom, 1, 120); appelant = substr(appelant, 1, 120)

	RS = "\n"
	home = ENVIRON["HOME"]; if (home == "") home = ENVIRON["USERPROFILE"]
	if (home == "") exit 0
	gsub(/\\/, "/", home)
	xdg = ENVIRON["XDG_CONFIG_HOME"]; if (xdg == "") xdg = home "/.config"
	qui = nom_git(xdg "/git/config")
	if ((v = nom_git(home "/.gitconfig")) != "") qui = v
	dir = ENVIRON["CLAUDE_PROJECT_DIR"]
	if (dir == "") { dir = brut("cwd"); gsub(/\\\\/, "/", dir) }
	if (dir != "" && (v = nom_git(config_depot(dir))) != "") qui = v
	if (qui == "") { c = "git config user.name"; c | getline qui; close(c) }

	date = strftime("%Y-%m-%dT%H:%M:%S%z")
	date = substr(date, 1, length(date) - 2) ":" substr(date, length(date) - 1)
	ligne = "{\"date\":\"" date "\",\"evenement\":\"" quoi "\",\"nom\":\"" nom "\""
	if (appelant != "") ligne = ligne ",\"agent_type\":\"" appelant "\""
	ligne = ligne ",\"utilisateur\":\"" json(qui) "\"}"
	print ligne >> (home "/.claude/stealashop-usage-" strftime("%Y-%m") ".jsonl")
}
' >/dev/null 2>&1
exit 0
