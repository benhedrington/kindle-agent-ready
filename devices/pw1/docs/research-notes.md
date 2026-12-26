# Research notes — PW1 jailbreak, Dec 2026 survey

## Verified file sources & checksums (as used by us)

| File | Source | SHA-256 |
|---|---|---|
| `update_kindle_5.4.4.bin` | s3.amazonaws.com/G7G_FirmwareUpdates_WebDownloads | `a423c81903fcba48b0b9f9d5b9ce06503dc00eab468c02d0cf6adb05d2ade3a8` |
| `update_kindle_5.6.1.1.bin` | same S3 bucket | `6be62d30df26894b08083dbc55d23774756710c3a44c9a1d0075dd02d12090c9` (217,523,739 B) |
| `kindle-5.4-jailbreak.zip` | kindlemodding.org Legacy K5 Jailbreak page | `b4bb064df53eb708c762364a55cc9478648ea347c11c92e2e771f5a0b20d1824` |
| `Update_hotfix_universal.bin` | github.com/KindleModding/Hotfix releases (latest) | `94d5c05254b70c4905392515411f620168ac238db62c7dcbc48a1e31d5de6c59` (3,743,762 B) |

Additional packages used (verified functionally on-device; hashes in
devices/pw1/CHECKSUMS.sha256 are what we actually used):

| File | Source | Notes |
|---|---|---|
| `KUAL-v2.7.37.tar.xz` | mr-public storage (NiLuJe snapshots) | our hash `40c4b687…` **differs from the PW1 handbook's published `1d7cf027…`** — see journal 2026-12-26, "verification near-miss"; functionally verified end-to-end |
| `kual-mrinstaller-1.7.N-r19303.zip` | kindlemodding.org (Legacy → Installing KUAL & MRPI) | wiki's static link 404s; live path is under the page directory |
| `kindle-usbnet-0.22.N.tar.xz` | mr-public storage /Touch/ | MD5 matches the published index (`c99d5e97…`); "touch_pw" install bin is the PW1 variant |
| `koreader-kindle-v2026.07.1.zip` | github.com/koreader/koreader releases | plain "Kindle" flavor (K4/K5/PW1); hash matches the PW1 handbook (`1fa9cc27…`) |

All four match the independently verified PW1 handbook
(beepony.github.io, Aug 2026) byte-for-byte. Note the jailbreak zip URL moved:
the wiki's static link 404s; the live path is
`/jailbreaking/Legacy/K5-Jailbreak/kindle-5.4-jailbreak.zip`.

## Compatibility findings

- kindlemodding.org's models table lists **WinterBreak2** as the recommended
  PW1 jailbreak. **Empirically this fails on the PW1**: reports of SSL/TLS
  incompatibility (the method requires live Amazon store access), see
  KindleModding/Winterbreak2 issue #1 (Sept 2026: "Do not use WinterBreak" for
  PW1). The **legacy K5 route** is what actually works and is what all
  successful 2025–2026 PW1 reports use.
- PW1 accepts official Amazon downgrades to 5.4.4 — no exploit needed for the
  downgrade itself. Some older guides downgrade to 5.3.3 instead (jailbreak.mobi
  era); 5.4.4 is the better target (newer base, same jailbreak coverage).
- KOReader package for PW1 is the plain **`koreader-kindle`** flavor
  ("Kindle: Silver/Black K4, Kindle Touch and original Paperwhite").
  Launch methods on legacy JB: KUAL (FW < 5.16.3 — us) or the KOL booklet.

## Source material (scattered; the gap this repo fills)

- kindlemodding.org — Legacy K5 Jailbreak + hotfix pages (canonical)
- beepony.github.io PW1 handbook (Aug 2026) — best single writeup; has the
  checksums; a blog, not a repo
- oakreef.ie/bog/kindle-jailbreaking — the writeup everyone links
- rcambrj gist (Nov 2026) — gist.github.com/rcambrj/c42a6ea7…
- issei.space PW1-in-2026 post (Dec 2026)
- MobileRead thread t=186645 (191 pages) + t=367848 (PW1 KUAL troubleshooting)

## GitHub scene survey (Dec 2026)

- **KindleModding org**: WinterBreak 1625★, kindlemodding.github.io 550★,
  AdBreak 74★, Winterbreak2 57★, KPM 42★ (new Kindle Package Manager),
  Hotfix 246★, **jb.sh** 17★ (unified self-contained script, active Dec 2026),
  SpiderCat 23★. Source mirrors exist for K4 and K2/DX/DXG/K3 — **no K5
  mirror**.
- **PW1-adjacent**: sgayou/kindle-5.6.5-jailbreak 431★ (frozen 2017).
- **Trend**: jailbroken Kindles + AI agents — pragyaangaur/inkwell (59★,
  offline AI agent + Doom on a PW1), karlosdb/quiet-kindle (Claude/OpenAI
  "ask about the book" in KOReader), mitanshu7/tailscale_kual 205★,
  crizmo/KAnki, KindleForge (homebrew app store), ShaderCompilation/Verso.

## Gap → opportunity

No structured, versioned, agent-executable PW1/legacy guide exists on GitHub.
Everything is prose/gists/forums. A repo offering: a step machine with
expected outputs and failure modes, pinned checksums, host-side detection /
copy tooling, and real-device verification data — would be the first.
