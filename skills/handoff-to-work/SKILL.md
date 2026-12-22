---
name: handoff-to-work
description: >-
  Prepare a clean, self-contained handoff prompt for the isolated Work agent when
  the user wants to write to Work systems (create or edit a Notion page, send a
  Slack message, or apply a Work change) from the read-only Personal environment.
  Resolves targets read-only via work_bb, strips personal-only notes, and copies
  the ready-to-paste prompt to the macOS clipboard via pbcopy.
---

# Handoff to Work (Clipboard)

Use this skill whenever the user is in the Personal environment (`ezarp`, which
only has read-only Work access via `work_bb`) and asks to write, update, or
publish something into Work (Notion, Slack, or Work tasks/repos).

Never attempt to mutate Work systems directly from Personal. Instead, do all the
research and drafting here, then copy a paste-ready prompt for the Work agent
straight to the user's clipboard.

## Steps

1. **Resolve the exact Work target (read-only first):**
   - If the user named a Notion page/database, Slack channel/thread, or Work
     project without giving an exact URL/ID, look it up via `work_bb` read-only
     tools (`work_bb__proxy_notion_search`, `work_bb__proxy_notion_fetch`,
     `work_bb__proxy_slack_search_channels`, `work_bb__list_work_projects`).
   - When updating an existing Notion page, fetch it first with
     `work_bb__proxy_notion_fetch` so you know its current headings, structure,
     and exact insertion/replacement point.
   - If multiple candidate targets match and it is ambiguous, ask one short
     clarifying question before copying the handoff.

2. **Sanitize and draft the handoff prompt:**
   - Strip personal-only artifacts that do not belong in Work: local Tana links
     (`[[Title^nodeId]]`, `https://app.tana.inc/...`), personal workspace paths,
     or unrelated personal thoughts. Keep only verified Work references (Slack
     URLs, Notion URLs, PR/issue links) and clean Markdown content.
   - Use this exact structure for the clipboard prompt:

```markdown
## Task
<Create / Update / Append / Reply> on <exact Work target name + verified URL/ID>

## Placement & rules
- Target: <exact Notion page/database URL or Slack channel/thread URL>
- Action: <e.g., append under heading "## Pricing options" / create child page titled "..." / draft reply>
- Approval: Inspect the target first, show a brief summary/diff of what you will change, and wait for my confirmation before writing (unless I reply "ghi luôn" / "apply").
- Do not overwrite unrelated sections.

## Context (optional, 1-4 bullets)
- <verified source links or key constraints>

## Content to write
<final clean Markdown body ready to publish verbatim>
```

3. **Copy to the macOS clipboard (`pbcopy`):**
   - Pipe the prompt into `pbcopy` with UTF-8 locale and verify it landed in the
     clipboard (do not dump secrets into logs):

```sh
LANG=en_US.UTF-8 pbcopy <<'EOF'
<full handoff prompt>
EOF
LANG=en_US.UTF-8 pbpaste | wc -l -c
```

   - If `pbcopy` is unavailable (non-macOS or remote session), output the full
     prompt in a fenced Markdown block in chat instead.

4. **Confirm concisely to the user:**
   - Reply in 2-4 short lines stating:
     - Resolved target (name + clickable Work URL) and planned action.
     - Confirmation that the prompt is copied to the clipboard (`<N> lines`),
       ready to switch to Work BB and press `Cmd+V` -> `Enter`.
   - Do not repeat the entire long body in chat unless the user asks to review
     the draft first or `pbcopy` was unavailable.
