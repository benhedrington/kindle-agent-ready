# Contributing

This repo is only as good as its ground truth. Everything in it was run on
real hardware, and the most valuable contributions are **more real-hardware
reports**: what worked, what broke, what looked broken but wasn't, and what
happened on a device we haven't tried.

You don't need to be an expert. A clear, honest report from one real run is
worth more than a polished guess.

## The one rule

**Reality wins.** If the guide and your device disagree, the guide is wrong.
Say what you actually observed, and what you did to observe it. Please don't
report anything you didn't see happen: a chained command that aborted early
skips its own checks (that exact mistake is in the journal), so confirm each
verification really executed.

## Ways to contribute

### 1. Report a run or an error (Issues)

Open an issue and include:

- **Device:** exact model and code (e.g. PW1 / EY21), serial *prefix* only,
  and the firmware before and after.
- **Step:** the step number in `devices/<model>/agent/steps.md`.
- **Expected vs. observed:** what the guide said would happen, and what did.
- **Evidence:** the exact on-screen text, command output, or a redacted
  screenshot (see "Redaction" below).
- **Result:** one of **worked as written**, **worked with changes**,
  **failed**, or **bricked / needed recovery**. Failures are welcome; they're
  how the guide gets safer.
- **Your agent and host:** which agent (OpenCode, Claude Code, Hermes, ...)
  and model, and your host OS. Agent-specific behaviour is useful data.

### 2. Fix or improve the guide (Pull requests)

- Small fixes (typos, a wrong menu path, a timing note) can go straight to a PR.
- For anything that changes a procedure, include the on-device evidence in
  the PR description. "I ran this and saw X" is the bar.
- If you correct a step, also add a short dated entry to the device's
  `journal.md` saying what differed. The journal is append-only: add to it,
  don't rewrite earlier entries.

### 3. Add a new device

Different Kindle (or other e-reader)? Great, and please expect it to take a
real hardware session. Add it as its own folder:

```
devices/<model>/
  downloads.tsv         local-filename <TAB> source URL
  CHECKSUMS.sha256      SHA-256 for every file in downloads.tsv
  journal.md            your run, append-only, ground truth
  agent/steps.md        the step machine: commands + EXPECTED OUTPUT + failure playbook
  agent/device-quirks.md
  agent/expected-outputs.md
```

Use `devices/pw1/` as the model. Then:

- Add a row to the README's "Supported devices" table and mark status honestly: **Verified** (you ran the
  whole route), **Partial** (some steps), or **Untested / research only**.
- Don't copy PW1 steps over and assume they hold. Firmware versions, exploit
  routes and menu layouts differ per model, and a wrong step can brick a device.
- Every file you rely on needs a pinned URL and SHA-256 so
  `tools/download-files.sh <model>` can fetch and verify it.

## Redaction (please read before posting)

Everything you post is public and permanent. **Remove per-installation
values** before submitting:

- Wi-Fi SSIDs, IP addresses, MAC addresses, hostnames, your username and
  home paths, SSH key fingerprints.
- **Screenshots and photos:** previously registered devices often show the
  previous owner's name in the title bar or on the lock screen. Check images
  by eye. Don't assume the screen is anonymous.
- Email addresses, account names, anything from `/var/local` account state.
- **Never post credentials, tokens, private keys, or router passwords.**

Guide files use `<angle-bracket>` placeholders for anything install-specific
(see the portability convention in the README). Keep it that way. Your own
filled-in values belong in `local/device.local.md`, which is gitignored; keep
it that way too.

## What we won't take

- **Firmware images, jailbreak archives or other binaries.** Add a pinned URL
  and hash instead; the downloader fetches them.
- **DRM removal, pirated books, or anything that circumvents purchases.**
  This project is about running your own device, not about content piracy.
- Instructions that skip the safety rules (battery gate, protected paths)
  without hardware evidence that it's safe.
- Claims you didn't verify. "Probably works" can go in an issue, labelled as
  untested, but not into the guide as fact.

## Safety reminders

Flashing firmware can brick a device. Keep the battery above ~30%, don't
interrupt an install, and never delete the protected folders listed in
`AGENTS.md`. If you're contributing a risky new step, say so up front and
describe how you'd recover.

## Working with an AI agent

This repo is designed for human + agent pairs, and contributions made that way
are welcome. If an agent drafted your report or PR, you still own it: check
that every claimed observation really happened, and that nothing sensitive
slipped in (agents love to paste full command output).

Thanks for helping make old hardware useful again.
