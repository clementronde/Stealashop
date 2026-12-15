// figma_extract.js : lit l'arbre d'un cadre Figma et RENVOIE un JSON (à lancer avec use_figma, lecture seule).
// Mode d'emploi : copier ce fichier dans le champ « code » de use_figma, changer ROOT_ID et PRUNE, lancer.
// Le résultat (objet) est enregistré tel quel par l'outil ; le convertisseur Python le lit (f2r_convert.py).
// Rien n'est écrit dans Figma. Les nombres sont arrondis à 3 décimales. Les valeurs par défaut sont omises.

const ROOT_ID = "1085:4549"; // Daily 844 v20
// Noms de calques dont on garde le nœud (nom, boîte) mais pas le contenu : pages cachées qui ne font pas partie de l'écran visé.
const PRUNE = ["PlaytimePage", "GiftPage"];
const D = 3;

const r = (v) => Math.round(v * 10 ** D) / 10 ** D;
const h2 = (v) => Math.round(Math.max(0, Math.min(1, v)) * 255).toString(16).padStart(2, "0");
const hex = (c) => "#" + h2(c.r) + h2(c.g) + h2(c.b);

// matrices affines [[a,b,tx],[c,d,ty]] : x' = a x + b y + tx ; y' = c x + d y + ty
const mul = (A, B) => [
  [A[0][0] * B[0][0] + A[0][1] * B[1][0], A[0][0] * B[0][1] + A[0][1] * B[1][1], A[0][0] * B[0][2] + A[0][1] * B[1][2] + A[0][2]],
  [A[1][0] * B[0][0] + A[1][1] * B[1][0], A[1][0] * B[0][1] + A[1][1] * B[1][1], A[1][0] * B[0][2] + A[1][1] * B[1][2] + A[1][2]],
];
const inv = (M) => {
  const det = M[0][0] * M[1][1] - M[0][1] * M[1][0] || 1e-9;
  const a = M[1][1] / det, b = -M[0][1] / det, c = -M[1][0] / det, d = M[0][0] / det;
  return [[a, b, -(a * M[0][2] + b * M[1][2])], [c, d, -(c * M[0][2] + d * M[1][2])]];
};
const apply = (M, x, y) => [M[0][0] * x + M[0][1] * y + M[0][2], M[1][0] * x + M[1][1] * y + M[1][2]];

const stats = { nodes: 0, types: {}, fillTypes: {}, blend: {}, effects: {}, fonts: {}, strokeAlign: {}, masks: 0, flips: 0, rotated: 0 };
const images = {}; // hash -> { id, name, w, h, count }
const warnings = [];

function paintsOf(list, nodeName) {
  const out = [];
  if (!list || list === figma.mixed) return out;
  for (const p of list) {
    if (p.visible === false) continue;
    stats.fillTypes[p.type] = (stats.fillTypes[p.type] || 0) + 1;
    const o = { a: r(p.opacity === undefined ? 1 : p.opacity) };
    if (p.blendMode && p.blendMode !== "NORMAL" && p.blendMode !== "PASS_THROUGH") {
      o.bm = p.blendMode;
      stats.blend[p.blendMode] = (stats.blend[p.blendMode] || 0) + 1;
    }
    if (p.type === "SOLID") {
      o.t = "solid"; o.c = hex(p.color);
    } else if (p.type.startsWith("GRADIENT_")) {
      o.t = p.type.slice(9).toLowerCase(); // linear, radial, angular, diamond
      o.stops = p.gradientStops.map((s) => ({ p: r(s.position), c: hex(s.color), a: r(s.color.a === undefined ? 1 : s.color.a) }));
      const g = inv(p.gradientTransform); // espace du dégradé -> boîte normalisée (0..1)
      const s0 = apply(g, 0, 0.5), s1 = apply(g, 1, 0.5), c0 = apply(g, 0.5, 0.5), e1 = apply(g, 1, 0.5), e2 = apply(g, 0.5, 1);
      o.from = [r(s0[0]), r(s0[1])]; o.to = [r(s1[0]), r(s1[1])];
      o.ctr = [r(c0[0]), r(c0[1])]; o.ex = [r(e1[0]), r(e1[1])]; o.ey = [r(e2[0]), r(e2[1])];
    } else if (p.type === "IMAGE") {
      o.t = "image"; o.hash = p.imageHash; o.scale = p.scaleMode;
      if (p.scalingFactor !== undefined && p.scaleMode === "TILE") o.sf = r(p.scalingFactor); // TILE : échelle de la tuile
      if (p.rotation) o.irot = r(p.rotation);
      if (p.filters && Object.values(p.filters).some((v) => v)) o.filters = p.filters; // seulement si un filtre est actif
      if (!images[p.imageHash]) images[p.imageHash] = { first: nodeName, count: 0 };
      images[p.imageHash].count++;
    } else {
      o.t = "other:" + p.type;
    }
    out.push(o);
  }
  return out;
}

