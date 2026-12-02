---
name: session-notes
description: Save what happened in this session to NOTES.md (what changed, decisions and why, open questions, next step) so the next session can pick up where this one stopped. Use at the end of a work session, or when the user says "save notes", "wrap up" or "where did we leave off".
---

# Session notes

Keep one running file, `NOTES.md`, at the project root. Newest entry on top.

1. Read `NOTES.md` if it exists, so you don't repeat what's already there.
2. Look at what really happened: `git status`, `git diff --stat` and `git log --oneline -10`, plus the conversation.
3. Add one entry under the title, above the older ones:

   ```markdown
   ## YYYY-MM-DD: <one-line summary>
   - **Changed:** files or features, one line each.
   - **Decided:** each decision with its reason ("Postgres, not SQLite: we need concurrent writes").
   - **Open:** questions still waiting for the user, or things you weren't sure about.
   - **Next:** the single next step.
   ```

4. Keep it short: 4 to 10 lines. Facts you checked, not plans you hoped for. Write "not tested" when something wasn't run.
5. If an older entry is now wrong (a decision was reversed), fix that line instead of leaving both.
6. Never put passwords, API keys or customer data in NOTES.md.
7. Tell the user in one line what you saved.

When a session starts and `NOTES.md` exists, read its top entry first and say where things stand.
