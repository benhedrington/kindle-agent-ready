# Step machine — agent-facing, all commands, verified 2026-12-26

Execute sequentially. A step is complete only when its EXPECTED OUTPUT is
observed (human confirms screen states; you confirm host states). All
host-side commands assume Linux + udisks2. Kindle mount point:
`/run/media/$USER/Kindle` (referred to as `$KINDLE` below).

Prerequisite guard for every firmware-writing step (1, 3, 4):
**battery ≥ 30% (human-confirmed), airplane mode ON.**

---

## Step −1 — Fetch the pinned files (host)

```sh
tools/download-files.sh pw1
```
Downloads everything in `devices/pw1/downloads.tsv` into `files/`
(gitignored, ~400 MB) and verifies each file against
`devices/pw1/CHECKSUMS.sha256`. Any download failure or hash mismatch exits
non-zero and deletes the bad file: **stop and investigate, never continue.**
Note the Hotfix URL tracks upstream's `latest` release; if upstream ships a
new one the hash will mismatch by design: re-verify the new build before
updating the pin.

## Step 0 — Baseline

**Host:** verify mount:
```sh
lsblk -o NAME,SIZE,MOUNTPOINTS,LABEL | grep -i kindle
```
**Human:** reads firmware + battery from Device Info (on 5.6.1.1: ⋮ →
Device Info); sets airplane mode ON.

EXPECT: firmware 5.6.1.1, battery ≥ 30%, root clean (no stray
`*.bin`/`update.bin.tmp.partial`).

## Step 1 — Downgrade to 5.4.4

**Host:** verify + stage (stay plugged in for this step!):
```sh
sha256sum update_kindle_5.4.4.bin   # a423c81903fcba48…
cp update_kindle_5.4.4.bin "$KINDLE/" && sync
sha256sum "$KINDLE/update_kindle_5.4.4.bin"   # re-verify ON DEVICE
```
**Human:** with cable still connected, hold power ~15 s **past** the
charging LED going off, then release. The reboot lands on *release*,
possibly seconds later. Do not re-hold; wait ~30 s before concluding
anything. The updater installs on boot (minutes), then reboots itself.
The `.bin` self-deletes after install.

EXPECT: Device Info reads **5.4.4.2** (on 5.4.4: ⋮ → Settings → ⋮ → Device
Info). Kindle remounts automatically if the cable stayed in.

FAIL playbook: boots back to 5.6.1.1 → re-copy with checksum verify, retry
the hold. Never interrupt power during the install screen.

## Step 2 — K5 jailbreak

**Host:** extract `kindle-5.4-jailbreak.zip`, copy ALL 7 files to `$KINDLE/`
root, `cmp`-verify each, then unmount + have human unplug:
```sh
udisksctl unmount -b /dev/sda1
```
**Human (unplugged):** Home → ⋮ → Settings → ⋮ → **Update Your Kindle**.
Menu closes; screen sits silent up to ~20 s. Then the bottom of the screen
shows `**** JAILBREAK ****`. Then Settings → ⋮ → **Restart** (⚠ NOT "Reset
Device", which sits nearby and would wipe everything).

EXPECT: `**** JAILBREAK ****`; clean reboot; **boot-time text at the bottom
of the screen afterward is the bridge initializing — healthy, expected.**

New protected root artifacts appear (never delete): `mkk/` (the jailbreak's
permanent install — the 7 files are relocated there), `rp/`.

## Step 3 — Upgrade back to 5.6.1.1

**Host:** remove the 7 jailbreak files from `$KINDLE/` root, copy
`update_kindle_5.6.1.1.bin` (SHA-256 `6be62d30df26894b…`, 217,523,739 B),
verify on-device, unmount, human unplugs.

**Human:** Settings → ⋮ → Update Your Kindle. Silent verification gap
(~10–30 s), then a normal progress-bar update, minutes, auto-reboot.

EXPECT: Device Info reads **5.6.1.1** again; **`BRIDGE+`** splash on the
first post-update boot (the critical confirmation). `libkh/` appears in
root afterward (hotfix library — protected).

## Step 4 — Universal hotfix

**Host:** confirm root has no other `.bin`; copy
`Update_hotfix_universal.bin` (SHA-256 `94d5c05254b70c49…`); unmount;
human unplugs.

**Human:** Settings → ⋮ → Update Your Kindle (confirm "Update" if asked).
When done, launch the **Run Hotfix** booklet — on a crowded library,
home-search `run` and tap the result.

EXPECT: a benign "Application Error — the selected application could not be
started" dialog MAY appear on launch (verified benign — see
expected-outputs.md). The verdict comes at Step 5: KUAL working = success.

## Step 5 — KUAL + MRPI

**Host:** copy `KUAL-KDK-2.0.azw2` → `$KINDLE/documents/`; copy MRPI's
`extensions/` and `mrpackages/` → `$KINDLE/` root; verify; unmount; unplug.

**Human:** open KUAL from library (search `kual`).

EXPECT: KUAL menu opens. **Core jailbreak procedure complete.**

