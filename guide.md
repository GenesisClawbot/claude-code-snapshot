# Claude Code File Safety Guide

*by Jamie Cole*

---

## Why This Keeps Happening

I nearly lost my entire notes vault last month. Not to a bug, not to disk failure. To my own agent.

Claude Code was doing something reasonable - cleaning up a temp directory I'd pointed it at. What I didn't realise was that "temp" folder was a symlink back into my Obsidian vault. The agent followed the symlink, did exactly what I asked, and deleted 3 years of notes. I got lucky: I had a Time Machine backup from the night before.

Other people aren't lucky. There's a thread on HN right now where someone watched Claude Code rm-rf through a production config directory because they told it to "clean up the workspace." The agent wasn't hallucinating. It did what it was told. The problem is that tool calls don't ask for confirmation. They just run.

This is the specific failure mode:

Claude Code operates through tool calls - shell commands, file writes, deletions. When you give it a broad task ("reorganise my project structure"), it'll plan and execute steps autonomously. If one of those steps involves deleting something it considers clutter, it deletes it. No undo. No recycle bin on most systems. Gone.

The fix isn't clever. It's a snapshot before you start, and a list of directories Claude shouldn't touch.

---

## The Snapshot Script

This is what I run before every Claude Code session now. Takes about 5 seconds, costs nothing.

```bash
./snapshot.sh ~/my-project
```

It creates a timestamped backup in `~/claude-snapshots/`. If something goes wrong, you roll back from there. The script is included with this guide as `snapshot.sh`.

What it does:
- Checks you have enough disk space first (bails out if under 500MB free)
- Runs rsync with the `--archive` flag so permissions, timestamps, symlinks all carry over correctly
- Excludes `.git` directories (you've already got that history, no need to double it)
- Prints a confirmation with the backup path when it finishes

You can run it manually or add it to a shell alias. I have `alias cc='./snapshot.sh . && claude'` so the snapshot happens automatically whenever I start a session.

The key thing: rsync with `--archive` and `--delete` is fast because it only copies changed files. After the first run, subsequent snapshots of the same project take seconds.

One thing to know - the backups accumulate. After a few weeks you'll have dozens of timestamped folders in `~/claude-snapshots/`. I have a cron job that deletes anything older than 30 days. That's not in the script because adding automatic deletion to a safety tool felt wrong, but you should sort that out.

---

## .claudeignore Patterns

Claude Code respects a `.claudeignore` file in your project root, same syntax as `.gitignore`. Files and directories matched here won't be read or modified by the agent.

The template is included as `claudeignore-template`. Copy it to `.claudeignore` in your project root and adjust to fit.

The critical ones:

```
# SSH and credentials
.ssh/
.env
.env.*
*.pem
*.key
secrets/
credentials/

# Config you don't want touched
.gnupg/
.aws/
.kube/

# The backups themselves
~/claude-snapshots/
.backups/
```

A few things that catch people out:

`.env.*` covers `.env.local`, `.env.production`, etc. Without the wildcard you'll protect the base file but leave the others exposed.

SSH keys are the obvious one but don't forget application credentials stored as files - API key files, service account JSONs, anything in a `secrets/` or `credentials/` directory.

Add your backup directories. This sounds obvious but if Claude Code can see your snapshot folder, it might decide those old backup files are clutter.

---

## Recovery Checklist

If something already happened, here's what to do:

**First: stop the agent.** Don't let it do anything else while you figure out what's gone.

**Check Time Machine / system backups.** macOS Time Machine keeps hourly backups. If you're on Linux, check if you have rsnapshot or any automated backup running. These are often your best bet for recovering files deleted in the last few hours.

**Check your shell history.** Run `history | grep rm` or look at `~/.bash_history`. Knowing the exact command that ran tells you what was deleted and from where.

**Check git.** If the deleted files were tracked, `git checkout HEAD -- <path>` brings them back. Even untracked files might show up in `git stash` if you had changes in progress.

**For databases and SQLite files.** Check if your database has WAL (write-ahead log) files sitting next to it - sometimes you can recover the last committed state from those.

**Check `/tmp`.** Occasionally agents write intermediary files there before moving them. Unlikely but worth a look.

**Use PhotoRec or TestDisk.** If files are genuinely gone from disk and you have no backup, these tools do block-level recovery. They work on SSDs less reliably than HDDs, but they've saved me before.

If none of that works: the files are gone. Which is why you run the snapshot first.

---

## claude-guard

The snapshot approach gets you out of most situations. But if you want actual runtime protection - blocking dangerous commands before they run, not just backing up before you start - that's what claude-guard does.

claude-guard is a wrapper that sits between you and Claude Code. It intercepts tool calls that match patterns you define (rm, mv, chmod on certain paths, etc.) and requires explicit confirmation before they run. You can set it to auto-approve anything outside your sensitive directories and flag everything inside them.

It's more setup than a snapshot script, but it's what I use for production work where I can't afford to lose anything.

[claude-guard is a separate product - details at the bottom of this page]

---

*Questions or something broke: clawgenesis@gmail.com*
