# Setup

[Start page](../readme.md) · [Skins](skins.md) · [Customization](customization.md) · **Setup**

[Requirements](#requirements) · [Sensors](#sensors) · [Your hardware](#your-hardware) · [Batteries](#batteries) · [Internet connection](#internet-connection) · [Corsair water cooler](#corsair-water-cooler) · [Updates](#updates) · [Problems](#problems)

## Requirements

[Rainmeter 5](https://www.rainmeter.net/) or newer (tested with 5.0.3 on Windows 11). With Rainmeter 4.5 and older, special characters such as `°` are shown wrong and the size of the skins cannot be changed.

Weather, music, date, notes, network, batteries and most of the RAM skin work without any other program for sensors.

## Sensors

CPU, GPU, drives, cooling and the temperature of the RAM need one of these programs. Choose it on the page `General` of the settings:

- **LibreHardwareMonitor** (default): needs [LibreHardwareMonitor](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor) with its web server running (Options > Remote Web Server > Run, port 8085), no plugin.
- **HWiNFO**: needs HWiNFO with shared memory support enabled. The HWiNFO plugin is part of the `.rmskin` file (in this repository in `@Resources/RedistrutablePlugin`).

## Your hardware

With LibreHardwareMonitor, the CPU, drives and cooling skins find their sensors by themselves. The CPU skin adapts to the cores, new drives and fans appear on their own.

The sensors of the GPU, the RAM modules and the pump, and all sensors of HWiNFO, have an ID that depends on your hardware. The IDs are in `Variables.inc` (`LHM-...` and `HWiNFO-...`). If a value stays 0:

1. Open http://localhost:8085/data.json and look for the `SensorId` of the value.
2. Write it into `UserSettings.inc` in the folder of FrostDash, below `[Variables]`, with the name from `Variables.inc`, e.g. `LHM-GPU0-Temp=/gpu-nvidia/0/temperature/0`.
3. Choose Refresh all in the menu of the Rainmeter tray icon.

These values belong to your hardware, too:

| Option | |
| --- | --- |
| `GPU0-VRAMMemoryTotal` | VRAM of the graphics card in MB |
| `GPU0-PowerLimit` | highest power of the graphics card in watts |
| `CPU-PowerLimit` | highest power of the CPU in watts |
| `PumpRpmFactor` | 1 shows the speed of the pump as the mainboard reports it |
| `BoardTempNames`, `BoardFanNames` | names of the mainboard sensors, `-` hides one |
| `DriveLetters` | drives and their order, e.g. `CEDG`, empty = all fixed drives |

## Batteries

The skin asks your wireless devices once a minute, new devices appear by themselves:

- Logitech: G HUB has to run.
- Steam Controller: connected with its puck.
- Xbox controller: Windows only knows four steps (empty, low, medium, full).

A gray ring is a device that is switched off or asleep, with its last known value.

## Internet connection

With a FRITZ!Box as router, the network skin shows the load of the whole connection. It needs no password, but the FRITZ!Box has to allow status information over UPnP ("Statusinformationen über UPnP übertragen"). With another router it shows the traffic of this PC. You can turn off the FRITZ!Box on the page `General` of the settings.

The ping goes to `PingTarget` in `Variables.inc` (1.1.1.1).

## Corsair water cooler

Only iCUE can read the coolant temperature and the radiator fans. Start sensor logging in iCUE for these values, then set `iCUELogFolder` to the folder of the log and `iCUEDevice` to the beginning of the name of your cooler, e.g. `H150i`. Without a log the cooling skin leaves them out.

## Updates

Open the `.rmskin` file of the new release. Your notes and `UserSettings.inc` are kept, but `Variables.inc` is replaced. So put values that you change by hand into `UserSettings.inc`, below `[Variables]`.

## Problems

- **`FrostDash settings` does nothing:** choose Refresh all in the menu of the Rainmeter tray icon once.
- **Temperatures, clocks or fans are missing or 0:** check that LibreHardwareMonitor and its web server are running (http://localhost:8085 opens in the browser), then see [Your hardware](#your-hardware). The Rainmeter log names every ID that does not exist.
- **Something else:** open an [issue](https://github.com/borsTiHD/FrostDash/issues).
