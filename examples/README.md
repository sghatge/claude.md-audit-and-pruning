# Before-and-after example

Example Retail Co. is a made-up retailer with a loyalty programme. The folders, scripts and data named in these files do not exist. They only show what a real file might say.

| | Before | After |
| - | - | - |
| `CLAUDE.md`, loaded every session | [86 lines, 2,830 characters](before/CLAUDE.md) | [13 lines, 489 characters](after/CLAUDE.md) |
| Loaded for matching files only | None | [Email rules](after/.claude/rules/email-templates.md), [SMS rules](after/.claude/rules/sms-templates.md) |
| Loaded when a task needs it | None | [Campaign QA skill](after/.claude/skills/campaign-qa/SKILL.md) (its name and description load every session) |
| Applied by Claude Code | [One allow rule](before/.claude/settings.json) | [One allow rule and two deny rules](after/.claude/settings.json) |

The table shows size only. Nobody has measured whether Claude does better work with the shorter file, so test that on your own project.

## What happened to each part

| Before | Decision | Reason |
| - | - | - |
| "You are an expert", "Think step by step" | Remove | Generic, and says nothing about the project |
| About this project | Shorten | One line says what the repository holds |
| Folder structure | Remove | Claude can list the folders |
| General rules, and the last "Be thorough!" | Remove | True of any project, and impossible to check |
| Email rules | Move to a rule with `paths` | Only matter for email templates |
| Subject under 50, and subject up to 65 | Decide | They conflict. In this story the email owner chose 50. |
| The second unsubscribe line | Remove | Repeats the first one |
| SMS rules | Move to a rule with `paths` | Only matter for SMS templates |
| "Test your changes", "Run the tests before you commit" | Shorten | Replaced by the exact command and when to run it |
| Old npm check | Remove | The team stopped using it |
| Campaign QA process | Move to a skill | Several steps, needed only for QA |
| Tier codes, overnight balance, legacy folder | Keep | Claude could not guess these, and the last one prevents a bad deletion |
| Never edit production, never read `.env` | Move to deny rules | No exceptions allowed, so do not leave it to the model |

The opt-out and unsubscribe rules moved, but none were dropped.

## Try it

From the top folder of this kit:

```bash
bash scripts/backup-claude-config.sh examples/before
```

You should see something like this, with your own date and path:

```text
  saved CLAUDE.md (86 lines, 2830 bytes)
  saved .claude/ (1 files)
Backup complete: /your/path/claude.md-audit-and-pruning/examples/before/.claude-archive/2027-01-01_044833
```

Run it again and you get a second folder. The first one stays as it was. You can delete `examples/before/.claude-archive` when you finish.
