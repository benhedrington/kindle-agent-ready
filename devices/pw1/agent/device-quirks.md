# Device quirks — PW1 / firmware 5.6.1.1 cheat sheet

Everything here was observed on real hardware (see devices/pw1/journal.md, 2026-12-26).
Read this before your first SSH session. The theme of this device:
**everything is slower, quieter, and more locked down than you assume.**

## Firmware identity

- Final firmware: **5.6.1.1** (EOL — no OTA will ever exist again).
- Authoritative version string: `cat /etc/prettyversion.txt`.
- Serial prefix **B024** = PW1 Wi-Fi. Read serial: `cat /proc/usid`.

## Menu layouts SWAP between firmwares (verified both)

This procedure hops between two firmwares. Where "Device Info" lives:

- **5.6.1.1:** Home → ⋮ (three-line menu) → Device Info, directly.
- **5.4.4:** Home → ⋮ → Settings → ⋮ → Device Info.

"Update Your Kindle" is under Settings → ⋮ on both.
⚠ On 5.4.4, "Reset Device" (factory reset) sits near "Restart" in Settings.
One is routine, the other wipes the jailbreak.

## SSH environment traps

- **Non-login SSH shell PATH excludes `/sbin` and `/usr/sbin`.** `reboot`,
  `iptables`, `iwconfig`, `initctl` all need full paths. `reboot` lives at
  `/sbin/reboot`; `iptables`/`iwconfig`/`initctl` at `/usr/sbin/…`.
- **`busybox reboot` → "applet not found"** (stripped busybox). Use
  `/sbin/reboot`.
- **`ps` prints garbage** ("Unknown HZ value! (94) Assume 100"). Use `pidof
  <name>` for process checks.
- **busybox `grep` has no `-E`.** Chain plain `grep -v` or use multiple
  `-e` patterns.
- On-device tools that DO exist and work: `unzip`, `tar`, `sqlite3`
  (/usr/bin), `fbgrab` (framebuffer screenshot → PNG), plus the usbnet
  package's modern userland at `/mnt/us/usbnet/bin` (curl, jq, htop, gdb…).

## Filesystem layout

- Root filesystem: **ext3 mounted read-only**. Not squashfs — it can be
  remounted: `mount -o remount,rw /` … edit … `mount -o remount,ro /`.
  This is the sanctioned pattern (the jailbreak's own bridge.conf does the
  same chattr/remount dance).
- `/var` is a **tmpfs** — wiped at every boot. `/var/tmp` contents do not
  survive reboots.
- Writable persistent storage: `/var/local` (system state) and `/mnt/us`
  (userstore = what you see over USB).

## Network & firewall (stock posture)

- **Stock firewall: `INPUT policy DROP`.** wlan0 accepts only
  ESTABLISHED/RELATED (device-initiated). **usb0 is open** — that's why USB
  SSH "just works" and Wi-Fi SSH doesn't, until you fix it.
- Persistent ruleset: `/etc/sysconfig/iptables` (iptables-restore format),
  applied by upstart job `/etc/upstart/network.conf` at boot and network
  events. Fix = add `-A INPUT -i wlan0 -p tcp --dport 22 -j ACCEPT` via the
  remount dance. Stock file backup lives at `/mnt/us/iptables.stock.bak`.
- **Kindle → Amazon TLS is broken in 2016+ servers**: the 2015-era crypto
  stack can't negotiate. Symptom: Wi-Fi connects fine, anything touching
  Amazon says "unable to connect." This is why WinterBreak2 fails on PW1
  and why on-device deregistration is impossible. Never waste time
  debugging the network when an Amazon endpoint is involved.
- Wi-Fi power-save re-enables at every boot (wifid). Effect: first
  SSH/ping may need a retry; established sessions are fine. Deliberately
  left on — disabling it murders the battery.
- usbnet SSH: Kindle at 192.168.15.244, host side 192.168.15.201/24
  (**universal usbnet defaults — identical on every Kindle**, not
  per-install values). Wi-Fi IP is DHCP (per-install — find with
  `ifconfig wlan0`).

## Boot timing (do not judge early)

| Event | Time from power-on |
|---|---|
| usbnet (with `auto` file) reachable | ~60–90 s |
| `framework_ready` event | ~90 s+ |
| KOReader auto-launch complete (with job) | **2–3 min** |
| Full framework from cold boot | similar |

A status of "not running" at 1 minute post-boot is **not** a failure. Never
declare failure, or trigger a recovery path, before the timing table allows.

## Framework restarts

- `killall cvm` does **not** auto-respawn the framework on 5.6.1.1
  (contrary to scene folklore). Plan: make your changes, then
  `/sbin/reboot` and wait out the table above.
- sshd/dropbear survives framework restarts; SSH sessions persist.

## Benign phenomena (do not "fix" these)

- Text at the bottom of the screen during boot = jailbreak bridge
  initializing. Expected, healthy.
- "Application Error — the selected application could not be started" on
  Run Hotfix launch and on KOReader exit = broken transition, not broken
  work. Verify forward instead.
- Silent gap after tapping "Update Your Kindle" = package verification.
- A firmware `.bin` in the Kindle root disappears after install — the
  updater self-cleans.

## Kill-switches and toggles you (the agent) control

| Want | Do |
|---|---|
| Disable KOReader auto-boot | `touch /mnt/us/koreader.noautostart` (remove file to re-enable) |
| usbnet at every boot | keep `/mnt/us/usbnet/auto` (blank file) present |
| Disable usbnet auto | `mv /mnt/us/usbnet/auto /mnt/us/usbnet/DISABLED_auto` |
| Re-enable stock firewall | restore `/mnt/us/iptables.stock.bak` → `/etc/sysconfig/iptables` (remount dance) |
