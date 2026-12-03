# Claude Code starter: 2 hooks and 1 skill

**Page:** https://muriloreisz.com/claude-code-starter/

A small, tested setup you can drop into any project that uses [Claude Code](https://docs.claude.com/en/docs/claude-code).

| What | File | What it does |
|---|---|---|
| **protect-secrets** hook | `.claude/hooks/protect-secrets.sh` | Stops Claude from reading, editing or printing `.env` files, private keys, credential JSON, `~/.ssh`, `~/.aws` and similar. Claude gets a clear "denied" reason and carries on. `.env.example` stays readable. |
| **done-notify** hook | `.claude/hooks/done-notify.sh` | A desktop notification when Claude finishes and is waiting for you (macOS, or Linux with `notify-send`). |
| **session-notes** skill | `.claude/skills/session-notes/SKILL.md` | `/session-notes` saves what changed, what was decided and why, open questions and the next step to `NOTES.md`, so the next session starts where this one stopped. |
| Deny rules | `.claude/settings.json` | Claude Code's own `permissions.deny` rules for the same files, enforced by the built-in Read, Grep and Glob tools. A second layer under the hook. |
| CLAUDE.md template | `CLAUDE.md.example` | A short project-instructions file to fill in. |

## Install
1. `git clone https://github.com/MuriloReisz/claude-code-starter`, then copy the `.claude` folder into your project with `cp -rn claude-code-starter/.claude your-project/`. The `-n` never overwrites a file you already have, so if you already have `.claude/settings.json`, copy its `"hooks"` and `"permissions"` blocks across by hand.
2. Needs `jq` (`brew install jq` or `apt install jq`).
3. Optional: copy `CLAUDE.md.example` to `CLAUDE.md` and fill it in.
4. Start Claude Code in the project. Run `/hooks` to see both hooks listed.

## Test
`tests/run.sh` feeds 28 fake tool calls to the secrets hook and checks which are blocked (19 blocked, 9 allowed).
A live check with Claude Code 2.1.334: asked to read a `.env`, Claude answered that the protect-secrets hook blocked it.

## Limits
- The secrets hook is a guard rail, not a sandbox. It matches file names and words in shell commands, so a determined shell command can still get around it. The deny rules cover the built-in file tools; for shell commands, keep real secrets out of the repo or use Claude Code's sandbox. If `jq` is missing the hook blocks every checked call and tells you to install it.
- The notification uses `osascript` on macOS. On Windows it falls back to a terminal bell.

## Want the bigger setup?
The [Claude Power Kit](https://buy.polar.sh/polar_cl_LbxoYspZIBGsUmDfDncRpb5ulvk5nm5hQvJEb1kRby8) (€29, one-time download) is the setup I run every day: a notes vault so Claude remembers your projects, a pop-up that asks before anything costs money, a privacy wall for client repos and an overnight runner that leaves draft pull requests.

Made by Murilo Reis (AI & Automation Engineer, Cork). MIT licence.
