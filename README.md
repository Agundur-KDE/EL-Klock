# EL-Klock

An [Eternal Lands](https://www.eternal-lands.com/) clock for KDE Plasma 6, with Special Day notifications and invasion warnings from [Mercator](https://mercator.holy-eternalland.de/api). No account or personal token is required.

<a href="https://eternal-lands.agundur.de/_resources/pictures/el.mp4"><img src="docs/el-video-poster.jpg" alt="Watch the Eternal Lands video" width="288" height="512"></a>

[Watch the Eternal Lands video (28 seconds)](https://eternal-lands.agundur.de/_resources/pictures/el.mp4)

Eternal Lands is a free-to-play 3D fantasy MMORPG with exploration, harvesting,
crafting, magic and combat. Characters have no fixed classes, so you can develop
the skills you enjoy. EL-Klock brings its game time, Special Days and latest
invasion reports to your KDE desktop.

- Panel: game time with a status icon; click to open details. Vertical panels show the icon and put the time in the tooltip.
- Desktop / popup: game date, current day and description, last invasion report and its age, plus shortcuts to the guild website, dailies and quests.
- Settings: choose individual Special Days from a searchable checklist, toggle invasion warnings and the optional horn sound, seconds and polling interval (default 30 seconds).
- English interface with German translation; day names and reports retain their original game text.

## Preview

<img src="docs/elklock-screenshot.png" alt="EL-Klock popup showing the game clock, its Mercator time source, the last invasion report, and Website, Dailies and Quests shortcuts." width="374" height="445">

The popup shows the game clock with its Mercator time source, the current day,
and the latest invasion report. The bottom row opens the guild website, dailies and quests.

## Install

Download an installable file from [Releases](https://github.com/Agundur-KDE/EL-Klock/releases):

```bash
# Plasma 6: install per user, including the bundled translations
kpackagetool6 --type Plasma/Applet --install elklock-0.2.0.plasmoid
# For subsequent .plasmoid updates use --upgrade instead of --install.

# Debian 13 (Trixie) with Plasma 6: dependencies resolved by apt
sudo apt install ./elklock_0.2.0-1_all.deb
```

Signed OBS packages and updates through Zypper:

Choose the repository for your installed distribution. Add it only once; the same repository provides the other Agundur packages too.

**openSUSE Tumbleweed:**

```bash
sudo zypper ar -f https://download.opensuse.org/repositories/home:/Agundur/openSUSE_Tumbleweed/home:Agundur.repo
sudo zypper --gpg-auto-import-keys ref
sudo zypper in elklock
```

**openSUSE Leap 16.1:**

```bash
sudo zypper ar -f https://download.opensuse.org/repositories/home:/Agundur/16.1/home:Agundur.repo
sudo zypper --gpg-auto-import-keys ref
sudo zypper in elklock
```

**openSUSE Leap 16.0:**

```bash
sudo zypper ar -f https://download.opensuse.org/repositories/home:/Agundur/16.0/home:Agundur.repo
sudo zypper --gpg-auto-import-keys ref
sudo zypper in elklock
```

**openSUSE Slowroll (x86_64):**

```bash
sudo zypper ar -f https://download.opensuse.org/repositories/home:/Agundur/openSUSE_Slowroll/home:Agundur.repo
sudo zypper --gpg-auto-import-keys ref
sudo zypper in elklock
```

Choose one installation method. A per-user widget under
`~/.local/share/plasma/plasmoids/de.agundur.elklock` takes precedence over
an RPM/DEB installation; remove that copy with
`kpackagetool6 --type Plasma/Applet --remove de.agundur.elklock` before switching
to a system package. After an update, log out and back in to reload the widget.

To preview from source:

```bash
plasmoidviewer -a package/
```

For installation without translations:

```bash
kpackagetool6 --type Plasma/Applet --install package/
# After changes:
kpackagetool6 --type Plasma/Applet --upgrade package/
```

For installation including translations:

```bash
cmake -B build -DCMAKE_INSTALL_PREFIX="$HOME/.local"
cmake --build build -j2
cmake --install build
```

Then add **EL-Klock** via Plasma's widget browser. Build dependencies and CI container are inherited from the [Agundur KDE template](https://github.com/Agundur-KDE/KDE-Plasma-Plasmoid-template): CMake, ECM, Qt 6.7+ Quick/Test/QuickTest and KF6 6.10+ Config/I18n/KCMUtils. Runtime also requires the KDE Notifications QML module and Qt Multimedia QML (`qt6-multimedia-imports` on openSUSE).

## Notifications

No Special Days are selected initially. Open settings, check the days you care about and apply. Day names come from the [EL Wiki](https://el-wiki.holy-eternalland.de/index.php?title=Special_Days); Day of Alchemy was also observed in Mercator's history. Matching ignores capitalization, including `Reconstruction day` versus `Reconstruction Day`. This bundled list does not fetch the wiki at runtime.

Starting the widget establishes a silent baseline, even if a selected day or invasion warning already exists. Subsequent changes trigger notifications; repeated samples remain silent. Invasions can be enabled separately. New GIWS reports qualify only if their timestamp is at most 15 minutes old and not more than a minute in the future. A recent report is not proof that an invasion is still running. The widget always shows the report's age and does not turn “in ~10 minutes” into a countdown.

Desktop popups use KDE's standard Plasma Workspace notification event. Its settings and Do Not Disturb apply; EL-Klock does not force critical-priority notifications. The optional **Play a warning sound** setting plays the bundled horn once per accepted new invasion warning; it is off by default and disabled together with invasion alerts. **Test sound** previews it on demand, independently of that checkbox. The horn uses Qt Multimedia and the normal system audio output, independently of Plasma notification muting / Do Not Disturb; mute it with the EL-Klock sound checkbox or the system audio controls. There is no background service: the widget must be loaded in Plasma to monitor events. Each widget instance monitors separately.

## Data and clock behavior

The source is `https://mercator.holy-eternalland.de/botmanagement/elinfo.json`. The documented `/_elday/clock-data` proxy returned zero-filled data during development and is not used. Zero-filled / malformed responses are rejected.

The game clock uses `Gametimestamp` as its sample reference, advances 60 game seconds per 61 real seconds and has a six-game-hour day (6 hours 6 minutes of real time), following the [EL Wiki timekeeping rules](https://el-wiki.holy-eternalland.de/index.php?title=Time_Keeping). At day rollover it waits for a new sample instead of carrying an old day's name forward. After three minutes without fresh source timestamps the clock shows `--:--`, and alarms are suppressed. Last known information remains visible as outdated. Network requests time out after ten seconds and retry at the configured interval.

Invasions use `GIWS_Text` and the absolute millisecond timestamp `GIWS_date_diff`; the field name is misleading. `GIWS_Monsters` is displayed as the reported count rather than used as the only trigger: advance warnings can have a zero count. API availability, accuracy and polling latency limit how quickly alarms arrive. Manual or other invasions not reported by this feed cannot be detected.

Personal-token endpoints (messages, watchlists, account identity) are outside this first version.

## Development and verification

```bash
cmake -B build -DCMAKE_BUILD_TYPE=Debug
cmake --build build -j2
QT_QPA_PLATFORM=offscreen ctest --test-dir build --output-on-failure
qmllint6 package/contents/ui/*.qml
./Messages.sh
```

The Qt Quick tests exercise the actual production parser and alarm rules, including null proxy values, stale and future timestamps, day rollover, selected days, startup, duplicates and old invasion reports. `qmllint` cannot statically resolve Plasma's injected `i18n` context and dynamic KConfig keys; runtime preview is also necessary.

`tools/preview-check.sh` starts a temporary Xvfb display and a source-loaded PlasmoidViewer using temporary isolated configuration. It saves `docs/preview.png` and `docs/config-preview.png`; it does not install the widget or alter the running desktop.

## Release packages

EL-Klock is pure QML. GitHub builds the `.plasmoid` and Debian 13 `.deb` (`all`)
using `tools/build-release.py`. RPMs are built and signed exclusively by
[home:Agundur/elklock on OBS](https://build.opensuse.org/package/show/home:Agundur/elklock)
for openSUSE Tumbleweed (`noarch`), then downloaded into the GitHub release.
RPMs for openSUSE Leap 16.0, Leap 16.1 and Slowroll (x86_64) are also available directly from the OBS repositories above.
All packages compile gettext catalogs and include the invasion sound and
license/provenance notices. Unused C++ examples and build files are excluded.
Runtime Qt/KDE modules are package dependencies; the `.plasmoid` requires
those modules to be installed separately.

Build and test using the same packaging tools as GitHub Actions:

```bash
docker build -f packaging/Dockerfile -t elklock-packaging .
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD:/src" elklock-packaging \
  python3 -m unittest discover -s tests -p 'test_*.py'
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD:/src" elklock-packaging
```

Alternatively, install Python 3, gettext (`msgfmt`) and
`dpkg-deb` locally, then run `python3 tools/build-release.py`.

The **Build release packages** workflow validates package contents on relevant
pull requests. A manual run without `release_tag` only builds test artifacts.
Pushing a tag such as `v0.1.0` (or a manual run with that existing `release_tag`)
submits the tag's exact source archive and the native spec to OBS. The `obs`
job requires repository secrets `OBS_USER` and `OBS_PASSWORD` and the existing
OBS package `home:Agundur/elklock`. The spec compiles catalogs on OBS itself.
Both i586 and x86_64 builds must be published for the submitted source checksum.
The downloaded noarch RPM must match the version, OBS vendor and source checksum
and carry an RPM signature. Dirty, failed, timed-out or stale builds stop publication.
The final job attaches the OBS RPM, `.plasmoid`, `.deb` and common `SHA256SUMS`
to the release. When repairing a release, obsolete RPM assets are removed only
after the replacement has uploaded successfully. Tags must match widget metadata;
only the final release job receives GitHub repository write permission.

CI builds this repository's Dockerfile and runs `bash tools/ci-check.sh` inside
it, including the QML runtime modules needed by the configuration tests.
The optional image publishing workflow uses the dedicated
`ghcr.io/agundur-kde/el-klock-ci` package; test runs do not depend on that publish.

Template findings are collected in [docs/template-improvements.md](docs/template-improvements.md) for a later upstream pass. The template repository is kept as the `template` Git remote. Development repository: [Agundur-KDE/EL-Klock](https://github.com/Agundur-KDE/EL-Klock) (public).
