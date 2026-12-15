# Compte, jour par jour, les commandes de sous-agents refusées par la garde des worktrees de Claude Code
# (« This agent is isolated in the worktree … »), pour mesurer l'effet de la consigne « reste dans ton worktree »
# ajoutée aux briefs le 15/12 au soir (1re mesure : 449 refus dans 210 agents du 01 au 15/12,
# docs/claude/notes/2026-12-15_perf-agents.md). Lecture seule.
#   py -I tools/ironix/mesure-refus-worktree.py [depuis AAAA-MM-JJ]
import glob, json, os, sys, collections, datetime

MOTIF = "is isolated in the worktree"
racine = os.path.expanduser("~/.claude/projects/C--StealAShop")
depuis = sys.argv[1] if len(sys.argv) > 1 else "2026-12-01"

refus = collections.Counter()
agents_refus = collections.defaultdict(set)
agents_total = collections.defaultdict(set)
for chemin in glob.glob(os.path.join(racine, "**", "subagents", "**", "*.jsonl"), recursive=True):
    agent = os.path.basename(chemin)
    with open(chemin, encoding="utf-8", errors="replace") as f:
        for ligne in f:
            try:
                o = json.loads(ligne)
            except ValueError:
                continue
            jour = (o.get("timestamp") or "")[:10]
            if not jour or jour < depuis:
                continue
            agents_total[jour].add(agent)
            if MOTIF in ligne and '"tool_result"' in ligne:
                refus[jour] += 1
                agents_refus[jour].add(agent)

print("jour        refus  agents_touchés / agents")
for jour in sorted(agents_total):
    print(f"{jour}  {refus[jour]:5d}  {len(agents_refus[jour]):4d} / {len(agents_total[jour])}")
print(f"total       {sum(refus.values()):5d}")
