# HeyNav

**Today's Nepali date, always in your Mac's menu bar.**

![platform](https://img.shields.io/badge/platform-macOS%2026.5%2B-lightgrey)
![license](https://img.shields.io/badge/license-MIT-blue)
![dependencies](https://img.shields.io/badge/dependencies-none-brightgreen)

![HeyNav's menu bar item and popover](site/screenshot.png)

## Why

Online, everything runs on the English date. In Nepal, daily life runs on the Nepali one
(Bikram Sambat), and it's easy to lose track of which day it is. Finding out usually means
searching the web, looking for the calendar on the wall, or installing an app just for that.

If you spend your day in front of a Mac, HeyNav puts the answer where you're already looking.

## Features

- **Today's Nepali date** in the menu bar: `2083 Poush 13`, just `Poush 13`, or `पुष १३`
- **Nepali calendar** for the week or the full month, with English dates underneath
- **Weather** and **air quality** for any city
- **Upcoming meetings** from Calendar, with a Join button for video calls
- **Battery** level, drawn like the macOS one
- Opens at login, and reopens if it crashes or is killed

## Install

Download the [latest release](https://github.com/HimansuThapa2059/HeyNav/releases/latest),
open the `.dmg`, and drag **HeyNav** to Applications.

### First launch

HeyNav isn't signed with an Apple Developer ID, so the first time you open it macOS says:

> Apple could not verify "HeyNav" is free of malware that may harm your Mac or compromise
> your privacy.

It hasn't found anything — it simply can't check an app that has no paid developer account
behind it, and HeyNav is free. The source is in this repository if you'd like to read it,
or [build it yourself](#building).

To open it:

1. Double-click HeyNav, then click **Done** on that dialog. This step matters: it's what
   makes the button in step 3 appear.
2. Open **System Settings → Privacy & Security** and scroll to the **Security** section.
3. Next to *"HeyNav" was blocked to protect your Mac*, click **Open Anyway** and
   authenticate.
4. Click **Open** on the dialog that follows.

Or, from the terminal:

```sh
xattr -dr com.apple.quarantine /Applications/HeyNav.app
```

You need to do this once per download.

### Updating

HeyNav can't update itself. Quit it, replace the app with the new version, then **open it
once**. macOS ties the login item to the exact build, so until you open the new one it won't
start at login. Your settings are kept, though macOS may ask for calendar access again.

## Usage

HeyNav starts with the Nepali date, and the weather and air quality in Kathmandu. Click it for
the full date, this week and your next meeting, or **Show full month** for the calendar.

Change what you see in **Settings**:

- **Date or meeting:** show today's date, your upcoming meeting, or neither.
- **Date format:** eight choices, with or without the year, in English or Nepali letters.
- **Icons:** turn weather, air quality and battery on or off, and drag to reorder them.
- **City:** choose where the weather and air quality come from.

**Keep HeyNav in the menu bar** opens it at login and restarts it if it stops unexpectedly.
**Quit** really quits: it stays closed until you open it or next log in.

Can't see it? Open HeyNav again from Applications and its Settings will appear. If the menu
bar is full, macOS hides items, so turn some off there.

## Requirements

- macOS 26.5 or later
- Xcode 26.6 or later, only to build it yourself

## Privacy

No account, no analytics, no telemetry. HeyNav is sandboxed.

- **Calendar** is optional, and only asked for when you connect it. HeyNav reads upcoming
  events and looks in them for a video call link; nothing from your calendar leaves your Mac.
  macOS has no read-only option, so it asks for full access.
- **Network** is used only for [Open-Meteo](https://open-meteo.com). It receives the
  coordinates of the city in Settings (Kathmandu until you change it) and the text of your city
  searches. HeyNav never asks for your actual location.

## Bikram Sambat conversion

Bikram Sambat month lengths are published by the Nepali calendar authorities rather than
derived by formula, so conversion uses a lookup table.

The bundled table covers **BS 2000–2088** (**AD 1943-04-14 to 2032-04-13**). Dates outside
that range show as `—`. To extend it, add rows to `calendarData` in
[`HeyNav/NepaliDate.swift`](HeyNav/NepaliDate.swift).

## Building

```sh
git clone https://github.com/HimansuThapa2059/HeyNav.git
cd HeyNav
make install
```

That builds HeyNav, copies it to `/Applications` and opens it. An app you build yourself isn't
quarantined, so the first-launch steps don't apply. Run `make` to list the other tasks, and see
[CONTRIBUTING.md](CONTRIBUTING.md) for how the project is laid out.

## Known issues

- No signed or notarized release, so macOS blocks the first launch ([see above](#first-launch)).
- Dates after BS 2088 (April 2032) need new rows in the calendar table.
- Text fields in Settings may not draw an insertion point until the app is activated, a
  limitation of windows owned by an app with no Dock icon.

## Contributing

Issues and pull requests are welcome. Start with [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE).

Weather and air quality data from [Open-Meteo](https://open-meteo.com), licensed
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
