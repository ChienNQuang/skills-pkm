---
name: tana-organize
description: File, capture, and organize notes into the user's Tana knowledge graph (PARA + CODE). Use whenever writing, capturing, organizing, tagging, filing, moving, or creating nodes in Tana — including Daily notes, Work logs, and missing durable entity nodes (people, projects, tasks, decisions, concepts). Covers where each kind of note belongs, when a supertag is warranted, how to resolve or create missing entities by mirroring existing siblings and tag schemas, how to choose a parent so siblings share one axis, and how to move content while keeping daily-note references.
compatibility: Pi with Codemode and the local Tana MCP.
---

# Tana organize

Place each note where the user's existing tree says it belongs. Read the tree before you suggest anything. Follow the conventions below. Do not invent a new system.

## The tree

Workspace `Main` (`NkVEuiebwFdh`). These IDs were verified on 2026-12-11. Before you rely on an ID, read its node and check the name.

| Node | ID | Holds |
|---|---|---|
| Daily notes | `j4YS-Lk10m1O` | Capture. Drafts made during the day. |
| 1. Capture › Fleeting | `z8zRnrban_e8` | Raw notes that have no home yet |
| 1. Capture › Fleeting › INDEX | `0LNdgzFjqdBR` | Dump spot "until I've figured out where to organize something" |
| 2. Organize › 1. Project | `YRX_rXD6rWbu` | `#Project` nodes. `Big Picture` lists the active ones. |
| 2. Organize › 🧭 2. Areas | `YxzHwqt2aGsK` | `#Area` hierarchy: Self, People, Work, Skills, Life |
| 2. Organize › 📚 3. Resource | `XYZgDLOS3fbR` | Reusable knowledge, filed by domain |
| 2. Organize › 📦 4. Archive | `69BHErtYpjhs` | Finished or inactive material |
| 2. Organize › ✅ 5. Tasks | `WWqXtYUiUii2` | Task views |
| 3. Distill › Evergreen notes | `kuy9joVIyJhz` | Distilled insights with claim titles |
| Resource › ❓ Don't Know Where to Put | `v2LnXVqjNuCp` | Last resort |
| Resource › 🔖 People & Sources | `S5z1ICSQb9h1` | Authors, sites and channels the user cites repeatedly |
| Library › Missing Nodes for the Obsidian sync | `JP-9S_xjFZx2` | Empty link targets left by the Obsidian import. Reuse them before creating a duplicate. |

Resource domains: 🤖 AI, 💻 Computer Science, 📊 Data, 🗄️ Database, 🧮 Math, 🌐 Networking, 🏛️ Philosophy, 🛡️ Security, ⚙️ Software Engineering, 📈 Trading, plus the two fallbacks.

## Tags: only for things with state or action

- The user tags nodes that have a lifecycle or need action: `#Project`, `#Task`, `#Decision`, `#Area`, `#Person`, `#Connection`.
- **Knowledge is untagged.** A concept is a plain node placed in the Resource taxonomy, such as `CQRS` or `B-tree`. Don't propose `#Concept`, `#Lesson`, `#Topic` or similar tags.
- Only propose a new tag when you can name the fields and the views or searches that would use them, and no existing tag fits. Even then, ask first.
- `#Decision` (`NAfGIpzxsinZ`) is a summary surface for a consideration. Fill Status and **Belongs to** (a Project or Area). Put the full reasoning in the body, or link to the Notion page that holds it.

## Choose the parent: siblings share one axis

Before placing a node, name the question its future siblings answer. Place it only if it answers the same question.

- **Resource top level = discipline or business domain.** `📈 Trading` is the precedent for a business domain.
- **Children of a domain follow that domain's own axis.**
  - Software Engineering splits by area of SE work: Analysis & Architecture, Development, Operations & Infrastructure, Quality & Test, Management, Support & Customer-facing. It also has topic groups: `Data & AI` and `Networks & Security` hold references to top-level domains, and `SaaS` holds topics directly.
  - Security splits by Foundations / Blue Team / Red Team.
  - A new topic needs its own axis inside. `SE › SaaS › Monetization` splits into Commercial model / Pipeline / Control / Vendors & integration.
