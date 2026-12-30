# FrostDash

A collection of [Rainmeter](https://www.rainmeter.net/) skins with a frosted glass look: CPU, GPU, RAM, network, drives, cooling, batteries, weather, music, date and notes.

## Based on FluentDash

FrostDash started as an adaptation of **[FluentDash](https://github.com/maze404/FluentDash) by [maze404](https://github.com/maze404)** (formerly Mazeby). Most of it has been rewritten or added since then, but the idea and the look come from there. Thank you for the great work and for sharing it! If you like FrostDash, please have a look at the original too.

It has a name of its own so that nobody mistakes it for the original. FrostDash is not made or supported by maze404, so please report problems with it here and not there.

## Requirements

These skins are made for [Rainmeter 5](https://www.rainmeter.net/) or newer (tested with 5.0.3 on Windows 11). They do not work properly with Rainmeter 4.5 and older: special characters such as `°` are shown wrong, and the size of the skins uses the zoom of Rainmeter 5.

## Installation

Download the `.rmskin` file of the [latest release](https://github.com/borsTiHD/FrostDash/releases/latest) and open it. Rainmeter installs the skins and the plugins they need, then the settings window opens, where you turn on the skins you want.

An update works the same way. Your notes and settings are kept, but `Variables.inc` is replaced. So put values that you change by hand (sensor IDs, drives, ...) into `UserSettings.inc` in the folder of FrostDash, below `[Variables]`. They win over the ones in `Variables.inc`.

## Sensors

CPUdash, GPUdash, SSDdash, COOLINGdash and RAMdash (temperature only) can read their sensors from two sources. Set `SensorSource` in `Variables.inc` and refresh the skins:

- `LibreHardwareMonitor`: needs [LibreHardwareMonitor](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor) with its web server running (Options > Remote Web Server > Run, port 8085), no plugin.
- `HWiNFO`: needs HWiNFO with shared memory support enabled and the HWiNFO plugin (part of the `.rmskin` file, in this repository in `@Resources/RedistrutablePlugin`).

The sensor IDs in `Variables.inc` depend on your hardware. For LibreHardwareMonitor you find them at http://localhost:8085/data.json (`SensorId`). If an ID does not exist, its value stays 0 and the Rainmeter log names it. CPUdash, SSDdash and COOLINGdash find their sensors by themselves with LibreHardwareMonitor. CPUdash adapts to the number and kind of cores of the CPU, SSDdash and COOLINGdash show new drives and fans.

## Batteries

BATTERYdash shows the charge of wireless devices once a minute (`BatteryCheckRate` in `Variables.inc`), new devices appear by themselves:

- Logitech: G HUB has to run.
- Steam Controller: connected with its puck.
- Xbox controller: Windows only knows four steps (empty, low, medium, full).

A gray ring is a device that is switched off or asleep, with its last known value.

## Settings

Right-click any skin and choose `FrostDash settings`. The window turns skins and their parts on or off and changes the background, the graphs, the update rate, the distances and the limits for yellow and red. Changes are visible at once. If the entry does nothing, choose Refresh all in the menu of the tray icon once.

Everything you set, also hidden parts and the place for the weather, is saved in `UserSettings.inc`. Its values replace the ones in `Variables.inc`. Sensor IDs, drives, the ping target and other options for your hardware are only in `Variables.inc`.

## Smaller skins

Parts of most skins can be hidden, e.g. the graph, the top programs or the forecast, on the page `Skins` of the settings. The details windows always show everything.

## Background

The page `Background` of the settings (or `BackgroundStyle` in `Variables.inc`) sets the background of all skins: `Acrylic` (blurred desktop), `Tinted` (blurred and darkened), `Clear` (darkened, no blur), `Solid`, `Gradient`, `Outline` (only a thin line) or `None`. The colors are `BackgroundColor` and `BackgroundColor2`. The details windows can have another style (`DetailsBackgroundStyle`). After editing `Variables.inc`, refresh all skins (tray icon > Refresh all).

`Border` on the same page (`BackgroundCorners` and `BackgroundBorder`) chooses between round corners (`Round`, `Soft` with a smaller shadow, `Small`), where Windows draws a thin line and a shadow on all sides, and square corners with the line on all, none or some of the sides. `Line` (`BackgroundLine` and `BackgroundLineColor`) hides the line or changes its color. Square corners have no shadow with a color, and `Clear` and `Outline` need a color to show single sides.

For a style of your own, copy a file in `@Resources/Background/Styles` and use its name as `BackgroundStyle`.

## Graphs

The page `Graphs` of the settings shows a preview of every style and changes all graphs at once, their history is kept:

- `Area` (default): curves with a filled area and a point at the current value
- `Line`: only the glowing curves
- `Bars`: columns, a second value is a curve
- `Classic`: thin lines with every single value

Below it you choose the colors. For colors of your own, set `GraphColor1`, `GraphColor2` and their `High` variants (for high values) in `UserSettings.inc`. The graphs of cores and temperatures are green, yellow or red instead, depending on your limits.

## Arranging

Skins keep a fixed distance: drop a skin near another one or near the edge of the screen and it moves to the right place. If a skin gets smaller or larger, the skins right below it follow. The page `General` of the settings changes the distance or turns it off, so that you can place the skins freely.

## Size

The skins use the zoom of Rainmeter 5: hold Ctrl+Alt, click the skin and drag an edge, or use its context menu (Settings > Zoom). The mouse wheel changes the size of all details windows.

## Font

The page `General` of the settings changes the font of all skins:

- `Bahnschrift` (default): part of Windows 10 and 11
- `Segoe UI`: Segoe UI Variable, part of Windows 11, missing in Windows 10
- `Inter`, `Inter Display`, `Figtree`: included, you do not have to install them
- `SF Pro`: only listed if you put `SF-Pro-Display-Regular.otf` into `@Resources/Fonts` yourself. Apple does not allow passing it on, so it is not included

For any other installed font, set its name as `Font` in `Variables.inc`, `FontShift` and `FontShiftCenter` to 0 and refresh all skins.

## Releases

For maintainers: `scripts/release.ps1` checks that `main` is clean and pushed, then sets and pushes the next version tag. GitHub builds the `.rmskin` file and publishes the release.

```powershell
.\scripts\release.ps1 patch          # or minor, major, 1.2.3, 1.3.0-beta.1
.\scripts\release.ps1 patch -DryRun  # only the checks
.\scripts\build.ps1 1.2.3            # only build the package, into dist
```

## License

The changes and new skins of this repository are licensed under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) (see `LICENSE`): you may use, change and share them if you name the authors, do not use them commercially and share your changes under the same license.

They are based on [FluentDash](https://github.com/maze404/FluentDash) by maze404 (formerly Mazeby), Copyright (c) 2018 Matthias Binner. The original has an MIT license (see `licenses/FluentDash-original-MIT.txt`), its skins name CC BY-NC-SA 3.0.

Not covered by this license:

- Fonts in `@Resources/Fonts`: Inter, (c) 2016 The Inter Project Authors, and Figtree, (c) 2022 The Figtree Project Authors, both SIL Open Font License 1.1 (see `licenses`)
- `HWiNFO.dll` in `@Resources/RedistrutablePlugin`: Rainmeter plugin for HWiNFO, (c) 2012 Nick Connors
- `FrostedGlass.dll` in `@Resources/RedistrutablePlugin`: Rainmeter plugin [FrostedGlass 1.2.0](https://github.com/KazukiGames82/RmPlugin-FrostedGlass) by KazukiGames82, GNU General Public License 3.0 (see `licenses/FrostedGlass-GPL-3.0.txt`, the source code is in the linked repository), based on [FrostedGlass](https://github.com/TheAzack9/FrostedGlass) by theAzack9 and khanhas
- `@Resources/HWiNFOSharedMemoryViewer.exe`: helper for the sensor IDs of HWiNFO, belongs to its author
- Weather data: [Open-Meteo.com](https://open-meteo.com/) (CC BY 4.0), free for private use
- Postal codes: [zippopotam.us](https://api.zippopotam.us/), data of [GeoNames](https://www.geonames.org/) (CC BY 4.0)
