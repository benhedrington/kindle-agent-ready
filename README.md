# kindle-agent-ready

**Turn an old Kindle into an agent-operated reading appliance.**

A human and an AI agent set the device up together (about an hour, mostly
the agent), and afterwards the agent is your reading librarian: you say
*"put this on my reader"* and it converts the file, delivers it over Wi-Fi,
verifies it, and tells you where to tap. No cable, no cloud, no Amazon
account.

It isn't only for books. Anything your agent writes that deserves a quiet
read can land on the reader next to them: a plan, a research brief, a spec,
a long article. Review it on e-ink, away from the screen you work on.

Getting there takes a jailbreak, KOReader, and wireless SSH for your agent.
This repo is the verified, step-by-step procedure for that, written to be
**executed by a human working with an AI coding agent** (OpenCode, Claude
Code, or anything that gives an LLM shell access and USB visibility).

## Supported devices

| Device | Status | Where |
|---|---|---|
| Kindle Paperwhite 1 (EY21), firmware 5.6.1.1 | **Verified end-to-end on real hardware, December 2026** (OpenCode + GLM-5.3, then a server-side agent as librarian) | [`devices/pw1/`](devices/pw1/) |
| Other legacy Kindles | Untested. The agent-access and librarian parts (`REMOTE-AGENTS.md`) are mostly device-independent; the jailbreak route is not. Contributions welcome: see [CONTRIBUTING.md](CONTRIBUTING.md). | |

Everything below describes the PW1 route, which is the one that has been
run on real hardware.

---

# Kindle Paperwhite 1 (EY21): the verified route

---

## What's going to happen (the short version)

You and your agent will take the Kindle through about an hour of work:

1. **Downgrade** it to 2014-era firmware (5.4.4) — official Amazon file, no tricks
2. **Jailbreak** on the old firmware — you'll literally see `**** JAILBREAK ****` on the screen
3. **Upgrade back** to 5.6.1.1 — the jailbreak rides along and survives
4. **Lock it in** with a "hotfix" so it's permanent
5. **Install the launcher + KOReader** — a dramatically better reading app (EPUB, PDF, real margins, night mode)
6. **Make it yours** (optional): wipe the previous owner's data, cut the Amazon account tie, make it boot straight into KOReader, give your agent wireless access

None of it is dangerous *if you follow the safety rules*, and the device is
end-of-life — Amazon will never send it another update, so nothing you do here
gets undone by an OTA.

## Your choices (the decision points)

| Choice | Options | Default in this guide |
|---|---|---|
| Amazon account | Keep it, or cut the cord | **Cut it** — see note below |
| What boots first | Stock home screen, or KOReader directly | **KOReader** (one-file kill-switch to revert) |
| Agent access | USB-cable-only, or wireless SSH | **Wireless** (but see battery note) |
| KOReader flavor | Normal, or "no framework" (more RAM, slower exit) | Normal |

**The Amazon note (2026 reality):** a PW1 can no longer talk to Amazon's
servers — its 2015 TLS stack can't negotiate with modern endpoints. On-device
deregistration is a dead end. If you want the account untied, the account
holder must remove the device from **amazon.com → Content & Devices → Devices**
(web-side, ten seconds). The guide also shows your agent how to scrub the
account state off the device itself.

**The battery note:** wireless agent access means Wi-Fi stays on, which drains
an e-reader noticeably faster. Flip to airplane mode when you're just reading;
your agent goes back to the cable. Both are one-step changes.

## Safety rules (non-negotiable)

1. **Never flash firmware below ~30% battery.** A dead battery mid-flash is the
   only realistic way to brick this device.
2. **Airplane mode ON before starting**, and stay off Wi-Fi until the guide says otherwise.
3. **Never delete these "junk-looking" folders from the Kindle over USB:**
   `mkk`, `rp`, `libkh`, `extensions`, `mrpackages`, `usbnet`. That's the
   jailbreak, the launcher, and your agent's way in. Deleting them is how
   people undo a day of work while "cleaning up."
4. **Expect silence.** Firmware steps have long quiet gaps and the screen
   lies about progress. The guide tells you what "working normally" looks
   like at every step — including two error dialogs that look like failures
   but aren't.

## How to run this with your agent

Open this repo on the computer the Kindle will plug into, and tell your agent:

> Read AGENTS.md and execute this guide with me. I'll do the on-screen taps.

That's it. The agent handles downloads, checksum verification, file staging,
ejecting, and (after the jailbreak) everything on the device itself. You
handle: plugging/unplugging, the power-button hold, and reading the screen
back to the agent — it will tell you exactly what to look for.

Works with any agent that can run shell commands and see a mounted USB drive.
Verified with **OpenCode + GLM-5.3**; the procedure is agent-agnostic and
should behave identically in **Claude Code** or similar tools — the only
requirements are shell access, USB mass-storage visibility, and (optionally,
later) SSH.

## Repo map

| Path | For | What |
|---|---|---|
| `README.md` | you | this file |
| `CONTRIBUTING.md` | you | how to report a run, an error, or a new device |
| `tools/download-files.sh` | your agent | downloads every pinned file into `files/` (gitignored) and verifies each SHA-256; fails loudly on any mismatch. Run it first: `tools/download-files.sh pw1` |
| `devices/pw1/downloads.tsv` | your agent | source URL for each pinned file |
| `AGENTS.md` | your agent | its entry point: rules, working method, stop conditions |
| `REMOTE-AGENTS.md` | you + a server-side agent | the reading-librarian setup: how a remote agent (no USB) reaches the Kindle and delivers books |
| `devices/pw1/agent/steps.md` | your agent | the full step machine: exact commands, expected outputs, failure modes |
| `devices/pw1/agent/device-quirks.md` | your agent | PW1 firmware weirdness cheat sheet (READ THIS before touching the device over SSH) |
| `devices/pw1/agent/expected-outputs.md` | both | every screen signal you'll see, and what each one means |
| `devices/pw1/docs/00-overview.md` | you | the route explained, with the reasoning |
| `devices/pw1/docs/research-notes.md` | you | sources, checksums, GitHub scene survey |
| `devices/pw1/journal.md` | both | ground-truth log of the verified session — if reality disagrees with the guide, this file wins |
| `devices/pw1/CHECKSUMS.sha256` | your agent | pinned hashes for every file used |

**If the guide and reality ever disagree: reality wins, journal it, fix the guide.**

**Portability convention:** guide files contain **no per-installation
values** — your IPs, SSIDs, MACs, key paths and hostnames appear only as
`<angle-bracket placeholders>` for you (or your agent) to fill in. The only
literal addresses used are the usbnet hack's own defaults (the
192.168.15.x pair), which are identical on every Kindle. The journal may
reference what happened during verification, with specifics redacted.
