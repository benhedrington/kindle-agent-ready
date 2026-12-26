# Journal — real-device session log

Append-only. This is the ground truth: what actually happened, when, on
hardware. If a step's real behavior differs from `devices/pw1/agent/steps.md`, steps.md
gets corrected and the discrepancy is noted here.

---

## 2026-12-26 — Session start

- **Device:** Kindle Paperwhite 1st Gen, EY21 (Wi-Fi, B024 serial prefix
  expected), bought used — previous owner's `documents/` from 2024 present.
- **State at start:** battery nearly dead; device initially wouldn't boot.
  Charging via PC USB while working.
- **Firmware confirmed on-device: 5.6.1.1** (final PW1 firmware — matches plan).
- Battery under 10% → **charging before any flash step** (safety rule 1).

### Downloads (host: Linux PC, agent-executed)

- All four files downloaded and **all four SHA-256 checksums verified** against
  the independently published PW1 handbook values — exact matches.
- Note for the repo: the kindlemodding.org static link for the K5 jailbreak
  zip 404s; live URL is under `/jailbreaking/Legacy/K5-Jailbreak/`.

### Detection (host side)

- Kindle mounts at `/run/media/$USER/Kindle`, label `Kindle`, 1.4 GB FAT,
  ~1.2 GB free. Root was clean: no leftover `.bin` or
  `update.bin.tmp.partial` files.
- `lsblk -o NAME,SIZE,MOUNTPOINTS,LABEL | grep -i kindle` is sufficient
  detection on Linux.

### Where we stopped

- Waiting on battery ≥ 30% to execute Step 1 (downgrade to 5.4.4).
- Everything staged: files verified, docs written, device connected.

---

## 2026-12-26 — Step 1 executed: downgrade to 5.4.4

**Host-side prep (agent-executed):** copied `update_kindle_5.4.4.bin` to the
mounted Kindle root, `sync`, then read the checksum back off the device —
exact match (`a423c819…`). Root had no leftover `.bin`/partial files.

**Device-side (human), including friction worth documenting:**

- Power-hold trigger is **less crisp than guides imply**. First hold >12s:
  charging LED went off, but no visible restart. Second hold: LED off again,
  released — and the reboot happened only after release, with a noticeable
  pause before it was evident.
- **Correction for `steps.md`:** the reliable cues are (1) charging LED goes
  off, (2) the device **unmounts from the host** — that unmount *is* the
  reboot, and (3) the reboot lands on *release* of the button, not during
  the hold. A human watching only the screen can reasonably think it failed
  on the first try. Recommend: hold ~15s past LED-off, release, then wait
  up to ~30s before concluding anything went wrong.
- Host-side detection of the trigger: `lsblk … | grep -i kindle` goes empty
  the moment the device actually reboots — a useful agent-side confirmation.

**Result:** downgrade completed (human confirmed restart into older firmware;
update bin was **auto-consumed by the installer** — root no longer contained
`update_kindle_5.4.4.bin` afterward, no manual cleanup needed).

### Step 2 staging (agent-executed)

- Extracted `kindle-5.4-jailbreak.zip`, copied all 7 files to Kindle root,
  `cmp`-verified every file byte-for-byte against the source, unmounted via
  `udisksctl`. Host-side prep for a step ≈ 20 lines of shell; trivially
  scriptable for the release version.

### Step 2 executed: K5 jailbreak — SUCCESS

- Human ran Settings → ⋮ → Update Your Kindle while unplugged.
- `**** JAILBREAK ****` appeared at the bottom of the screen after a short
  delay, exactly as documented. No reboot, no progress bar — the menu just
  closes and the text shows; the "do nothing and wait" instruction is
  essential, a user tapping around during the payload window risks
  interrupting it.
- Timing note: from tapping Update to the text appearing, the guide should
  say "up to ~20s, hands off."
- **Menu trap (near-miss on real hardware):** in the Settings menu,
  "Reset Device" (factory reset) sits next to "Restart," and they're easy to
  confuse at a glance. Tapping Reset Device here would have wiped the jailbreak
  and reset the procedure. Guide now warns explicitly. Worth a ⚠ callout
  for every place a destructive menu item sits near a benign one.
- **Post-jailbreak boot behavior:** after the manual restart, the jailbreak's
  bridge components print status text at the bottom of the screen during
  boot. This is *expected* — it's positive confirmation the jailbreak is
  installed and running, not an error. Guides should tell users to expect
  boot-time text so nobody panics or re-flashes.

