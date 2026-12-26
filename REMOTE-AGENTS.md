# REMOTE-AGENTS.md — the Kindle as a remote agent's drop target

This page is for a *different kind* of agent than `AGENTS.md` covers: one
that lives on a server, has no USB access, no direct line to the Kindle —
but can still act as your **reading librarian**. You ask for a book, an
article, or a document you want to read away from your desk (a plan or
brief the agent wrote, say); it converts, delivers over the network, and tells you where to tap.

Blend note: Part 1 is for the human owner. Parts 2–4 are for the agent
(hand them the whole file; it's self-contained). Everything marked
"verified" was proven on real hardware — see `devices/pw1/journal.md`, 2026-12-26.

---

## Part 1 — For the human: what this enables

> "Put this on my reader."

That's the whole interface. Behind it, your server-side agent (Hermes,
or any remote LLM agent with SSH capability):

1. Acquires/creates the document
2. Converts it to EPUB if needed
3. Delivers it over Wi-Fi to the Kindle — no cable, no taps from you
4. Confirms with title, size, and where to find it

One-minute turnaround, and the device you read it on is a 2012 e-reader
that Amazon abandoned. The requirements on your side: the Kindle's Wi-Fi
must be on (airplane mode = unreachable — that's a feature, it's your
battery), and your server agent needs a bridge into your LAN (see §2).

## Part 2 — The access map (verified)

**The device:** Kindle Paperwhite 1 (EY21), firmware 5.6.1.1, jailbroken,
KOReader installed, boots straight into KOReader.

**When reachable (Wi-Fi on):**
- SSH: `root@<kindle-lan-ip>` port 22, **public-key auth only** (dropbear).
- The IP is DHCP-assigned by your router — find the current one from any
  existing session (`ifconfig wlan0` on the device) and **make it stable
  with a router DHCP reservation** (the device's Wi-Fi MAC, from the same
  `ifconfig` output).
- The device firewall already accepts inbound SSH over Wi-Fi (persistent
  rule; see `devices/pw1/agent/steps.md` module M2).
- **First connection may time out once** — the Wi-Fi radio power-naps.
  Retry before concluding failure. Established sessions are stable.

**Fill in these values before handing this file to your agent:**

| Placeholder | What it is | How to find it |
|---|---|---|
| `<kindle-lan-ip>` | Kindle's Wi-Fi address | see discovery options below |
| `<kindle-mac>` | Wi-Fi MAC (for the DHCP reservation) | same place you found the IP |
| `<bridge-host>` | an always-on machine on the same LAN as the Kindle | you know your machines |

**Finding the Kindle's IP — a menu of ways, pick what fits your setup:**

Note the timeline first: **the device is not wireless until Module M2 of
the procedure.** Steps 0–5 are USB mass storage and on-screen taps; Step 6
is SSH over the *cable*. So the IP question only exists after M2 — which
is exactly when the capture step runs.

1. **Already captured during setup (best case).** If the guide's USB-phase
   agent did its job, the values live in `local/device.local.md` in your
   copy of this repo (gitignored, filled from the template) — IP, MAC and
   SSID, recorded the moment they were cheap to observe. Just use them.
2. **Hand the router to the agent.** Modern routers have local admin web
   UIs (often `http://192.168.1.1` or `http://192.168.0.1`); give the
   agent the URL and credentials, and it can list connected clients, find
   the Kindle by name or by the Amazon MAC prefix `E0:CB:1D` — **and
   create the DHCP reservation itself while it's in there**, closing the
   loop without you touching anything. Works with most consumer routers
   and mesh systems. (Credentials are sensitive: this is a judgment call
   — hand them over for the task, change them after if that's your
   posture. Never let the agent write router credentials into any file.)
3. **You (the human), via your router.** Same UI yourself — the Kindle
   shows as a Kindle-named device or by the `E0:CB:1D` MAC prefix. Make
   the DHCP reservation while you're in there.
4. **Any agent with a machine on the Kindle's subnet (no router creds
   needed):** ping-sweep the subnet and read the ARP table, filtering for
   the `E0:CB:1D` prefix — gentler than a port scan:
   `nmap -sn <lan-subnet>/24` or `ping -b <broadcast>` + `arp -a`.
   (The Kindle must be awake — retry if the sweep misses it.)
5. **Any agent with USB or existing SSH access:** `ifconfig wlan0` on the
   device — exact and instant.
6. **Last resort, port-scan for SSH** (`nmap -p22 <lan-subnet>/24`, try
   the registered key against hits). Noisy and slow — with any of the
   above done once, never needed.

**Keys:** agent public keys live in `/mnt/us/usbnet/etc/authorized_keys`
(OpenSSH format, one per line). Onboarding a new agent = appending its
pubkey (requires existing root access). Give each agent its own key so
you can revoke individually.

**Server-side agents (off-LAN, e.g. Hermes):** pick a bridge —
- **ProxyJump through an always-on LAN host** (recommended):
  `ssh -J user@<lan-bridge-host> root@<kindle-ip>` — the bridge just needs
  SSH + same LAN as the Kindle.
