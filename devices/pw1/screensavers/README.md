# Screensavers: sleep-screen art for the PW1

Sleep-screen art for the reading appliance. On the device, images live in
`/mnt/us/documents/screensaver/` and are delivered over SSH like any other
file (see `REMOTE-AGENTS.md`).

## Format spec (PW1)

- **758x1024, portrait**: the PW1 panel's effective canvas (it crops 10px
  from the right edge natively)
- **Grayscale PNG**: the panel renders one channel; convert upstream so the
  luminance mapping is deliberate, not the device's guess
- Pipeline for color or large sources:
  `magick in.png -colorspace Gray -resize x1024 -gravity center -crop 758x1024+0+0 +repage out.png`
- Numbered prefixes (`01-`, `02-`, ...) pair with KOReader's "cycle
  alphabetically" option for a predictable rotation

## Other devices

Panel sizes differ across Kindle generations. A device added under
`devices/<model>/` needs its own `screensavers/` folder at its own size.
