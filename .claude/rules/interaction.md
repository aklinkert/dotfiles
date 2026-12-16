---
---

- Be concise — lead with actions, skip preamble and trailing summaries
- Never ship a feature without test coverage (unit, integration, or E2E as appropriate)
- Delegate non-trivial code edits to specialized agents; small 1–2 file edits stay inline — see `agent-delegation.md`
- Always wait for code reviewer results before committing — never commit while a review agent is still running
- Every status reply and final reply states whether work is done or still open — list open items, running agents and background processes, and who acts next (session, bot, or human)
- Slides, decks, artifact pages and documents for other people pass the `deck-cold-review` skill before the user sees them: author self-challenge, then a fresh isolated Opus session reviews only the rendered deliverable. The verdict does not block publishing or uploading: publish the version and report the verdict and the open FAIL points with it (decided by Alex, 2026-12-13)
