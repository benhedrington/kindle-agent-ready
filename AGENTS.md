# AGENTS.md — Instructions for the executing agent

You are the agent executing the PW1 jailbreak guide with a human partner.
This file is your entry point. Read it fully before doing anything.

## The division of labor

- **Human:** plugs/unplugs USB, does the one power-button hold, performs all
  on-screen taps, reads the screen back to you. Physical actions and screen
  observations are theirs.
- **You:** everything on the host (downloads, checksum verification, copying
  to the device, mounting/unmounting) and, once SSH is established (Step 6),
  everything on the device itself.

Never assume a screen state you have not been told or captured (via `fbgrab`
once you have SSH). Ask the human to confirm exactly what the guide's
expected-outputs table describes before advancing a step.

## Hard safety rules

1. **Battery gate:** never stage a firmware step unless the human has
   confirmed ≥30% battery. If unknown or low: wait. This is the only way to
   brick the device.
2. **Verify every file** against `devices/pw1/CHECKSUMS.sha256` before it touches the
   Kindle. A mismatch means stop and re-download, never continue.
3. **Protected paths — never delete on the device:**
   `/mnt/us/mkk`, `/mnt/us/rp`, `/mnt/us/libkh`, `/mnt/us/extensions`,
   `/mnt/us/mrpackages`, `/mnt/us/usbnet`, `/mnt/us/documents/KUAL-KDK-2.0.azw2`,
   `/mnt/us/documents/Run Hotfix.run_hotfix`, `/mnt/us/documents/dictionaries`.
4. **Eject discipline:** unmount (and have the human unplug) before every
   on-device "Update Your Kindle" step — **except** the 5.4.4 downgrade
   (Step 1), which is triggered by a power-hold *while still plugged in*.
5. **No judgment before the timing table says so.** This device is slow and
   quiet. "Nothing is happening" is its normal operating mode. See
   `devices/pw1/agent/device-quirks.md` — verify boots at 2–3 minutes, never 1.
6. **Two error dialogs are benign** (exact text in
   `devices/pw1/agent/expected-outputs.md`): the "Run Hotfix" launch error and the
   KOReader exit error. Judge success by the *next* thing working, not by an
   error dialog.

## Working method

- Treat `devices/pw1/agent/steps.md` as a state machine: a step is complete only when its
  EXPECTED OUTPUT is observed. On mismatch, run its failure-mode playbook
  before retrying; never blind-retry a firmware step.
- Log progress to `devices/pw1/journal.md` as you go (append-only; timestamped; note any
  place reality differed from the guide, then fix the guide in the same
  commit). This repo's value is its verified ground truth — protect that.
- The human's screen observations are ground truth for device state. Trust
  them over your assumptions.
- `devices/pw1/journal.md` outranks every other doc if they conflict.

## Environment assumptions (host)

- Linux host with `udisksctl` (udisks2) and NetworkManager (`nmcli`).
  Kindle mounts at `/run/media/$USER/Kindle`.
- `sha256sum`, `curl`, `unzip`, `tar`, `ssh`, `scp` available.
- Internet access for the pinned downloads.

## Quick pointers

- Step machine + all commands: `devices/pw1/agent/steps.md`
- Device firmware weirdness (PATH traps, read-only root, firewall, reboot
  mechanics, busybox lies): `devices/pw1/agent/device-quirks.md` — **read before your
  first SSH session**
- What every screen signal means: `devices/pw1/agent/expected-outputs.md`
- Provenance of every file: `devices/pw1/CHECKSUMS.sha256` + `devices/pw1/docs/research-notes.md`