NOTE: future packages install as: `.bin` → `$KINDLE/mrpackages/` over USB →
**KUAL → Helper → Install MR Packages** (or home-search `;log mrpi`).
Success = big check mark screen. Expect a possible auto-restart.

## Step 6 — usbnet + SSH (agent regime change)

**Host:** stage `Update_usbnet_0.22.N_install_touch_pw.bin` (from the
kindle-usbnet Touch/PW1 package — MD5 `c99d5e97f7aadfd3599ac81d15946c82` for
the r18981 tarball) into `mrpackages/`; unmount; human installs via KUAL →
Helper → Install MR Packages; replug.

**Host:** generate a dedicated ed25519 keypair; write pubkey to
`$KINDLE/usbnet/etc/authorized_keys`; `touch $KINDLE/usbnet/auto` (usbnet
at every boot); unmount.

**Human:** home-search `;un`, then replug the cable.

**Host:** bring up the link:
```sh
nmcli connection add type ethernet ifname <iface> con-name kindle-usbnet \
  ipv4.method manual ipv4.addresses 192.168.15.201/24 ipv6.method disabled
nmcli connection up kindle-usbnet
ssh -i ~/.ssh/kindle_pw1_ed25519 root@192.168.15.244
```
EXPECT: root shell, key auth. From here the agent drives the device.

## Step 7 — KOReader

**Host (all over SSH/scp):** download the plain **`koreader-kindle`**
release (NOT `kindlepw2`, NOT `kindlehf` — plain = K4/K5/PW1 build;
verified: v2026.07.1, SHA-256 `1fa9cc2748ffa42e…`), scp to `/mnt/us/`,
unzip on-device (`unzip` exists), remove zip.

EXPECT: `/mnt/us/koreader` + `extensions/KOReader` present.
**Human:** KUAL → KOReader → Start KOReader (first launch 30–60 s).

---

# Optional modules (post-core)

## M1 — De-Amazon (previous owner scrub)

Over SSH: purge old books from `/mnt/us/documents/` **except**
`KUAL-KDK-2.0.azw2`, `Run Hotfix.run_hotfix`, `dictionaries/` (stock 2012
Oxford dictionaries — they ship with the device).

Deregistration: on-device deregistration is a **2026 dead end** (TLS). The
account holder removes the device via amazon.com → Content & Devices →
Devices → Deregister. Local display-name scrub (surgical, verified):
delete `/var/local/wsync.db`, `/var/local/token/TrustTokenPrefs`,
`/var/local/token/activeprofile.txt`, `/var/local/merchant/mrch.json`,
`/var/local/java/prefs/reader.permanent.state`,
`/var/local/java/prefs/household.json`, `/var/local/java/prefs/reginfo`,
`/var/local/recent_searches.json` — then `/sbin/reboot` and verify zero
account tokens in `/var/local` after the fresh boot.

## M2 — Wireless SSH

Stock firewall blocks inbound wlan0 (INPUT policy DROP; only usb0 open).
Persistent fix (remount dance — rootfs is ro ext3):
```sh
mount -o remount,rw /
# add to /etc/sysconfig/iptables, before COMMIT:
#   -A INPUT -i wlan0 -p tcp -m tcp --dport 22 -j ACCEPT
#   -A INPUT -i wlan0 -p icmp --icmp-type echo-request -j ACCEPT
mount -o remount,ro /
/usr/sbin/iptables-restore < /etc/sysconfig/iptables
```
Stock file backup: `/mnt/us/iptables.stock.bak`. The Kindle's Wi-Fi IP is
DHCP — find it with `ifconfig wlan0` on-device and reserve it in your
router; discover its SSID from the same output or the device's Wi-Fi
settings. First connect may need a retry (Wi-Fi power-save — deliberately
left enabled for battery).

**Capture step (do this while you have access):** record the device's
Wi-Fi identity — IP, MAC, SSID — into `local/device.local.md` (copy from
`local/device.local.template.md`; the filled copy is gitignored). This is
the moment the values are cheapest to obtain; every future agent —
including remote ones with no other discovery path — reads them from
there. Then get the DHCP reservation made so the address never changes:
either ask the human to do it in the router UI, or — if the human hands
you the router's admin URL and credentials — **do it yourself** (find the
Kindle by the `E0:CB:1D` MAC prefix in the client list). Never write
router credentials into any file.

## M3 — Auto-boot into KOReader

Install `/etc/upstart/koreader-boot.conf` (remount dance):
```
description "Boot into KOReader (reading appliance, framework kept)"
start on framework_ready
stop on stopping framework
pre-start script
    if [ -f /mnt/us/koreader.noautostart ]; then exit 1; fi
end script
exec /mnt/us/koreader/koreader.sh --asap
```
Then `/sbin/initctl reload-configuration`. **Verify at 2–3 min post-boot,
not earlier** — framework_ready fires late and the launcher waits for the
window manager. Exiting KOReader returns to stock UI (KUAL, Settings).
Kill-switch: `touch /mnt/us/koreader.noautostart`.
