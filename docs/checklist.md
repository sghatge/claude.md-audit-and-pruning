# Keep, shorten, move or remove checklist

Take each line of your `CLAUDE.md` and ask these questions in order. Stop at the first "yes". The [guide](guide.md) has the full workflow.

| # | Question | If yes | Retail example |
| - | - | - | - |
| 1 | Is it wrong, out of date, or about a file or command that no longer exists? | **Remove** | "Old check: `npm run lint:templates`" |
| 2 | Does it contradict another line? | **Decide** which is right, then remove the other | "Subject under 50" and "Subject up to 65" |
| 3 | Would it be just as true in any other project? | **Remove** | "Be thorough", "Follow best practices" |
| 4 | Can Claude see it by looking at the files? | **Remove** | "`scripts/` has the scripts" |
| 5 | Must it hold every time, with no exceptions? | **Move** to a deny rule or hook | "Never edit `exports/production/`" |
| 6 | Is it a procedure with several steps? | **Move** to a skill | The 9-step campaign QA process |
| 7 | Does it matter for only some files? | **Move** to a rule with `paths` | "SMS copy must end with Reply STOP to opt out" |
| 8 | Is it only your personal preference? | **Move** to `CLAUDE.local.md` | "Give me short answers" |
| 9 | Is it a useful fact, but long or vague? | **Shorten** until someone could check it | "Test your changes" becomes the exact command |
| 10 | Is it a fact about this project that Claude cannot work out alone? | **Keep** | "Loyalty tiers are stored as `BRZ`, `SLV`, `GLD`" |

If no question gets a "yes", remove the line. You have a backup, so you can put it back.

**Terms**

- **Deny rule:** a setting in `.claude/settings.json` that blocks an action.
- **Hook:** a command that Claude Code runs by itself at a fixed moment, such as before a file edit.
- **Skill:** a saved procedure in `.claude/skills/` that loads in full only when a task needs it.
- **Rule with `paths`:** a file in `.claude/rules/` that loads only when Claude works on matching files.

## Before you cut

- [ ] The backup script ended with "Backup complete".
- [ ] You know who else uses this file, and they know about the change.

## Before you finish

- [ ] No line went missing by accident: each removed line has a reason.
- [ ] Legal, consent and opt-out rules still exist somewhere. Ask their owner before you remove one.
- [ ] No customer data, passwords or keys are in the file.
- [ ] The file is under 200 lines. Fewer is better.
- [ ] `/context all` in a new session lists the file under **Memory files**.
- [ ] Two or three real tasks work as well as they did before.
