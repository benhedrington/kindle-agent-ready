# Expected outputs — every screen signal, and what it means

The single most important page for the human. When the agent asks "what do
you see?", find it here. **Anything not in this list deserves a pause.**

## The milestone signals

| # | When | You should see | Meaning |
|---|---|---|---|
| 1 | Baseline, Settings → Device Info | firmware **5.6.1.1**, battery % | correct starting point |
| 2 | After 5.4.4 downgrade | Device Info reads **5.4.4.2** | downgrade landed |
| 3 | Jailbreak step, ~5–20 s after tapping Update Your Kindle, menu closes, screen silent | `**** JAILBREAK ****` at the bottom of the screen | **jailbroken.** No reboot, no progress bar |
| 4 | After 5.6.1.1 upgrade, during the post-update reboot | brief **`BRIDGE+`** splash | jailbreak survived the upgrade — the single most important confirmation |
| 5 | After hotfix "update" | new "book" in library: **Run Hotfix** | hotfix installed; tap it to run |
| 6 | After KUAL files copied | "KUAL" in library (search `kual`), opens to a menu | launcher works — jailbreak fully operational |
| 7 | KUAL → Helper → Install MR Packages | progress, then **large check mark + "Success"** | package installed |
| 8 | KUAL → KOReader → Start KOReader | KOReader file manager (first launch 30–60 s) | reader works |
| 9 | Power on, ~2–3 min (with auto-boot) | KOReader file manager, no taps | appliance mode active |

## Benign error dialogs (look like failure, are not)

**A) On tapping the Run Hotfix book:**

> **Application Error**
> "The selected application could not be started, please try again."
> [ Close ]

Benign. The hotfix's work completes despite the dialog. Judge by what
happens next (KUAL working = success). Observed on real hardware.

**B) On exiting KOReader (normal launch path):** identical dialog, same
reason — the framework fumbles relaunching the launcher on the way out.
Tap Close, land on home. Avoid entirely by using "Start KOReader (no
framework)".

**C) "Unable to connect" during on-device deregistration:** expected dead
end — the PW1 cannot talk to Amazon's servers anymore (TLS era mismatch).
Route: account holder deregisters via amazon.com → Content & Devices.

## "Looks dead, isn't" moments (hands off, wait)

| Moment | How long | What's happening |
|---|---|---|
| After power-hold, before reboot shows | up to ~30 s after release | reboot lands on button *release*, not during the hold |
| After tapping Update Your Kindle | 10–30 s | silent package verification |
| Firmware progress bar | minutes | actual install; never interrupt power |
| Post-update black/blank screen | up to a minute | normal reboot gap |
| Boot to "framework ready" | ~90 s+ | slow little computer |
| KOReader first launch | 30–60 s | building font caches |
| Whole boot to KOReader (auto-boot) | 2–3 min | everything above, stacked |

## Device Info menu location (swaps between firmwares!)

- On **5.6.1.1**: ⋮ menu on Home → Device Info (directly).
- On **5.4.4**: ⋮ → Settings → ⋮ → Device Info.

## Warning signs (stop and report to the agent)

- "UPDATE ERROR" screens during any update step
- "Update Your Kindle" greyed out
- Battery anywhere near low during a firmware step
- No `BRIDGE+` on the post-upgrade boot (jailbreak didn't survive — agent
  will take it from here, do not re-flash anything on your own)
