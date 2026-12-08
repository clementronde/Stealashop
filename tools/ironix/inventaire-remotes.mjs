// Inventaire des remotes client -> serveur : portage Node (08/12) de inventaire-remotes.py (chef code, 29/11), même
// sortie, pour les PC sans Python (Node est installé avec VS Code). Lit src/shared/Net/Definitions.luau et cherche dans
// src/server chaque gestionnaire (Net.Server.<Nom>:Connect, aussi (Net.Server :: any).<Nom>:Connect et
// Net.Server["<Nom>"]:Connect). Écrit la partie générée de docs/claude/inventaire-remotes.md, entre les deux marqueurs ;
// le reste du fichier (l'audit de confiance, écrit à la main) est gardé tel quel.
// Usage : node tools/ironix/inventaire-remotes.mjs   (depuis la racine du dépôt)
import fs from "node:fs";
import path from "node:path";

const DEFS = "src/shared/Net/Definitions.luau";
const SERVER = "src/server";
const OUT = "docs/claude/inventaire-remotes.md";
const BEGIN = "<!-- debut genere par tools/ironix/inventaire-remotes.py : ne pas modifier a la main -->";
const END = "<!-- fin genere -->";

const rd = (p) => fs.readFileSync(p, "utf8").replace(/\r\n/g, "\n");
const esc = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");

// Retire les commentaires Luau (-- ... et --[[ ... ]]) hors chaînes simples.
function stripComments(src) {
	const out = [];
	let i = 0;
	const n = src.length;
	while (i < n) {
		const c = src[i];
		if (c === '"' || c === "'") {
			let j = i + 1;
			while (j < n && src[j] !== c) j += src[j] === "\\" ? 2 : 1;
			out.push(src.slice(i, j + 1));
			i = j + 1;
		} else if (c === "`") {
			const j = src.indexOf("`", i + 1);
			out.push(src.slice(i, j + 1));
			i = j + 1;
		} else if (src.startsWith("--[[", i)) {
			const j = src.indexOf("]]", i);
			out.push("\n".repeat((src.slice(i, j).match(/\n/g) || []).length));
			i = j + 2;
		} else if (src.startsWith("--", i)) {
			const j = src.indexOf("\n", i);
			i = j < 0 ? n : j;
		} else {
			out.push(c);
			i += 1;
		}
	}
	return out.join("");
}

const defsSrc = stripComments(rd(DEFS));
const consts = {};
for (const m of defsSrc.matchAll(/local\s+(MAX_[A-Z_]+)\s*=\s*([0-9_.e]+)/g)) consts[m[1]] = m[2];
const helpers = {
	id: "string 1.." + (consts.MAX_ID_LENGTH ?? "?"),
	index: "int 1.." + (consts.MAX_INDEX ?? "?"),
	holdPhase: "string 1..8 (Begin/End/Cancel)",
};
{
	const m = defsSrc.match(/local function holdPhase\(\)[^{]*\{([^}]*)\}/);
	const mx = m && m[1].match(/Max\s*=\s*(\w+)/);
	if (mx) helpers.holdPhase = "string 1.." + (consts[mx[1]] ?? mx[1]) + " (Begin/End/Cancel)";
}
const budgets = {};
for (const b of defsSrc.matchAll(/(\w+)\s*=\s*\{\s*RatePerSecond\s*=\s*([0-9.]+)\s*,\s*Burst\s*=\s*([0-9.]+)\s*\}/g)) budgets[b[1]] = [b[2], b[3]];