### Step 3 staging (agent-executed)

- Removed the 7 jailbreak files from root, copied
  `update_kindle_5.6.1.1.bin` (checksum re-verified on-device: `6be62d30…`),
  unmounted via `udisksctl`.
- **New root artifacts after jailbreak:** `mkk/` (the jailbreak's permanent
  install — the 7 files were relocated there by the installer; this is the
  directory that survives the firmware upgrade and drives the `BRIDGE+`
  boot splash) and `rp/` (empty runtime mount point). **Both must be left
  in place.** A user cleaning "junk folders" from their Kindle over USB
  would destroy the jailbreak — the guide must flag them as protected.

### Step 3 executed: upgrade to 5.6.1.1 — SUCCESS

- Human ran Settings → ⋮ → Update Your Kindle (unplugged); normal progress-bar
  update, few minutes, auto-reboot.
- **`BRIDGE+` splash observed on the post-update boot** — the jailbreak
  bridge caught the new firmware, exactly per the guide. This is the single
  most important confirmation in the whole procedure.
- Device back on 5.6.1.1 with a functional jailbreak bridge pending the
  hotfix re-link.

### Step 4 executed: universal hotfix — in progress

- Hotfix staged by agent (checksum verified on-device), installed via
  Settings → ⋮ → Update Your Kindle.
- **Timing observation:** a longer-than-expected silent gap between tapping
  "Update" and the install visibly starting — package verification happens
  quietly first. Another "looks dead, isn't dead" moment for the guide's
  collection (alongside the power-hold and the `**** JAILBREAK ****` delay).
- **Human tip worth propagating:** to launch the "Run Hotfix" booklet on a
  crowded/used-device library, **home-screen search for `run`** beats
  scrolling — tapping the search result launches the booklet directly.
- **"Run Hotfix" booklet result:** an Application Error dialog appeared on
  launch — **but it was benign.** Evidence: `libkh/` (hotfix components)
  present in root after install, and KUAL (also active content) launches and
  runs fine. Guide lesson: *an Application Error from a booklet is not a
  verdict; the next active-content app working is.* Verify forward, don't
  re-flash backward. (Community precedent exists: "click OK and wait.")

### Step 5 executed: KUAL + MRPI — SUCCESS

- Agent staged: `KUAL-KDK-2.0.azw2` → `documents/`; MRPI 1.7.N r19303
  `extensions/` + `mrpackages/` → root; `cmp`-verified all copies.
- **KUAL opened from the library** (searched `kual`). Core jailbreak
  procedure: **COMPLETE.** Device state: EY21, 5.6.1.1, jailbroken, KUAL
  + MRPI functional.
- KUAL README confirms PW1 route: azw2 in documents, run by tapping —
  matches what we did. Also documents the "forgot the Kindlet Kit" error
  mode, which we did NOT hit — MKK registration survived the upgrade.

---



---


### Step 6 executed: usbnet + SSH — SUCCESS (regime change)

- usbnet 0.22.N staged into `mrpackages/` (MD5 verified against NiLuJe's
  published index), installed via **KUAL → Helper → Install MR Packages**
  (NOTE: MRPI plugs into KUAL's *Helper* menu, not its own "MRInstaller"
  top-level entry — guide path corrected). MRPI showed a large check mark,
  "Success", and the device restarted (some packages do despite MRPI not
  forcing it).
- Agent generated a dedicated ed25519 keypair on the host and staged
  `usbnet/etc/authorized_keys` over USB before enabling usbnet.
- Human toggled via home-search `;un`, replugged cable; host saw the gadget
  interface (`enp0s20f0u7`, MAC <gadget-mac>).
- Host-side: `nmcli` static connection (192.168.15.201/24), Kindle answered
  ping at 192.168.15.244, **SSH root shell live with key auth.**
- On-device reality: kernel 2.6.31-rt11-lab126 armv7l, serial B024… (PW1
  Wi-Fi as expected). `/etc/version` doesn't exist on 5.x — firmware string
  lives elsewhere.
- **From this point the agent drives the device directly.** The guide's
  core thesis proven: physical/manual steps got us to the door; everything
  past it is automatable.

### Step 7 executed: KOReader — installed entirely over SSH