function strokeOf(n) {
  const paints = paintsOf(n.strokes, n.name);
  if (!paints.length) return null;
  let w = n.strokeWeight;
  if (w === figma.mixed) w = Math.max(n.strokeTopWeight || 0, n.strokeBottomWeight || 0, n.strokeLeftWeight || 0, n.strokeRightWeight || 0);
  if (!w) return null;
  stats.strokeAlign[n.strokeAlign] = (stats.strokeAlign[n.strokeAlign] || 0) + 1;
  const s = { paints, w: r(w), align: n.strokeAlign };
  if (n.dashPattern && n.dashPattern.length) s.dash = n.dashPattern;
  if (n.strokeJoin && n.strokeJoin !== "MITER") s.join = n.strokeJoin;
  return s;
}

function effectsOf(n) {
  const out = [];
  for (const e of n.effects || []) {
    if (e.visible === false) continue;
    stats.effects[e.type] = (stats.effects[e.type] || 0) + 1;
    if (e.type === "DROP_SHADOW" || e.type === "INNER_SHADOW") {
      out.push({ t: e.type === "DROP_SHADOW" ? "drop" : "inner", c: hex(e.color), a: r(e.color.a), ox: r(e.offset.x), oy: r(e.offset.y), blur: r(e.radius), spread: r(e.spread || 0) });
    } else {
      out.push({ t: e.type.toLowerCase(), blur: r(e.radius) });
    }
  }
  return out;
}

function radiusOf(n) {
  if (n.type === "ELLIPSE") return "ellipse";
  if (!("cornerRadius" in n)) return undefined;
  if (n.cornerRadius === figma.mixed) return [r(n.topLeftRadius), r(n.topRightRadius), r(n.bottomRightRadius), r(n.bottomLeftRadius)];
  return n.cornerRadius ? r(n.cornerRadius) : undefined;
}

function textOf(n) {
  const segs = n.getStyledTextSegments(["fontName", "fontSize", "fontWeight", "lineHeight", "letterSpacing", "fills", "textCase", "textDecoration"]);
  const out = {
    chars: n.characters, ha: n.textAlignHorizontal, va: n.textAlignVertical, auto: n.textAutoResize,
    segs: segs.map((s) => {
      const key = s.fontName.family + " " + s.fontName.style;
      stats.fonts[key] = (stats.fonts[key] || 0) + 1;
      const o = { s: s.characters, font: s.fontName.family, style: s.fontName.style, size: r(s.fontSize), fills: paintsOf(s.fills, n.name) };
      if (s.lineHeight && s.lineHeight.unit !== "AUTO") o.lh = { u: s.lineHeight.unit === "PIXELS" ? "px" : "%", v: r(s.lineHeight.value) };
      if (s.letterSpacing && s.letterSpacing.value) o.ls = { u: s.letterSpacing.unit === "PIXELS" ? "px" : "%", v: r(s.letterSpacing.value) };
      if (s.textCase && s.textCase !== "ORIGINAL") o.case = s.textCase;
      if (s.textDecoration && s.textDecoration !== "NONE") o.deco = s.textDecoration;
      return o;
    }),
  };
  if (n.maxLines) out.maxLines = n.maxLines;
  return out;
}

const VECTORISH = new Set(["VECTOR", "STAR", "POLYGON", "LINE", "BOOLEAN_OPERATION"]);

