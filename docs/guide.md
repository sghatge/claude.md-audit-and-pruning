# How to audit and prune a CLAUDE.md

| | |
| - | - |
| **Use case** | Your `CLAUDE.md` has grown long, or Claude keeps missing lines in it |
| **Input needed** | A project with a `CLAUDE.md`, and Claude Code |
| **Expected output** | A dated backup, a shorter `CLAUDE.md`, and a reason for each change |
| **Time** | About 45 minutes for a file of 100 to 200 lines (an estimate, not measured) |
| **Effort** | Medium |
| **Impact** | 4 out of 5 if the file is long or contradictory, 2 out of 5 if it is already short (a judgement) |
| **Main risk** | You remove a line that was doing useful work. The backup and step 6 cover this. |

Facts were checked against Anthropic's documentation on 1 January 2027. Claude Code changes often, so check the linked pages if something looks different.

## News: what changed

On 24 July 2026, Anthropic's Thariq Shihipar wrote that the team had [removed over 80% of Claude Code's own system prompt](https://claude.com/blog/the-new-rules-of-context-engineering-for-claude-5-generation-models) for its newest models. (A system prompt is the built-in instructions a tool gives the model.) Around the same time, Boris Cherny, from Anthropic's Claude Code team, [suggested in a talk](https://www.ycrootaccess.com/p/boris-cherny-building-claude-code) that people delete their `CLAUDE.md`, skills and hooks every six months, and add a line back only when the model keeps making the same mistake.

Social posts shortened this to "delete your CLAUDE.md". This is what holds up:

| Statement | Label | Why |
| - | - | - |
| `CLAUDE.md` loads at the start of every session and uses context (the limited text Claude can hold at once) | **Proven** | [Memory docs](https://code.claude.com/docs/en/memory) |
| Anthropic recommends under 200 lines per file | **Proven** | [Memory docs](https://code.claude.com/docs/en/memory#write-effective-instructions) |
| `CLAUDE.md` is guidance and does not guarantee behaviour | **Proven** | [Memory docs](https://code.claude.com/docs/en/memory). Use hooks or deny rules for hard limits. |
| Splitting a file with `@file` imports does not save context | **Proven** | Imported files load at the same time: [same page](https://code.claude.com/docs/en/memory#write-effective-instructions) |
| Longer files make Claude follow instructions less well | **Claimed** | Anthropic says so, but the page gives no figures |
| Anthropic cut over 80% of its prompt with no measurable loss | **Claimed** | Anthropic's own report. It covers its coding tests and newest models only. |
| The same cut will be harmless for your `CLAUDE.md` | **Unknown** | The 80% figure is about Anthropic's prompt, not yours. Step 6 tests it. |
| "Delete your `CLAUDE.md` and Claude gets better" | **Hype** | It drops the second half of the advice: add back what you turn out to need |

**Proven** means that official documentation states it or this kit tested it. **Claimed** means that someone credible says it without published evidence. **Hype** goes further than its source. **Unknown** has no evidence either way.

## Ideas: where this helps in CRM work

- **Campaign operations:** keep tier codes and data delays in `CLAUDE.md`, because Claude cannot guess them.
- **QA:** turn your pre-send checks into a skill, so that they load only when you run QA.
- **Production safety:** replace "never touch production" with a deny rule.
- **Portfolio:** show your own before-and-after, with client details removed.

## Execution steps

### 1. Back up first (2 minutes)

From this kit's folder:

```bash
bash scripts/backup-claude-config.sh /path/to/your/project
```

Look for the line `Backup complete`. If the script then lists `CLAUDE.md` files in subfolders, those are not in the backup. Each run makes a new folder in `.claude-archive/` and never overwrites an old one. Git ignores that folder, so it stays on your computer. It is not an off-site backup.

The script does not save your personal `~/.claude` folder, or files that sit outside the project.

### 2. Measure (3 minutes)

Run `wc -l CLAUDE.md` in your project to count the lines. Then open Claude Code there and type `/context all`. Look under **Memory files** to see which instruction files loaded and what they cost.

### 3. Ask Claude to audit it (10 minutes)

Type this in Claude Code:

```text
/doctor prompt-audit
```

It looks for instructions written for older models, references to missing files or commands, and contradictions. It reports findings and [changes nothing until you ask](https://code.claude.com/docs/en/memory#audit-your-instruction-files). It needs version 2.1.283 or later, which you can check with `claude --version`.

Plain `/doctor` is a wider setup check. It also suggests cuts for content that Claude can work out from the files.

If you cannot use `/doctor prompt-audit`, paste this prompt instead:

```text
Audit CLAUDE.md. Do not edit any file.
Make a table with one row per instruction and these columns:
line number, instruction, decision (keep, shorten, move or remove), reason, new wording or new location.
Use these tests:
- Remove it if it is out of date, generic, or visible in the files. Check that each file and command it names exists.
- Move it to .claude/rules with paths if it matters for only some files.
- Move it to a skill if it is a procedure with several steps.
- Flag it as a deny rule or hook if it must never be broken.
- Keep it if it is a project fact you could not work out yourself.
List contradictions separately and ask me which side is right.
Mark every legal, consent or opt-out rule "ask owner".
```

### 4. Decide line by line (15 minutes)

Use the [checklist](checklist.md). Treat Claude's findings as suggestions, because it does not know why a line was added. The [example](../examples/README.md) shows what the decisions look like.

### 5. Edit (5 minutes)

Make the cuts, and move lines to these places:

| What it is | Where it goes | When it loads |
| - | - | - |
| Project fact or command | `CLAUDE.md` | Every session |
| Guidance for some files | `.claude/rules/<topic>.md` with `paths` | When Claude works on matching files |
| Procedure | `.claude/skills/<name>/SKILL.md` | Name and description every session, the rest when needed |
| Action to block | `permissions.deny` in `.claude/settings.json`, or a hook | Applied by Claude Code, not left to the model |
| Personal preference | `CLAUDE.local.md`, added to `.gitignore` | Every session, for you only |

Deny rules have a gap. They cover Claude's file tools and the shell commands that Claude Code recognises, but [a script that opens the file itself can get past them](https://code.claude.com/docs/en/permissions). Keep real access controls on production systems.

### 6. Test the shorter file (10 minutes)

1. Pick two or three real tasks that the old file was meant to help with.
2. Start a new session for each task, and note any mistakes.
3. If a mistake comes from a line you cut, put back that one line.

A few tasks can show that something broke. They cannot prove that nothing did, so watch the next week of work too.

### To undo

List your backups with `ls .claude-archive`. Then, from your project folder:

```bash
cp -p .claude-archive/YYYY-MM-DD_HHMMSS/CLAUDE.md.bak CLAUDE.md
cp -pPR .claude-archive/YYYY-MM-DD_HHMMSS/dot-claude/. .claude/
```

These commands overwrite the current versions, so run the backup script again first if you want to keep them. Files that you added to `.claude/` after the backup stay there, so remove them by hand.

## Risks and limits

- **Team files:** other people may depend on a line. Share the change as a pull request.
- **Compliance:** never remove a consent or opt-out rule only because it looks generic.
- **Private settings:** backups can contain keys from your settings files. Do not share the archive folder.

## Small test

Run `bash tests/test-backup.sh` from this kit's folder. It works on a temporary copy of the example and should end with `All checks passed.`

---

- **Do now (15 to 30 minutes):** run steps 1 to 3 on one project, and do not edit anything yet.
- **Save as:** `CLAUDE-md-audit_<project>_<date>.md` for your decision table.
- **Test next:** ask a new session one question that only your `CLAUDE.md` answers, such as "What are the tier codes?"