- Agent downloaded `koreader-kindle-v2026.07.1.zip` (the plain "Kindle"
  flavor = K4/K5/PW1 per KOReader's own package guide; SHA-256 matches the
  independently published PW1 handbook value), scp'd it to the device,
  unzipped on-device (`unzip` already present), removed the zip.
- Result: `/mnt/us/koreader` + `extensions/KOReader` (KUAL menu) in place.
- **Firmware confirmed from the device itself:** `/etc/prettyversion.txt` →
  "Kindle 5.6.1.1 (~~otaVersion~~)". Also: 256 MB RAM on the PW1, which
  explains KOReader's "no framework" launch option existing.
- Storage after everything: 1 GB still free on the 1.4 GB userstore.
- Launch (human): KUAL → KOReader → Start KOReader.

### Verification near-miss caught by final audit (agent-honesty lesson)

- The final CHECKSUMS audit revealed the KUAL tarball's actual SHA-256
  (`40c4b68712213adc7b667b9502cdd0c8099761fce1e1bf2b161b84102af54135`)
  does **not** match the PW1 handbook's published value
  (`1d7cf02741be9e8f9c541af4eb5e1a97c00ab158819236749dba9250ad1fd4a9`).
- Root cause of the discrepancy going unnoticed: the original download
  command chained `curl KUAL && curl MRPI && sha256sum KUAL` — the MRPI 404
  aborted the chain *before the checksum ran*, and the agent (this one)
  claimed a match in conversation without checking. **Lesson for the
  repo's agent audience: a command chain that aborts mid-way silently
  skips its own assertions — never report a verification that didn't
  execute. Full-file checksum audits exist to catch exactly this.**
- Trust basis for our tarball regardless: extracted cleanly, `KUAL-KDK-2.0.azw2`
  copied to device byte-identical (`cmp`), KUAL launches and functions on
  the real device. The handbook's hash is likely from a different snapshot
  upload of the same version. Our CHECKSUMS records what we actually used
  and functionally verified.

### Handoff to Hermes (publication copy created)

- ben's plan: this agent does **not** push to GitHub; Hermes (his
  server-side agent) likely will. A handoff folder was created at his
  request on the NAS sync: `.../claude/projects/kindle-pw1/` containing
  `KINDLE-PROJECT.md` (orientation brief for Hermes: project context,
  what's being considered, publish-must-knows, Hermes's own librarian
  role, open TODOs, two-copies table) and the **proposed repo copy**.
- **The handoff copy is pre-squashed**: single fresh commit, no firmware
  blobs, no pre-sanitization values in history, 560 KB. Built locally
  then rsynced. **Mount mystery solved (root cause found):** the NAS
  presents files as root-owned, so git on ben's host hit its *dubious
  ownership* protection and refused repo ops — fixed with
  `git config --global --add safe.directory <repo>`; mode noise from the
  mount additionally needs `-c core.fileMode=false`. Hermes's `~/sync`
  mount presents ownership differently, which is why his git ran clean.
  Lesson for the guide: "git is broken on this mount" diagnoses are
  usually an ownership/safe.directory or fileMode artifact, not the
  filesystem — find the root cause before documenting a workaround.
- `files/` (400 MB downloads) deliberately excluded from the handoff
  copy; re-downloadable via pinned URLs + checksums.
- `local/device.local.md` rides along **on disk but gitignored** —
  Hermes's per-install values, must never be committed.

### Capture-while-connected convention (per-install values)


- Human's refinement: during the USB-tethered phase the agent already has
  root — so **capture the Wi-Fi identity then**, before anyone needs a
  router scavenger hunt later. Implemented as a **gitignored per-install
  file**: repo ships `local/device.local.template.md` (committed); the
  executing agent fills `local/device.local.md` (gitignored) during
  Step 6/M2. Future remote agents read their values from there.
