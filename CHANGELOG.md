# Changelog

Each `## vX.Y.Z` section becomes the notes of that GitHub release.

## v0.2.0

NDS Plus now follows version 0.5.6 of GuardianSoul's
[Nintendo DS core](https://github.com/GuardianSoul/openfpga-NintendoDS)
(commit 788c8fb). GuardianSoul took the Screen Gap, the saves written during
play and the SRAM timing fix from NDS Plus into 0.5.6, so NDS Plus uses the
original's versions of them from now on.

### Added (from the original's 0.5.6)

- **Fog, edge outlines and shadow polygons** in 3D.
- **Faster 3D geometry:** the geometry engine is now about 1.4 times slower
  than a DS's in busy scenes (0.5.5: about 1.7).
- **Picture in Picture:** a Screen Mode that shows the other screen small in
  a corner; Select + L or R moves it, Select + L + R hides it.
- **Touch: Mark Points:** each touch button can get its own fixed spot.
- **Main RAM block writes as synchronous PSRAM bursts**, qualified by
  GuardianSoul on a Pocket with a probe of over a billion words.
- The Pocket's display modes (LCD presets) in the core's video settings.

### Changed

- **Screen Gap is now an option of Screen Mode** ("Show Screen Gap"), as in
  the original, instead of its own checkbox. Set it again once after the
  update.
- **PSRAM burst writes are the original's.** NDS Plus 0.1.0 wrote every
  main RAM write as a synchronous burst and the ARM9's dirty cache lines as
  blocks. 0.5.6 has its own burst controller, measured on a Pocket, that
  writes blocks (the 3D store's records, any client's 8- or 4-word blocks) as
  bursts and single words asynchronously. NDS Plus takes that one; the gain
  of the fork's variant had never been measured.
- **The WiFi register stand-in is back** (the original's default). 0.1.0 had
  removed it to make room for the save write-back; 0.5.6 fits both.

### Notes

- Built with Quartus Prime Lite 23.1.1 on GitHub Actions, as before.

## v0.1.0

First public release of NDS Plus, a fork of GuardianSoul's
[Nintendo DS core for Analogue Pocket](https://github.com/GuardianSoul/openfpga-NintendoDS)
at version 0.5.5. Everything below is relative to that version. The DS itself,
and nearly all of the work in this core, is GuardianSoul's.

### Added

- **Saves reach the SD card while you play.** About a second after a game
  finishes saving, the core writes the save file. Turning the Pocket off
  without quitting through the menu no longer loses the session's saves. The
  save is still written again when you quit.
- **Screen Gap.** A Core Setting that puts a black gap, about as wide as the
  DS's hinge, between the stacked screens. For games that play across both
  screens. Off by default; works in the stacked layout without rotation.

### Changed

- **Main RAM writes are synchronous bursts.** The original writes the
  Pocket's PSRAM one word at a time, asynchronously. NDS Plus writes
  single words and blocks as bursts, and the ARM9's data cache writes a dirty
  line (or its dirty half) back as one block. This targets the slowdowns in
  busy scenes. How much it helps in games has not been measured yet.
- The core installs as `florianalber.NDSPlus` next to the original core and
  shares its BIOS, game and save folders.

### Fixed

- **SRAM timing follows the datasheet.** The Pocket's SRAM is a 55 ns part
  (AS6C2016-55). The original gives it about 38 to 41 ns per access, which
  works on the tested devices but is outside the chip's specification. NDS
  Plus gives it 59.7 ns for reads and writes, for margin across devices and
  temperature. The price: the ARM7's accesses to this memory take about a
  third longer.

### Removed

- **The WiFi register stand-in.** The original keeps a part of the DS's WiFi
  hardware (registers, no radio) so that games which start the WiFi chip see
  it answer. NDS Plus removes it to make room for the save write-back; the
  chip is full. Games now see no WiFi hardware at all. Wireless play never
  worked on the Pocket either way, but a game that checks the WiFi chip can
  behave differently here, for example with a "communication error". If a
  game does that, use the original core for it and please report it.

### Notes

- Built with Quartus Prime Lite 23.1.1 on GitHub Actions. The original is
  built with a different Quartus version and a placement constraint that Lite
  ignores, so the two bitstreams differ beyond the changes above.
- Everything listed under "Pocket limitations" and "Known issues" in the
  README still applies: no save states, no sleep, 3D effects switched off.

### Installation

Download `florianalber.NDSPlus_0.1.0_<date>.zip` below and merge its `Assets/`,
`Cores/` and `Platforms/` folders into the root of the Pocket SD card. Your own
`bios9.bin`, `bios7.bin`, `firmware.bin` and `.nds` games go in
`/Assets/nds/common/`. If the original core is installed, they are already
there, and so are your saves. Back up `Saves/nds/common/` before the first
start.
