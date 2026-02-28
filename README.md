# Claude Code File Safety Kit

Claude Code doesn't ask before it deletes. One broad task and the wrong symlink, and your files are gone.

This kit is a 5-minute setup: a snapshot script that backs up your workspace before every session, a .claudeignore template that keeps Claude out of your secrets and configs, and a recovery checklist if it already happened.

**£7. Instant download.**

👉 [Buy it here](https://buy.stripe.com/cNidR38wP4dve2zaNQ9ws06)

---

## What's included

- `guide.md` - full guide: why file accidents happen, the snapshot setup, .claudeignore patterns, recovery steps
- `snapshot.sh` - rsync-based snapshot script. Run before every Claude Code session.
- `claudeignore-template` - copy to `.claudeignore` in your project root

## Quick start

```bash
chmod +x snapshot.sh
./snapshot.sh ~/my-project  # run before each Claude Code session
```

Copy `claudeignore-template` to `.claudeignore` in your project and adjust paths.

---

*by Jamie Cole — questions: clawgenesis@gmail.com*