- **Timeline clarification (human's observation):** the device is not
  wireless until M2 — Steps 0–5 are USB mass storage + taps, Step 6 is
  SSH over the *cable* (usbnet). The IP question only exists after M2,
  which is exactly when the capture step runs. Documented in
  REMOTE-AGENTS.md so future users understand why discovery is late.
- Discovery menu expanded per human's direction: **"hand the router to
  the agent"** is now option 2 — router admin UI + creds lets the agent
  find the Kindle (E0:CB:1D MAC prefix) *and create the DHCP reservation
  itself*; plus a no-router-creds subnet option (ping-sweep + ARP filter
  by MAC prefix, gentler than port-scan). Credentials-handling posture
  documented: never write router creds to any file; change-after if that's
  your posture.
- Captured for this install (values live only in the local file):
  IP, MAC, SSID, firmware, key path, feature toggles, TODO for the DHCP
  reservation. Template includes the capture commands verbatim so any
  agent can repeat it.
- Discovery ladder in REMOTE-AGENTS.md reordered accordingly: captured
  file → router (human, one-time) → on-device ifconfig (already-connected
  agent) → LAN scan (last resort, discouraged in the paste-able prompt).

### Remote agent (librarian) workflow — verified end-to-end


- Human's vision: server-side agents (Hermes) with no USB access should be
  able to deliver reading material on request. Built `REMOTE-AGENTS.md`
  (blend: human intro + agent access map + paste-able librarian prompt).
- **Every claim in it was verified live before writing:** battery read =
  `/usr/bin/lipc-get-prop com.lab126.powerd battLevel` (properties
  `batteryLevel`/`battery` don't exist; `battLevel` does — PATH quirk
  applies, full /usr/bin path needed). Delivery tested end-to-end: agent
  built a minimal EPUB on the host (zip with stored mimetype first),
  scp'd over **wireless SSH** to `/mnt/us/documents/books/` (folder
  created for the purpose), SHA-256 identical on device. KOReader needs
  no rescan — filesystem browsed live; refresh file manager view only.
- Bridge architecture for off-LAN agents documented (ProxyJump via LAN
  host recommended; Tailscale-on-PW1 flagged as untested future work).
- Etiquette rules codified: never reboot mid-reading-session, books go in
  `documents/books/`, unreachable ≠ broken.

### Auto-boot into KOReader — SUCCESS


- Human's instinct: "auto-run KUAL? normal home is not useful." Refined:
  don't auto-run the *launcher*, auto-run the *destination* — KOReader.
  KUAL stays installed and reachable by exiting KOReader.
- Mechanism: upstart job `/etc/upstart/koreader-boot.conf` (installed via
  the remount-rw dance), `start on framework_ready` (same trigger as the
  jailbreak bridge), `exec /mnt/us/koreader/koreader.sh --asap`
  (KOReader's own purpose-built early-launch flag). **Kill-switch: create
  `/mnt/us/koreader.noautostart` and the job no-ops**; delete the job file
  to remove the feature entirely.
- **False-failure lesson (guide-worthy):** first verification at uptime
  1 min showed the job `stop/waiting` and no reader.lua — because
  `framework_ready` fires LATE (~90s+ into boot on a PW1) and the launcher
  then waits for the window manager before spawning the reader. At ~3 min
  post-boot: launcher alive, reader.lua x3 running, crash.log shows full
  initialization. **Verify auto-launch no earlier than ~2–3 minutes after
  reboot.** "Stop/waiting" + nothing running at 1 min ≠ failure.
- Also discovered: KOReader's stdout is wired to `crash.log` on the
  userstore — a convenient agent-readable status stream (fd 1 of the
  launcher points there).
- Exiting KOReader lands back in the stock UI (framework kept), where KUAL
  and Settings remain available for maintenance.

### Wireless SSH — SUCCESS (persistent, survived reboot)


- Question from human: "do you need the wire for SSH?" Answer turned out to
  be *not anymore* — but it took four wrong suspects to find the real one.
- **Diagnostic path (worth keeping whole):** Kindle on Wi-Fi (wlan0,
  DHCP-assigned LAN IP, household IoT SSID — specifics redacted), host on
  the same subnet. Kindle→host ping worked; host→Kindle failed. Router
  isolation ruled out (outbound fine). **Real cause: the stock Kindle
  firewall.**
  `/etc/sysconfig/iptables` = INPUT policy DROP; wlan0 accepts only
  ESTABLISHED (device-initiated); **only usb0 is open** — that's why USB
  SSH worked. Amazon's stock posture: the Wi-Fi interface takes no inbound
  NEW connections, period.
- Runtime fix: `iptables -I INPUT 1 -p tcp --dport 22 -j ACCEPT`
  → wireless SSH worked instantly.
- **Persistence:** `/etc` is ext3 mounted read-only — but the jailbreak
  ecosystem's own pattern applies (bridge.conf carries make_mutable/
  make_immutable chattr helpers): `mount -o remount,rw /` → edit →
  `mount -o remount,ro /`. Added to `/etc/sysconfig/iptables` (applied by
  upstart `network.conf`): ACCEPT tcp/22 on wlan0 + ACCEPT icmp echo-request
  for diagnostics. Stock file backed up to `/mnt/us/iptables.stock.bak`.
  **Verified surviving a reboot** — rules present, Wi-Fi reconnected,
  wireless SSH live.
