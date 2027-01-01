# Tailscale for MustardOS

MustardOS 2606.0 (Andromeda) removed the bundled Tailscale Web Service (`MustardOS/internal` commit `40996994`, 20 Oct 2026). This application brings it back as a standalone app with its own copy of the official static `tailscale`/`tailscaled` arm64 binaries, so later OS updates do not break it.

Tested on the Anbernic RG34XXSP running MustardOS 2606.0 and the Anbernic RG35XX H running MustardOS 2612 (Supernova). It should work on any H700/A133 arm64 device running MustardOS.

## Install

1. Download `Tailscale.muxapp` from the [latest release](https://github.com/mja00/muos-tailscale-plugin/releases/latest).
2. Copy it to the `ARCHIVE` folder on SD1.
3. Open **Applications > Archive Manager** and install it.
4. Open **Applications > Tailscale**.

## Update

From v1.0.3, open **Applications > Tailscale**. When a newer release exists, the menu shows **Update available**; choose **Update to vX.Y.Z**. The app downloads the release from GitHub, checks its SHA-256, swaps itself in place, keeps your login, and restarts Tailscale if it was running. **Check for Updates** does the same on demand.

v1.0.5 and earlier do not open on MustardOS 2612. There, follow steps 2 to 4 below. MustardOS moves your startup scripts when you update it or restore a backup, so **Start on Boot** should stay on; if the menu shows it as off, turn it on again.

On v1.0.2 or earlier, update by hand once:

1. Open **Applications > Tailscale** and choose **Stop Tailscale**, so the old daemon is not left running alongside the new CLI.
2. Download the new `Tailscale.muxapp` from the [latest release](https://github.com/mja00/muos-tailscale-plugin/releases/latest) and copy it to the `ARCHIVE` folder on SD1, replacing the old one.
3. Open **Applications > Archive Manager** and install it. Your login and settings are kept.
4. Open **Applications > Tailscale**, choose **Start Tailscale**, then **Connect** if it does not reconnect on its own.

## Build

```sh
./build.sh
```

Downloads the pinned Tailscale release from `pkgs.tailscale.com`, checks its SHA-256, and writes `dist/Tailscale.muxapp`. To change the version, override both `TS_VERSION` and `TS_SHA256`. Set `APP_VERSION=vX.Y.Z` to stamp a release version; without it the build is marked `dev` and never updates itself.

## Use

The app opens a menu in Mustard Terminal:

| Button | Action |
|--------|--------|
| D-pad  | Move   |
| Start  | Select |
| B      | Back / exit |

- **Start Tailscale** starts the daemon.
- **Log In** shows a QR code and login URL. Scan it with your phone and approve the device; press B to cancel.
- **Start on Boot** installs `MUOS/hook/startup/tailscale.sh` (`MUOS/init/tailscale.sh` on 2606), which waits up to 2 minutes for Wi-Fi before starting the daemon. This also turns on **Advanced > User Init Scripts** (**User Hook Scripts** on 2612), because these scripts only run when it is on.
- **Disconnect**, **Log Out** and **Stop Tailscale** do what they say.

Once the daemon has started, `tailscale` is linked into `/usr/bin`, so the normal CLI works over SSH:

```sh
tailscale status
tailscale ip -4
```

## Details

- Node state lives in `MUOS/application/Tailscale/state`. If you upgraded in place from 2601 and `/opt/muos/config/tailscale` still exists, it is copied over on first start so the device keeps its identity.
- The daemon uses the kernel TUN device when available and falls back to userspace networking otherwise. In userspace mode other tailnet devices can still reach this device (SSH, SFTP, Syncthing), but outbound traffic from the device does not route through the tailnet.
- To use Headscale or another control server, put its URL on the first line of `MUOS/application/Tailscale/login_server`.
- Daemon log: `/tmp/tailscaled.log`.

## Releases

A daily workflow checks `pkgs.tailscale.com` and opens a `chore: bump tailscale to X.Y.Z` PR when a new stable version ships. The PR's build run smoke-tests the archive on an arm64 runner with `test/smoke.sh`, which installs the app, starts the daemon, checks the `status --json` fields the menu reads, and drives the menu through a pseudo-terminal until it shows a login URL. It cannot cover the device's 4.9 kernel or MustardOS, so the run also uploads `Tailscale.muxapp` to try on a device. After merging, push a `vX.Y.Z` tag and the release workflow builds and publishes it.

## License

MIT for this project. The bundled Tailscale binaries are BSD-3-Clause; their licence ships in the app as `bin/LICENSE.tailscale`. Tailscale is a trademark of Tailscale Inc.; this project is not affiliated with Tailscale or MustardOS.
