# meridian-os &nbsp; [![bluebuild build badge](https://github.com/bradleystevens1994-jpg/meridian-os/actions/workflows/build.yml/badge.svg)](https://github.com/bradleystevens1994-jpg/meridian-os/actions/workflows/build.yml)

See the [BlueBuild docs](https://blue-build.org/how-to/setup/) for quick setup instructions for setting up your own repository based on this template.

After setup, it is recommended you update this README to describe your custom image.

## The Meridian look (2.0 "Dusk Glass", Lagoon palette)

New users on this image get the Meridian desktop by default. Existing users keep their own settings; to switch an existing desktop over, run `plasma-apply-lookandfeel -a org.meridian.desktop --resetLayout` (this rebuilds the taskbar and desktop widgets from the theme's layout).

- **Global Theme** `org.meridian.desktop` (System Settings › Colours & Themes › Global Theme › Meridian): sets everything below and lays out the taskbar and desktop on first login.
- **Taskbar**: two floating glass pills at the bottom: the start button and apps in the centre, and the tray, clock and Show Desktop on the right. Open apps get a short orange line instead of a shaded box.
- **Plasma style** `Meridian`: Breeze-based, with see-through, blurred Lagoon navy (`#0C161E`, 35 %) panels, menus and widget cards. Open apps get a short teal line.
- **Colours**: the `Meridian Lagoon` colour scheme (Breeze Dark recoloured to deep navy-teal) with teal `#14B8A6` as the accent.
- **Frosted windows**: the `MeridianLagoon` Kvantum theme (derived at build time from KvArcDark) makes KDE app windows and menus slightly see-through and blurred. Photo, document and video apps stay solid; title bars stay solid. Switch back any time in System Settings › Colours & Themes › Application Style › Breeze.
- **Icons** `Meridian`: soft-white outline folders, weather and app icons; the only colour is the teal-to-blue arc on the start icon (`meridian-start`). Everything else falls back to Breeze Dark.
- **Wallpaper** `Meridian`: Lagoon, a teal-and-blue glow rising under a starry navy sky, with a glowing sun at the top of the meridian arc, at 1920×1080 and 2560×1440.
- **Desktop widgets**: an analogue clock and Brisbane weather on the left, on glass cards.
- **Lock screen and login screen**: a blurred, darkened copy of the wallpaper (`MeridianBlur`) behind both.
- **Animations**: 25% quicker than KDE's defaults.
- **Night Light**: the screen warms to 4500 K from sunset to sunrise, on Brisbane's times (change the location in System Settings › Night Light).
- **Welcome animation**: while the desktop loads after sign-in, the Meridian arc draws itself, the sun lights up at its peak and "Welcome to Meridian" fades in (System Settings › Colours & Themes › Splash Screen › Meridian).
- **Boot screen**: the Meridian arc and wordmark instead of the Fedora logo on the disk-password screen, on a Meridian-dark background.

## Sound

- **PipeWire quality** (`/etc/pipewire/*.conf.d/60-meridian-audio-quality.conf`): the hardware can switch between 44.1, 48, 88.2 and 96 kHz, so music plays at its own rate instead of being converted, and any conversion that is needed uses resampler quality 10.
- **Easy Effects** (installed per user from Flathub) with two presets, set up in each user's home on first sign-in by `/usr/libexec/meridian-audio-setup`: **Meridian Laptop Speakers** (bass enhancer, 100 Hz high-pass, a small lift at 250 Hz and 3 kHz, autogain to -16 LUFS, limiter at -1 dB) switches on only for the built-in speakers; headphones, Bluetooth and HDMI get **Meridian Flat**. Easy Effects starts hidden at login. Nothing a user already has is overwritten.
- **Bluetooth reconnect**: at sign-in, `/usr/libexec/meridian-bt-reconnect` reconnects paired headphones or speakers that are switched on (it never turns Bluetooth on itself).

## Performance

- **GameMode** is installed. In Steam, set a game's launch options to `gamemoderun %command%` to boost the CPU and GPU while it runs.
- **Faster boot**: `NetworkManager-wait-online` is disabled, so startup no longer waits for Wi-Fi.
- **NumLock** is on from startup, on the login screen and the desktop.
- **Power profiles** switch by themselves: Performance on the charger, Balanced on battery, Power Saver when the battery is low.
- **Monthly tidy-up**: `meridian-flatpak-tidy.timer` (system and per user) removes Flatpak runtimes and extensions that no app uses.
- **Wi-Fi**: `/usr/lib/modprobe.d/meridian-rtw89.conf` turns off the Realtek card's power-saving modes.
- Checked on the HP Laptop 15-fc0xxx: dual-channel DDR4-3200, `amd-pstate-epp` CPU driver, zram swap and TRIM through LUKS are all already working.

## Keeping the image current

The image rebuilds daily (`build.yml`) with the latest Fedora and Universal Blue updates. GitHub pauses scheduled workflows in public repos after 60 days without activity, so `keepalive.yml` makes a small commit on the 1st of each month to keep the daily build running.

The Azen Search bar is a KDE Store widget, so it isn't built in. Install it from Get New Widgets and it fits next to the start button.

## Installation

> [!WARNING]  
> [This is an experimental feature](https://www.fedoraproject.org/wiki/Changes/OstreeNativeContainerStable), try at your own discretion.

To rebase an existing atomic Fedora installation to the latest build:

- First rebase to the unsigned image, to get the proper signing keys and policies installed:
  ```
  bootc switch ghcr.io/bradleystevens1994-jpg/meridian-os:latest
  ```
- Reboot to complete the rebase:
  ```
  systemctl reboot
  ```
- Then rebase to the signed image, like so:
  ```
  bootc switch --enforce-container-sigpolicy ghcr.io/bradleystevens1994-jpg/meridian-os:latest
  ```
- Reboot again to complete the installation
  ```
  systemctl reboot
  ```

The `latest` tag will automatically point to the latest build. That build will still always use the Fedora version specified in `recipe.yml`, so you won't get accidentally updated to the next major version.

## ISO

If build on Fedora Atomic, you can generate an offline ISO with the instructions available [here](https://blue-build.org/how-to/generate-iso/#_top). These ISOs cannot unfortunately be distributed on GitHub for free due to large sizes, so for public projects something else has to be used for hosting.

## Verification

These images are signed with [Sigstore](https://www.sigstore.dev/)'s [cosign](https://github.com/sigstore/cosign). You can verify the signature by downloading the `cosign.pub` file from this repo and running the following command:

```bash
cosign verify --key cosign.pub ghcr.io/bradleystevens1994-jpg/meridian-os
```