// Blocs { ... } de premier niveau dans la table qui s'ouvre à s[start].
function topBlocks(s, start) {
	let depth = 0;
	let cur = null;
	const blocks = [];
	for (let i = start; i < s.length; i++) {
		const c = s[i];
		if (c === "{") {
			depth += 1;
			if (depth === 2) cur = i;
		} else if (c === "}") {
			if (depth === 2) blocks.push(s.slice(cur, i + 1));
			depth -= 1;
			if (depth === 0) break;
		}
	}
	return blocks;
}
const val = (v) => consts[v.trim()] ?? v.trim();
function fmtArg(a) {
	a = a.trim().replace(/,+$/, "").trim();
	const h = a.match(/^(\w+)\(\s*"?(\w*)"?\s*\)$/);
	if (h) return (h[2] || "phase") + " : " + (helpers[h[1]] ?? h[1] + "()");
	const f = {};
	for (const m of a.matchAll(/(\w+)\s*=\s*("[^"]*"|[^,}\s]+)/g)) if (!(m[1] in f)) f[m[1]] = m[2];
	const name = (f.Name ?? "?").replace(/"/g, "");
	const kind = (f.Kind ?? "?").replace(/"/g, "");
	let lo = f.Min;
	const hi = f.Max;
	if (kind === "string" && lo === undefined) lo = "1";
	let bound = "";
	if (lo !== undefined || hi !== undefined) bound = " " + (lo !== undefined ? val(lo) : "") + ".." + (hi !== undefined ? val(hi) : "");
	const opt = f.Optional === "true" ? " (facultatif)" : "";
	return `${name} : ${kind}${bound}${opt}`;
}
function splitArgs(body) {
	const items = [];
	let depth = 0;
	let cur = "";
	for (const c of body) {
		if (c === "(" || c === "{") depth += 1;
		else if (c === ")" || c === "}") depth -= 1;
		if (c === "," && depth === 0) {
			items.push(cur);
			cur = "";
		} else cur += c;
	}
	if (cur.trim()) items.push(cur);
	return items.filter((x) => x.trim());
}

const lst = defsSrc.indexOf("local List");
const remotes = [];
for (const b of topBlocks(defsSrc, defsSrc.indexOf("= {", lst) + 2)) {
	const name = b.match(/Name\s*=\s*"(\w+)"/)[1];
	if (!b.includes("ClientToServer")) continue;
	const am = /Args\s*=\s*\{/.exec(b);
	const i = am.index + am[0].length - 1;
	let depth = 0;
	let j = i;
	for (; j < b.length; j++) {
		depth += b[j] === "{" ? 1 : b[j] === "}" ? -1 : 0;
		if (depth === 0) break;
	}
	const args = splitArgs(b.slice(i + 1, j)).map(fmtArg);
	const rate = b.match(/RatePerSecond\s*=\s*([0-9.]+)/);
	const jitter = b.match(/Jitter\s*=\s*([0-9.]+)/);
	const budget = b.match(/Budget\s*=\s*"(\w+)"/);
	let lim = rate ? rate[1] + "/s" : "aucun";
	if (jitter) lim += " régulier (Jitter " + jitter[1] + ")";
	if (budget) {
		const [r, bu] = budgets[budget[1]] ?? ["?", "?"];
		lim += ` + budget ${budget[1]} (${r}/s, réserve ${bu})`;
	}
	remotes.push([name, args, lim]);
}

// --- gestionnaires côté serveur ---
const files = [];
(function walk(dir) {
	for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
		const p = path.join(dir, e.name).replace(/\\/g, "/");
		if (e.isDirectory()) walk(p);
		else if (e.name.endsWith(".luau")) files.push(p);
	}
})(SERVER);
files.sort();
const connRe = /\(?\s*Net\.Server(?:\s*::\s*any\s*\))?\s*(?:\.(\w+)|\[\s*"(\w+)"\s*\])\s*:\s*Connect\s*\(\s*(function\b|[\w.]+)/g;
const handlers = {};
const indentOf = (l) => l.length - l.replace(/^[\t ]+/, "").length;
for (const p of files) {
	const lines = rd(p).split("\n");
	lines.forEach((ln, idx) => {
		const n = idx + 1;
		if (ln.trimStart().startsWith("--")) return;
		for (const m of ln.matchAll(connRe)) {
			const nm = m[1] || m[2];
			const fn = m[3];
			let where = `${p}:${n}`;
			if (fn !== "function") {
				const k = lines.findIndex((l2) => new RegExp(`^\\s*local\\s+function\\s+${esc(fn)}\\s*\\(`).test(l2) || new RegExp(`^\\s*(local\\s+)?${esc(fn)}\\s*=\\s*function`).test(l2));
				where += k >= 0 ? ` (${fn}, l. ${k + 1})` : ` (${fn})`;
			}
			// conditions qui entourent le Connect : lignes « if … then » moins indentées, en remontant
			let ind = indentOf(ln);
			const conds = [];
			for (let k = n - 2; k >= 0; k--) {
				const l2 = lines[k];
				if (!l2.trim() || l2.trimStart().startsWith("--")) continue;
				const i2 = indentOf(l2);
				if (i2 < ind) {
					const s = l2.trim();
					if (s.startsWith("if ") || s.startsWith("elseif ")) conds.push(s.replace(/\s+then\s*(--.*)?$/, ""));
					else if (s.startsWith("else")) conds.push("else");
					if (s.startsWith("function") || s.startsWith("local function") || s.startsWith("return function") || i2 === 0) break;
					ind = i2;
				}
			}
			if (conds.length) where += " ; sous " + conds.reverse().join(" / ");
			(handlers[nm] ??= []).push(where);
		}
	});
}

// --- écriture ---
const rows = ["| Remote | Arguments (bornes de Definitions) | Débit limité | Gestionnaire (fichier:ligne) |", "| --- | --- | --- | --- |"];
const missing = [];
for (const [name, args, lim] of remotes) {
	const h = handlers[name];
	if (!h) missing.push(name);
	rows.push(`| \`${name}\` | ${args.length ? args.join("<br>") : "(aucun)"} | ${lim} | ${h ? h.map((x) => "`" + x.replace(/\|/g, "/") + "`").join("<br>") : "**aucun trouvé**"} |`);
}
let gen = [
	BEGIN,
	"",
	`${remotes.length} remotes client → serveur dans \`${DEFS}\` ; ${remotes.length - missing.length} ont au moins un gestionnaire dans \`${SERVER}\`.`,
	"« sous … » : conditions `if` qui entourent le `Connect` (un gestionnaire branché seulement si un interrupteur est vrai au démarrage).",
	"Net contrôle nombre, types, bornes et débit ; les règles de jeu restent dans le gestionnaire.",
	"",
	...rows,
];
if (missing.length) gen.push("", "Sans gestionnaire trouvé : " + missing.map((x) => "`" + x + "`").join(", ") + ".");
gen.push("", END);
const genTxt = gen.join("\n");
let out;
if (fs.existsSync(OUT)) {
	const old = rd(OUT);
	out = old.includes(BEGIN) && old.includes(END) ? old.slice(0, old.indexOf(BEGIN)) + genTxt + old.slice(old.indexOf(END) + END.length) : old.replace(/\n+$/, "") + "\n\n" + genTxt + "\n";
} else out = "# Inventaire des remotes client → serveur\n\n" + genTxt + "\n";
fs.writeFileSync(OUT, out, "utf8");
console.log(`${remotes.length} remotes client -> serveur, ${missing.length} sans gestionnaire ; écrit ${OUT}`);
