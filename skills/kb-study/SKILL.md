---
name: kb-study
description: Study, revise, Feynman-explain, and drill Knowledge Base topics in Tana with spaced repetition. Load when the user asks to study a KB topic, continue their study plan, do a Feynman explanation, quiz/dò bài, or check due spaced-repetition reviews.
---

# KB study

Guide the user through mastering Knowledge Base topics in Tana: learn the mental model, rewrite the Tana note cleanly, test understanding with Feynman teach-back, and lock it in with spaced-repetition drills.

Read `writing-style` before drafting or editing any Tana note.

## Workspace & state

- Workspace: `Main` (`NkVEuiebwFdh`).
- **Study Plan**: `2kKkoggxyKuj` (`2. Organize › 🧭 2. Areas › 🛠️ Skills › Knowledge › Study Plan`)
  - Live Search `Due for review`: `clDn8YxlEkQn` (`Next review < tomorrow`)
  - Live Search `All topics`: `qtQ986FsBdp4`
  - Topics list: `EODWiTMLb0r4`
- **`#Study` supertag**: `bH3PxRIuagRB`
  - `Topic`: `NqX7nb8XWgHs` (reference to Resource node)
  - `Stage`: `yhAJH7uShfM_` — options: `1: Learn` (`wxxKjjLjq3QD`), `2: Note` (`ftfSBD1T3Jfe`), `3: Feynman` (`5-zgC2P_46c-`), `4: Drill` (`69gBTcemvJpe`), `Review` (`JJlx_-YkYTWB`)
  - `Interval`: `GGto-v6XupfI` (number, days)
  - `Last reviewed`: `x44j6f5FPm69` (date)
  - `Next review`: `LySCxnMzBfc6` (date)
  - `Weak spots`: `MuDNAviyrPTt` (multi-value plain)
- Read `2kKkoggxyKuj` (or search `hasType: "bH3PxRIuagRB"`) before starting a session so you know the active topic, stage, due reviews, and recorded weak spots.
- If any topic has `Next review <= today`, offer a quick 3-question spaced-repetition drill before starting new material.

## KB note standard (Monetization style)

Apply this standard whenever revising a Resource topic in Tana:

- **One-line plain description**: state what problem the topic solves in plain words. No slogans, no rhythmic 3-part AI-slop phrasing, no em dashes.
- **Visual anchor first**: keep existing diagrams/images, or open with a compact diagram showing how the main parts connect.
- **2 to 4 branches on one mental-model axis**: avoid flat glossary lists. Move out unrelated concerns to their proper domain (as `Control` moved out of `Monetization`).
- **Short natural Viet–Eng mix**: keep crisp English terms/phrases when they scan faster (`record usage`, `rate card`). Avoid wordy Vietnamese translations.
- **Concept pattern**: `Label: short gloss` → core rule or distinction → 1 concrete numeric example when a concept is easy to confuse.
- **Keep out of Resource**: low-level implementation details, stale vendor prices/lists, and empty placeholder nodes (`0` children) for concepts not yet studied.
- **Safe Tana edits**: show a short draft and get approval before rewriting or trashing nodes; preserve node IDs, images, and verified inline references (`[[^NODE_ID]]`); read back after editing to verify links resolve natively.

## 4-stage mastery loop

Run each topic through four stages in order:

```
1. Learn & Map ──▶ 2. Revise Note ──▶ 3. Feynman ──▶ 4. Scenario Drill ──▶ Spaced Repetition
```

1. **Learn & Map**: Read the current Tana branch. Point out gaps, contradictions, and jargon dumps. Explain unclear parts plainly and agree on a 2–4 block mental-model diagram.
2. **Revise Note**: Rewrite the Tana node to match the KB standard above so the user has a clean mental map to review.
3. **Feynman teach-back**: Have the user explain the topic in their own words without looking at Tana (as if explaining to a new teammate). Do not interrupt with lectures; afterward, point out only the exact spots where they hand-waved, mixed concepts, or missed a key link.
4. **Scenario drill (Dò bài)**: Ask 5–7 real-world scenario or contrast questions. Never ask textbook "What is X?" questions. Ask "If case Y happens, what breaks / what do you choose?" and "When is A vs B?". Check answers sharply and log any missed nuances in `Weak spots`.

## Spaced repetition rules

Track per topic: `Topic` (link to Resource node), `Stage` (`1: Learn`, `2: Note`, `3: Feynman`, `4: Drill`, `Review`), `Interval` (days), `Last reviewed`, `Next review`, and `Weak spots`.

- **Interval ladder**: `1d → 3d → 7d → 14d → 30d → 60d`.
- **After Stage 4 (first pass)**: set `Interval = 1d`, `Next review = tomorrow`.
- **On each due review (3 questions, prioritizing `Weak spots` + 1 fresh scenario)**:
  - **Solid** (clear reasoning, no major misses) → advance one step up the ladder; remove resolved items from `Weak spots`.
  - **Shaky** (right conclusion but fuzzy reasoning, or 1 miss) → keep the same interval; record the exact weak spot.
  - **Blank / wrong** → reset interval to `1d`; briefly re-explain and record the weak spot.
- Always update the topic's state in Tana at the end of a session (once the `Study Plan` node exists).

## Automated reminder mode

When triggered by a recurring schedule (`/schedule`), do not lecture:
1. Read `Study Plan` and check today's date (`date +%F`).
2. Find topics with `Next review <= today` (or the next unfinished topic if none are due).
3. Either notify the user directly with the due topic(s) and the first 3 drill questions, or write a compact `Spaced repetition due` block into today's Tana daily note (whichever mode the user configured).
