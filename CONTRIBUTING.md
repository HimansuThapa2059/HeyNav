# Contributing

Bug reports, ideas and pull requests are all welcome. For anything large, open an issue first
so we can agree on the approach.

## Setup

You need macOS 26.5 and Xcode 26.6 or later. There are no dependencies to install.

```sh
make build     # Debug build
make test      # run the test suite
make run       # build and launch the Debug app
make release   # Release build, zipped into dist/
make install   # Release build, installed to /Applications
make dmg       # drag-to-Applications disk image
```

Debug builds use their own bundle identifier, so they keep separate settings and never touch
an installed copy.

## Layout

```
HeyNav/             app sources
HeyNavTests/        unit tests
packaging/          launch agent and the guide included in the .dmg
site/               heynav.vercel.app
```

Both source folders are Xcode synchronized groups: adding a `.swift` file to the folder adds it
to the target.

## Things worth knowing

**Staying in the menu bar.** HeyNav registers a launchd agent
([`LaunchAtLogin.swift`](HeyNav/LaunchAtLogin.swift)) that restarts it if it dies. launchd only
restarts processes it started, so a copy opened by hand hands over to the agent and exits. Debug
builds can't register the agent, so test changes there with `make install`.

**The calendar table.** Bikram Sambat month lengths are published each year rather than derived
from a formula, so `calendarData` in [`NepaliDate.swift`](HeyNav/NepaliDate.swift) is a lookup
table covering BS 2000–2088. Please cite your source when changing or extending it.

**Tests.** They cover dates, settings, decoding and launch decisions, but not the interface.
For visual changes, include a screenshot.

## Pull requests

- Run `make test` first.
- Keep each pull request to one change.
- Add a test when you fix a bug or change behaviour.
- Add a line to [CHANGELOG.md](CHANGELOG.md) if people using the app would notice.
