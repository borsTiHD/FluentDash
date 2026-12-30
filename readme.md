Original by: https://github.com/Mazeby/FluentDash  
Adapted to my own needs :)

## Sensors

CPUdash, GPUdash, SSDdash, COOLINGdash and RAMdash (temperature only) can read their sensors from two sources. Set `SensorSource` in `Variables.inc` and refresh the skins:

- `LibreHardwareMonitor`: needs [LibreHardwareMonitor](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor) with its web server running (Options > Remote Web Server > Run, port 8085), no plugin.
- `HWiNFO`: needs HWiNFO with shared memory support enabled and the HWiNFO plugin (`@Resources/RedistrutablePlugin`).

The sensor IDs in `Variables.inc` depend on your hardware. For LibreHardwareMonitor you find them at http://localhost:8085/data.json (`SensorId`). If an ID does not exist, its value stays 0 and the Rainmeter log names it. CPUdash, SSDdash and COOLINGdash find their sensors by themselves with LibreHardwareMonitor. CPUdash adapts to the number and kind of cores of the CPU, SSDdash and COOLINGdash show new drives and fans.

## Batteries

BATTERYdash shows the charge of wireless devices once a minute (`BatteryCheckRate` in `Variables.inc`), new devices appear by themselves:

- Logitech: G HUB has to run.
- Steam Controller: connected with its puck.
- Xbox controller: Windows only knows four steps (empty, low, medium, full).

A gray ring is a device that is switched off or asleep, with its last known value.

## Settings

Right-click any skin and choose `FluentDash settings`. The window turns skins and their parts on or off and changes the background, the update rate, the distances and the limits for yellow and red. Changes are visible at once. If the entry does nothing, choose Refresh all in the menu of the tray icon once.

The window saves your values in `UserSettings.inc`, they replace the ones in `Variables.inc`. Sensor IDs, drives, the ping target and other options for your hardware are only in `Variables.inc`.

## Smaller skins

Parts of most skins can be hidden, e.g. the graph, the top programs or the forecast, on the page `Skins` of the settings. Your choice is saved in `Parts.txt`, delete the file and refresh the skins to show everything again. The details windows always show everything.

## Background

The page `Background` of the settings (or `BackgroundStyle` in `Variables.inc`) sets the background of all skins: `Acrylic` (blurred desktop), `Tinted` (blurred and darkened), `Clear` (darkened, no blur), `Solid`, `Gradient`, `Outline` (only a thin line) or `None`. The colors are `BackgroundColor` and `BackgroundColor2`. The details windows can have another style (`DetailsBackgroundStyle`). After editing `Variables.inc`, refresh all skins (tray icon > Refresh all).

For a style of your own, copy a file in `@Resources/Background/Styles` and use its name as `BackgroundStyle`.

## Arranging

Skins keep a fixed distance: drop a skin near another one or near the edge of the screen and it moves to the right place. If a skin gets smaller or larger, the skins right below it follow. The page `General` of the settings changes the distance or turns it off, so that you can place the skins freely.

## Size

The skins use the zoom of Rainmeter 5: hold Ctrl+Alt, click the skin and drag an edge, or use its context menu (Settings > Zoom). The mouse wheel changes the size of all details windows.