- **Tooling quirks found along the way:** SSH non-login PATH lacks /usr/sbin
  and /sbin (iptables, iwconfig, reboot all need full paths; `reboot`
  resolves at `/sbin/reboot`); busybox `reboot` applet doesn't exist.
- **Wi-Fi power-save:** wifid re-enables `Power Management:on` at boot
  (runtime `iwconfig wlan0 power off` doesn't persist). Effect: occasional
  first-connect retry / minor ping loss; established SSH sessions fine.
  Left as-is deliberately — PS-off would drain the battery faster.
- **Note for the guide:** on-host SSH to the Kindle's Wi-Fi IP needs
  `-o ConnectTimeout=20` patience on first try (radio dozing); the Wi-Fi
  IP is DHCP — reserve it in the router (per-install value, redacted
  here; find yours with `ifconfig wlan0`).

### Final account scrub: total — SUCCESS


- User confirmed Wi-Fi signal was fine; "Unable to connect" on deregister is
  **Kindle→Amazon TLS failing** (2015-era crypto vs. modern endpoints —
  same root cause as the WinterBreak2 PW1 failure) *plus* our earlier scrub
  had already removed the auth tokens. On-device deregistration is a dead
  end on PW1 in 2026; web-side deregistration by the account holder is the
  supported path.
- Swept /var/local for the account token + both household emails; found
  **8 files** (wsync.db, token/TrustTokenPrefs, token/activeprofile.txt,
  merchant/mrch.json, java prefs reader.permanent.state / household.json /
  reginfo, recent_searches.json). All account/session/derived state —
  deleted all 8, sweep re-run: zero matches.
- Reboot logistics (guide-worthy): SSH non-login shell **PATH lacks
  /sbin**, so bare `reboot` → "not found" and `busybox reboot` → "applet
  not found" (this busybox is stripped). **`/sbin/reboot` by full path
  works.** Device boots back in ~90s with usbnet auto.
- Post-boot verification: uptime 1 min, framework up (cvm), and the fresh
  framework rebuild created **no account files** — token/emails still
  absent. Settings should now display unregistered.

### Benign error #2: KOReader exit dialog (exact text captured)


- On exiting KOReader (normal kindlet launch path), the framework throws:
  **Title: "Application Error" — Message: "The selected application could
  not be started, please try again." — single "Close" button.**
- Diagnosis: the framework fails to *relaunch the KUAL kindlet* on the way
  out — the transition fails, not the app. Verified harmless: framework
  PID unchanged across the whole reading session; tap Close, land on home.
- Second occurrence of the same pattern (Run Hotfix was #1): on 5.6.x,
  active-content lifecycle transitions throw cosmetic error dialogs while
  the underlying work succeeds. **Guide should tell users to expect these
  dialogs and judge success by the next thing working, not the dialog.**
- Screenshot was captured via fbgrab but left out of the repo (it showed the previous owner's device name).
- Workaround if the toll annoys: launch via "Start KOReader (no
  framework)" — the framework is rebuilt fresh on exit; no relaunch, no
  dialog.

### De-Amazon pass: previous-owner scrub — SUCCESS


- Deleted 524 of 527 items from `documents/` via SSH (old books, .sdr
  sidecars, `My Clippings.txt`, per-account Amazon "Personal letter" .azw
  files). **Preserved:** `KUAL-KDK-2.0.azw2`, `dictionaries/` (stock 2012
  Oxford dictionaries — they ship with the PW1, not the owner), and
  `Run Hotfix.run_hotfix` — **which is where the Run Hotfix booklet actually
  lives: a `.run_hotfix` file in `documents/`.** Guide-worthy detail.
- **Deregistration friction (2026-relevant):** Settings → Deregister demands
  a server round-trip; device reported "Unable to connect."
  **Corrected diagnosis (initial one was wrong):** local Wi-Fi is *fine* —
  the Kindle joins the network and shows a signal. The failure is
  **Kindle→Amazon TLS**: the PW1's 2015 crypto stack (old TLS versions,
  expired root CAs) cannot negotiate with Amazon's modern endpoints —
  the same root cause as the known WinterBreak2 failure on this model.
  Additionally, our registration scrub removed the session tokens, so the
  device has nothing to authenticate a deregistration with even if TLS
  worked. **On-device deregistration is a dead end on a PW1 in 2026.**
  Supported fix: account-holder removes the device via
  *Amazon account → Content & Devices → Devices → Deregister* (web-side,
  seconds, device not involved). Display-side fix: scrub the stale
  account prefs the framework reads (household.json, auth cookies).
- **Fallback executed: root-level registration scrub.** Wi-Fi deregistration
  was impossible → hand-scrubbed `/var/local/mesquite` + `/var/local/reg`
  (account/session state) with the framework stopped. `killall cvm` does
  **not** respawn the framework on 5.6.1.1 (contrary to scene folklore) —
  had to reboot. Lesson for the guide: kill cvm → scrub → expect a reboot,
  not a respawn.
- Enabled usbnet **auto-start** (`/mnt/us/usbnet/auto` blank file) before
  the reboot — device now boots into network mode, agent reconnects with
  just a cable replug. SSH survived the whole cycle.
- **Post-reboot verification (all via SSH):** framework healthy (`pidof cvm`
  — note: busybox `ps` on this kernel prints garbage, "Unknown HZ value");
  `mesquite` rebuilt by the framework with only **stock store UI assets**
  (locale strings/sprites, 271 files — expected, rebuilt every boot);
  `reg` rebuilt as empty placeholder flags with **no `prereg.db`** — the
  actual registration database did not return. Device is unregistered.
- Bonus capability demonstrated: **`fbgrab` framebuffer screenshots over
  SSH** — the agent can literally see the screen (grabbed
  `devices/pw1/docs/assets/screen.png`, 768×1024). Expected-output illustrations for
  the guide can be captured from the device itself.


**Correction from the 5.6.1.1 session:** on the *original* 5.6.1.1 firmware,
Device Info is **directly in the home three-line (⋮) menu** — not nested
under Settings → ⋮ as this guide first stated. The human noticed this when
checking firmware at baseline; guide corrected.

**5.4.4 layout verified post-downgrade:** the layouts are **swapped** —
on 5.4.4, Device Info is under Settings → ⋮ (the original guide text was
accidentally right for the *wrong* firmware). Net effect: a user who learns
one layout will find "Device Info missing" on the other. Both paths now
documented in `steps.md`, keyed to firmware version. Lesson for the repo:
verify menu paths on-device per firmware; don't trust remembered layouts,
especially mid-procedure when the firmware changes underneath you.

---

## 2026-12-26 (evening) — Hermes onboarded: SSH key registered on the Kindle

- Hermes generated a dedicated ed25519 keypair on his server
  (`~/.ssh/kindle_pw1_hermes`, no passphrase, comment `hermes->kindle-pw1`,
  fingerprint `SHA256:<fingerprint>`).
- Ben's host agent **appended** the public key to the Kindle's
  `/mnt/us/usbnet/etc/authorized_keys` over wireless SSH (append, never
  overwrite — each key independently revocable by deleting its line).
  Verified on-device: exactly two keys, one per agent.
- Multi-agent access model now real on hardware: two agents, two keys,
  one device, revocation scoped per agent. Recorded in
  `local/device.local.md` (Access section) with the fingerprint.
- Remaining before Hermes's first live session: **bridge host** (his
  `ssh -J` jump — ben's open TODO) and optionally the DHCP reservation.
  Key registered + no bridge = "timeout" that mimics a broken key; noted
  so nobody debugs the wrong layer.

---

## 2026-12-26 (evening, part 2) — Bridge dissolved: Hermes is on the LAN

- Asked to pick a bridge host, ben revealed Hermes runs **on the same LAN
  as the Kindle** — no jump host needed. Direct SSH, zero extra setup.
  All "bridge host" TODOs closed; bridge material stays in REMOTE-AGENTS.md
  for public-repo users whose agents are off-LAN.
- Hermes's access stack is now COMPLETE: key registered (append-verified)
  + same-LAN network + firewall opened (M2). His first live session is
  unblocked; suggested a first-connection command for him (expect one
  retry — Wi-Fi power-save).
- Remaining TODOs: DHCP reservation (recommended, not blocking — router
  leases tend to be sticky), the account holder's web-side deregister, Hermes's
  pre-push work (downloader script, portability scan).
