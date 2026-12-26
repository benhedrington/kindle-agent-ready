# The PW1 route, condensed

Device: Kindle Paperwhite 1st Gen, model EY21 ("PW1", Kindle nickname "PW").
Final firmware: **5.6.1.1** (Amazon EOL — no further updates will ever ship).
The K5 jailbreak covers firmware 5.0.0–5.4.4.2, so on 5.6.1.1 the route is:

```
airplane mode ON
      │
      ▼
downgrade to 5.4.4  ── official Amazon .bin, power-hold trigger
      │
      ▼
K5 jailbreak        ── NiLuJe's kindle-5.4-jailbreak.zip → "Update Your Kindle"
      │                screen shows **** JAILBREAK ****
      ▼
upgrade to 5.6.1.1  ── official Amazon .bin, BRIDGE+ flashes on next boot
      │
      ▼
universal hotfix    ── Update_hotfix_universal.bin, then "Run Hotfix" booklet
      │
      ▼
KUAL + MRPI         ── launcher + package installer
      │
      ▼
KOReader           ── plain "koreader-kindle" package, launched from KUAL
```

Total wall-clock: roughly 30–45 minutes excluding charging.

## Key facts learned the hard way (by others; verify as we go)

- **WinterBreak2 is listed for the PW1 in the kindlemodding.org models table
  but reportedly fails on this model** (TLS/SSL incompatibility; it needs live
  Amazon store access). Multiple independent reports. The legacy K5 route is
  the reliable one. See `research-notes.md`.
- The PW1 accepts *official downgrades* — you can flash 5.4.4 from 5.6.1.1
  with a stock Amazon firmware image. No exploit needed for that part.
- The jailbreak survives the upgrade back to 5.6.1.1 because the jailbreak
  installs a bridge ("BRIDGE+" visible at boot) that re-links itself; the
  hotfix completes that process.
- After every future OTA update the hotfix booklet must be re-run — moot for
  the PW1, which will never see another OTA.
