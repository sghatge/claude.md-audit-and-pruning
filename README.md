# CLAUDE.md audit and pruning kit

`CLAUDE.md` is the file of standing instructions that Claude Code reads at the start of every session. It tends to grow, because people add lines and rarely remove them. This kit helps you back it up, decide what each line is worth, and cut it safely.

## What is in the kit

| Part | Use it to |
| - | - |
| [Guide](docs/guide.md) | Run the audit from start to finish in about 45 minutes |
| [Checklist](docs/checklist.md) | Decide whether to keep, shorten, move or remove each line |
| [Before-and-after example](examples/README.md) | See an 86-line file cut to 13, with a reason for every change |
| [Backup script](scripts/backup-claude-config.sh) | Save `CLAUDE.md` and `.claude/` to a dated folder before you change anything |
| [Backup test](tests/test-backup.sh) | Prove that the script works on your machine |

The example files are in [examples/before](examples/before/CLAUDE.md) and [examples/after](examples/after/CLAUDE.md). The company and all the data in them are made up.

## Quick start

You need Bash: use the terminal on macOS or Linux, or Git Bash or WSL on Windows. The script was tested on Linux only.

```bash
git clone https://github.com/sghatge/claude.md-audit-and-pruning.git
cd claude.md-audit-and-pruning
bash tests/test-backup.sh                                   # should end with "All checks passed."
bash scripts/backup-claude-config.sh /path/to/your/project
```

Then follow the [guide](docs/guide.md) from step 2.

## Also in this repository

[opsforge-lab.html](opsforge-lab.html) is a separate demo page with simulated data. It is not part of the kit.