- **A large topic either lives at the top level with a reference from its discipline** (Data, AI, Networking, Security), **or directly inside a topic group under the discipline** (`SE › SaaS`, the building blocks every SaaS product needs). Present both options and let the user choose; they framed Monetization as an SE topic.
- **Check the name against established usage.** For example, FinOps means managing your own technology spend, not billing customers, so billing went under Monetization.
- **A cross-domain pattern lives in one place.** Other notes reference it. For example, double-entry ledger, two-phase transfer and idempotency go in `Analysis & Architecture`, and counter vs gauge goes in `Observability › Metrics`. Billing nodes then reference them inline.
- Search for an existing node first: `search_nodes` by name, then check the Library orphans. If two nodes have the same name, point it out (e.g. two `Concepts` nodes under CS Foundations, two `AI Billing #Project` nodes) and don't create a third.

## Where each kind of note goes

| Kind of note | Home |
|---|---|
| A reusable concept or definition | A plain node in the matching Resource domain. Parent line: a one-sentence definition. Children: distinctions, examples, pitfalls, sources. |
| A distilled insight or lesson | An evergreen note under `3. Distill › Evergreen notes`. Title it with the claim itself, e.g. "Billing state comes from facts, never vendor projections". |
| A lesson from a specific project | The evergreen note above, plus a `Lessons` branch in the project that references it |
| A decision, open or closed | A `#Decision` node inside the task or project it serves, with Belongs to set to the project or area. Use Status Open while research is pending, and link the full consideration (often a Notion page). |
| A fact, open question or prep list for one project | Inside that `#Project` or `#Task` |
| A source | Under the claim it supports. Add it to People & Sources only if the user cites that author or site repeatedly. |
| Unclear | INDEX or ❓ Don't Know Where to Put. Say so; don't force a home. |

## Workflow

1. **Read & resolve canonically first.** Read the source note and resolve recurring entities (projects, tasks, people, decisions, concepts) via `tana_hot_index` and `search_nodes`, checking `tags`, `breadcrumb`, and `Library › Missing Nodes` (`JP-9S_xjFZx2`) to avoid duplicates or drafts. When an existing `#Project` or topic node may hold inline backlinks (`linksTo` can miss them), run `tana-references` before deciding placement or links. Read candidate parents with `get_children` (`limit` and `offset` required) and `read_node` at depth 2–3. If you haven't read the target branch, say so; don't guess.
2. **Create missing durable entities by example.** For a recurring entity that genuinely does not exist yet and is unambiguous, inspect existing siblings (`get_children`) and supertag schemas (`get_tag_schema`) in the matching branch so you mirror the workspace's exact placement, supertag (state/action only; knowledge stays untagged), and fields — create it, upsert into `tana_hot_index`, and link `[[Title^nodeId]]`. Ask briefly only if a near-match is ambiguous.
3. **Propose a placement map for structural moves.** For reorganizing existing branches, give the target path and the axis it shares with its siblings, flag duplicates/orphans, and wait for approval.
4. **Move, don't copy.** For content drafted in a daily note, use `move_node` with `keepSourceReference: true`. The daily note keeps a reference, and the content lives in one place.
5. **Create containers only as needed.** Make a new domain or subgroup only when the approved map requires it. Match the sibling naming style (emoji prefix at Resource top level, sentence case below).
6. **Link inline.** Following the `writing-style` skill, reference related concepts, projects and people inline with verified node IDs.
7. **Verify.** Read back each changed branch. Check the hierarchy, that the daily-note references resolve, and that nothing was left behind or duplicated. Report what moved where.

Never trash or merge nodes without explicit approval. When content moves, preserve node IDs, fields and order.

## Read the tree in Codemode

```js
const ids = { resource: "XYZgDLOS3fbR", areas: "YxzHwqt2aGsK", distill: "ChjgP4F9PjcA" };
const kids = async id => JSON.parse((await tools.mcp__tana_local__get_children({ nodeId: id, limit: 50, offset: 0 })).content[0].text).children;
const out = [];
for (const d of await kids(ids.resource)) {
  const sub = await kids(d.id);
  out.push(`${d.name} [${d.id}]: ${sub.map(s => `${s.name} (${s.childCount})`).join(" | ")}`);
}
return out.join("\n");
```