function ser(n, pAbs, pruneChildren) {
  stats.nodes++;
  stats.types[n.type] = (stats.types[n.type] || 0) + 1;
  const rel = mul(inv(pAbs), n.absoluteTransform);
  const o = { id: n.id, name: n.name, type: n.type };
  o.x = r(rel[0][2]); o.y = r(rel[1][2]); o.w = r(n.width); o.h = r(n.height);
  const rot = (Math.atan2(-rel[1][0], rel[0][0]) * 180) / Math.PI;
  if (Math.abs(rot) > 0.01) { o.rot = r(rot); stats.rotated++; }
  if (rel[0][0] * rel[1][1] - rel[0][1] * rel[1][0] < 0) { o.flip = true; stats.flips++; }
  if (n.visible === false) o.hidden = true;
  // contraintes (14/12) : seulement si elles ne sont pas MIN/MIN ; lues par f2r_plan pour les enfants directs de l'écran (ancrage droite, bas, centre)
  if (n.constraints) { if (n.constraints.horizontal !== "MIN") o.ch = n.constraints.horizontal; if (n.constraints.vertical !== "MIN") o.cv = n.constraints.vertical; }
  if (n.opacity !== undefined && n.opacity !== 1) o.op = r(n.opacity);
  if (n.blendMode && n.blendMode !== "NORMAL" && n.blendMode !== "PASS_THROUGH") { o.bm = n.blendMode; stats.blend[n.blendMode] = (stats.blend[n.blendMode] || 0) + 1; }
  if (n.isMask) { o.mask = true; stats.masks++; }
  if ("clipsContent" in n && n.clipsContent && n.type !== "GROUP") o.clip = true;

  if (n.type !== "TEXT") {
    const f = paintsOf(n.fills, n.name);
    if (f.length) o.fills = f;
  }
  const st = strokeOf(n);
  if (st) o.stroke = st;
  const rad = radiusOf(n);
  if (rad !== undefined) o.radius = rad;
  const fx = effectsOf(n);
  if (fx.length) o.fx = fx;
  if (n.type === "TEXT") o.text = textOf(n);
  if (n.type === "STAR") o.points = n.pointCount;
  if (VECTORISH.has(n.type)) o.vector = true; // non dessinable en Roblox : voir README, à exporter en image

  if ("children" in n && !pruneChildren) {
    const skip = PRUNE.includes(n.name);
    if (skip) o.pruned = true;
    else {
      const kids = [];
      for (const c of n.children) kids.push(ser(c, n.absoluteTransform, false));
      if (kids.length) o.children = kids;
    }
  }
  return o;
}

const root = await figma.getNodeByIdAsync(ROOT_ID);
let page = root;
while (page.parent && page.type !== "PAGE") page = page.parent;
if (page.type === "PAGE") await figma.setCurrentPageAsync(page); // les pages se chargent à la demande
const tree = ser(root, root.absoluteTransform, false);
// images : un nœud porteur par hash, pour exporter l'image (get_screenshot de ce nœud)
const holders = {};
(function walk(o) {
  for (const f of o.fills || []) if (f.t === "image" && !holders[f.hash]) holders[f.hash] = { id: o.id, name: o.name, w: o.w, h: o.h };
  for (const c of o.children || []) walk(c);
})(tree);
for (const h of Object.keys(images)) Object.assign(images[h], holders[h] || {});
// taille d'origine de l'image (le PNG exporté peut être réduit) : à copier dans data/image_orig_sizes.json (clé = 8 premiers caractères du hash)
for (const h of Object.keys(images)) { try { const s = await figma.getImageByHash(h).getSizeAsync(); images[h].iw = s.width; images[h].ih = s.height; } catch (e) {} }
const result = { meta: { file: figma.fileKey || null, rootId: ROOT_ID, name: root.name, w: r(root.width), h: r(root.height), prune: PRUNE }, stats, images, tree };
// use_figma refuse un retour de plus de 64000 octets : couper l'écran avec PRUNE (un onglet à la fois)
const size = JSON.stringify(result).length;
if (size > 62000) throw new Error("JSON trop gros (" + size + " octets) : ajouter des pages à PRUNE");
result.meta.bytes = size;
return result;