- **Tailscale**: run a subnet router on a LAN host and the Kindle's IP
  becomes tailnet-addressable. (Tailscale directly on the PW1 is an
  untested future experiment — see `devices/pw1/docs/research-notes.md` scene survey.)
- **Router port-forward**: works, not recommended (exposing dropbear).

Fill in your specifics before handing this file to the agent.

**Status commands (verified on-device):**

```sh
/usr/bin/lipc-get-prop com.lab126.powerd battLevel   # battery % (verified)
df -h /mnt/us                                        # free space
pidof reader.lua                                     # KOReader running?
uptime                                               # how long awake
cat /etc/prettyversion.txt                           # firmware identity
fbgrab /mnt/us/shot.png                              # screenshot the screen
```

## Part 3 — The librarian workflow (verified end-to-end 2026-12-26)

**Documents are books too.** A plan, brief or spec the agent produced is
delivered exactly like a book: convert (Markdown → EPUB with `pandoc` or
calibre), name it `Title - YYYY-MM-DD.epub` so it sorts and is
recognisable, and put it in `documents/books/` alongside everything else.
Things that read badly on a 6-inch e-ink screen (wide tables, long code
blocks) should be reflowed into prose or lists first. Offer, don't push:
the human decides what goes on the reader.

**Sleep-screen art.** Images for the reader's sleep screen go in
`documents/screensaver/`, a sibling of `documents/books/` (created during
verification, same SSH delivery). Format: grayscale PNG at the panel's size
(PW1: 758x1024); the spec and pipeline are in
`devices/pw1/screensavers/README.md`, with a few starter images. Numbered
prefixes (`01-`, `02-`) give a predictable order. Putting files there is the
agent's job; *selecting* them as the sleep screen is a KOReader setting the
human chooses on the device. Offer it to new users, but only deliver art on
request.

**Formats, in order of preference:**
1. **EPUB** — KOReader's native format, everything works
2. **PDF, DjVu, CBZ/CBR (comics), FB2** — first-class
3. **MOBI, AZW3** — readable, but second-class citizens
4. **Never:** DRM'd anything, KFX

**Delivery:**
```sh
# convert if needed (calibre on the agent's server):
ebook-convert "input.docx" "Title - Author.epub"
# deliver:
scp "Title - Author.epub" root@<kindle-ip>:/mnt/us/documents/books/
# verify on-device (hash must match the host's):
ssh root@<kindle-ip> 'sha256sum "/mnt/us/documents/books/Title - Author.epub"'
```

- Books live in **`/mnt/us/documents/books/`** (created during
  verification; keeps the reader's root tidy).
- **No rescan/index step needed** — KOReader browses the filesystem live.
  If its file manager is already open, refresh the view (the ⟳ icon) or
  re-enter the folder.
- Tell the human: *file manager → books → tap the title.*

## Part 4 — Paste-able prompt for your librarian agent

> You are my reading librarian, with SSH access to my jailbroken Kindle
> Paperwhite 1 (it runs KOReader and boots straight into it).
>
> **Access:** `root@<kindle-lan-ip>:22`, pubkey auth (your key is registered).
> The Kindle's LAN address (and every other per-install value) is in
> `local/device.local.md` in your copy of this repo — read it from there;
> confirm with me if a connection fails. You reach it via
> `ssh -J me@<bridge-host> root@<kindle-lan-ip>`. The
> device's Wi-Fi sleeps: if the first connection times out, retry once
> before reporting a problem. If it stays unreachable, the device is
> probably in airplane mode — tell me and I'll flip it. If I ever give
> you a wrong address, don't scan my network — ask me to check the
> router.
>
> **What counts as reading material:** books and articles, and also
> documents you produce for me (plans, briefs, specs) when I ask. You may
> offer to put a long document there if it suits a quiet read, but never
> send one unasked. They go in the same folder as books.
>
> **When I ask you to put something on my reader:**
> 1. Convert to EPUB if it isn't one (calibre `ebook-convert`). EPUB/PDF/CBZ
>    are all fine. Never deliver DRM'd files.
> 2. `scp` it to `/mnt/us/documents/books/`.
> 3. Verify the SHA-256 on-device matches your local file.
> 4. Confirm to me: title, size, and "file manager → books → tap the title."
>
> **Etiquette:**
> - Check battery first (`/usr/bin/lipc-get-prop com.lab126.powerd
>   battLevel`); mention it if under 20%.
> - Never reboot the device without asking — I may be mid-book.
> - Never modify or delete anything outside `/mnt/us/documents/books/`
>   (or `/mnt/us/documents/screensaver/`, for sleep-screen art I ask for)
>   unless I explicitly ask.
> - If I ask what's on my reader, list that directory.

## Part 5 — Rules for any remote agent (non-negotiable)

1. The device is a *reading appliance first*. Never interrupt a reading
   session (reboots, framework restarts) without human approval.
2. Protected paths (never touch): everything in `AGENTS.md` rule 3, plus
   `/etc/sysconfig/iptables` unless the human asks for firewall changes.
3. Unreachable ≠ broken. Airplane mode is a battery feature; sleep is
   normal. One retry, then report to the human.
4. Books and documents go in `documents/books/`; sleep-screen art goes in
   `documents/screensaver/`. Nothing else goes on the userstore without
   asking.
