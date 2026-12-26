# device.local.md — per-installation values (TEMPLATE)

Copy this file to `local/device.local.md` and fill it in during the
USB-tethered phase (Step 6 / Module M2) — the executing agent has root
access then and can capture everything in one command. The filled-in copy
is **gitignored**: it stays on your machine, so the published repo never
contains your network's specifics.

The commands below are for the agent, run over SSH (USB or Wi-Fi):

```sh
ifconfig wlan0          # → inet addr (IP), HWaddr (MAC)
/usr/sbin/iwconfig wlan0    # → ESSID (network name)
```

Fill in:

## Device identity

- Model / nickname:            <!-- e.g. PW1 / EY21 -->
- Serial prefix:               <!-- first 4 chars of /proc/usid, e.g. B024 -->
- Firmware:                    <!-- cat /etc/prettyversion.txt -->

## Network (captured <date>)

- Wi-Fi IP:                    <!-- inet addr from ifconfig wlan0 -->
- Wi-Fi MAC:                   <!-- HWaddr — use this for the router DHCP reservation -->
- SSID:                        <!-- ESSID from iwconfig -->

## Access

- SSH key path (host side):    <!-- e.g. ~/.ssh/kindle_pw1_ed25519 -->
- Bridge host (for remote agents): <!-- your always-on LAN machine -->
- Router admin URL (optional): <!-- e.g. http://192.168.1.1 — NEVER store credentials here -->
- DHCP reservation made?       <!-- recommend doing it in the router with the MAC above -->

## Notes

<!-- anything per-install worth remembering: quirks of your router,
     which SSID the Kindle prefers, etc. -->
