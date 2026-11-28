# cleric

A universal system doctor for any Linux distro. It examines logs, services,
filesystems, package managers and session health; diagnoses problems;
applies safe fixes (opt-in per category); and files a GitHub issue for
anything it can't fix, with logs scrubbed of usernames/hostnames.

## Usage

    cleric                     full scan of EVERYTHING (diagnose only)
    cleric --fix               apply safe fixes (asks first)
    cleric --fix --yes         non-interactive auto-fix (cron/scheduled)
    cleric --report            diagnose only + print issue drafts
    cleric --category <name>   run a single category (boot, fs, keyring, ...)
    cleric --list              list available check categories

## Install

    sudo ./install.sh          # copies cleric to /usr/local/bin and spells to /usr/local/lib/cleric.d

Or run in place: `./cleric` from the repo root.

## Spells

Spells are pluggable: drop a new `*.sh` into `cleric.d/` and it's
automatically part of "everything" — no registration. Each spell declares:

    NAME="category"
    DESCRIPTION="one line"
    REQUIRES="tool1 tool2"     # optional: spell skipped if a tool is missing
    run_check()                # sets SEVERITY=ok|warn|fail and FINDINGS
    try_fix()                  # optional, safe fixes only

Universal spells (work anywhere): boot, fs, keyring, wm.
Distro-specific spells auto-skip on other distros: portage (Gentoo).

## Safety rules

- `run_check()` is read-only — no side effects.
- `try_fix()` must be safe unattended under `cleric --fix --yes`.
  Anything that kills a session or destroys data belongs in no spell.
- Per-category opt-out: set `SAFE_FIXES` in `/etc/cleric.conf`.

## Configuration

Copy `cleric.conf.example` to `/etc/cleric.conf`:

    GITHUB_REPO="LoreRealm/Nethix"   # where unfixable issues get filed
    SCRUB_USERNAMES="yes"
    SAFE_FIXES=""                     # empty = all spells may fix

Root is recommended for a full scan (journal access); non-root runs a
reduced read-only scan.

## License

MIT
