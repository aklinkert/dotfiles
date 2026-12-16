---
name: deck-cold-review
description: Quality gate for slides, decks, HTML artifacts and documents meant for other people. Use AUTOMATICALLY before showing, publishing or uploading any deck, slide, presentation, artifact page, one-pager, briefing or report to the user or anyone else, and whenever the user says "review the slides", "roast the deck", "QA the deck", "cold review", "is this understandable", "Folien prüfen". Runs an author self-challenge per slide, then a fresh isolated Opus session that sees only the deliverable and roasts it. The verdict never blocks publishing; it is reported with each version.
---

# Deck cold review

A deck is finished when a stranger understands it, not when the author does. The author cannot judge this: they know the background. So the check is done by a fresh Opus session that has no project knowledge and sees only the rendered deliverable.

Gate rule (corrected by Alex, 2026-12-13): the verdict does NOT block upload or publishing. Run the review before handing a version over, fix what you can, then publish or upload as the task requires and report the verdict and the open BLOCKERs with it. Update the published artifact (and the repo copy) after EVERY round, so the latest version is always live.

Strictness (decided by Alex, 2026-12-13): only BLOCKERs fail a slide. A BLOCKER is a contradiction between slides, a wrong or misleading claim, a message the reader cannot state or gets wrong, an ambiguity that stops a decision, or a term that blocks understanding and is not in the audience brief. Density, order, title wording, merely unexplained terms and "could be cut" are WARN: fix them when cheap, they never fail the gate. On appendix slides only contradictions and wrong numbers are BLOCKERs. Mark appendix slides visibly ("Anhang"/"Appendix" in the kicker).

Convergence (decided by Alex, 2026-12-13, after 12 rounds that never converged because each fresh reviewer found new taste points and each fix created new cross-slide drift):
- Round 1 is a full cold review. Rounds 2 and later are regression rounds: pass the previous BLOCKER list plus your changelog (`prior-file`). The reviewer still sees only the rendered deck. Every third round, and the final round, is a full cold review again.
- Stop rule: stop when two rounds in a row have no BLOCKER, or after 5 rounds. Hand the remaining BLOCKERs to the user as a short decision list; do not keep rewriting.
- Legal and regulatory statements (reporting duties, deadlines, liability) are not the author's to assess. Write only the fact and the ask ("Meldepflicht heute prüfen lassen"), and use wording the user or their legal contact supplies. Never iterate on legal wording to satisfy the reviewer.
- A BLOCKER that needs a fact or decision only the user has goes to the user at once, not into another round.

## Step 1: Author self-challenge (before any review)

For every slide, write down in the scratchpad:

1. **Message**: the one sentence the audience must take away. If you need two sentences, split the slide. If you have none, cut the slide.
2. **Title = message**: the title states that sentence as a claim, not a topic ("Agents take the routine work off line 3", not "AI enablement").
3. **Question it answers** for this audience, and why they care now.
4. **Every element** (table row, box, bullet) supports the message. Remove the rest. Move detail to the appendix.
5. **Terms**: every abbreviation, ID, code name and person is explained on the slide or in its footnote. Internal item codes (G1, S3, AP12, ticket numbers) do not carry meaning: replace them with words, keep the code only in brackets if the audience uses it.
6. **Consistency**: dates, numbers and names match across slides. Keep every date, count, owner and decision number in ONE facts table in the generator and reference it from the slides, never retype it. Before each review, grep the rendered text for each fact and fix drift: most contradictions are date or count drift a script finds for free.
7. **Size**: the main part carries only what the meeting needs to decide (aim for at most 8–10 slides); everything else goes to the appendix. Every cross-reference is a future contradiction.

Then check the storyline: can the slide titles, read alone in order, tell the whole story and end in the ask?

## Step 2: Build the review package

Make a new empty directory per round, e.g. `<scratchpad>/coldreview/r<N>/`. Put ONLY the deliverable in it:

- Decks and HTML pages: render each slide or screen to `slide-NN.png` (headless Chromium, light mode, real slide size). Use the rendered PNGs, not the source HTML: the reviewer must see what the audience sees.
- Documents: the exported file (`.md`, `.pdf`) and nothing else.

Never put speaker notes, companion notes, source data, earlier reviews or your intended message into the package.

## Step 3: Run the cold review

```bash
~/.claude/skills/deck-cold-review/scripts/cold-review.sh <package-dir> "<audience in one sentence>" [brief-file] [prior-file]
```

Describe the audience generically (roles, industry, purpose). Write a `brief-file` (outside the package) with what the audience already knows: their own programmes, systems, people and contracts, in neutral words. It removes false "undefined term" findings. Never put your conclusions, intended messages or arguments into it. In a regression round add `prior-file`: the previous BLOCKERs, one per line, each with what you changed.

The script starts `claude -p --model opus` in the package directory with only the Read tool, no MCP servers, no hooks and no session persistence. Reads outside the directory are denied in `-p` mode. It writes `REVIEW.md` into the package and prints the `VERDICT:` line. Run it in the background; it takes a few minutes.

Use a **new** session every round. Never resume a reviewer. In regression rounds it gets only the BLOCKER list and your changelog, never the full previous review.

## Step 4: Fix and repeat

- Read the whole `REVIEW.md`. Compare the reviewer's "message as I understood it" with your Step 1 message for each slide. A mismatch is a FAIL even if the reviewer marked PASS.
- Fix every BLOCKER. Fix WARNs only when cheap and when the fix adds no new cross-references. Fix the cause, not the symptom; prefer cutting text over adding it.
- Reviewer findings that need knowledge the audience really has (e.g. a person's name they know well) can be rejected: note why.
- Re-render, new package, new review, following the convergence rules above. When the remaining BLOCKERs need facts or decisions only the user has, stop and ask.

## Step 5: Hand over

After the review (PASS or not):

- Publish or upload as the task requires.
- Tell the user: the number of rounds, what the reviewer criticised in the first round (top points), the final verdict, and the path of the last `REVIEW.md` (full absolute path).
- Name the findings you rejected and why.
