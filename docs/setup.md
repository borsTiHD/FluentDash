# Setup

[Start page](../readme.md) · [Skins](skins.md) · [Customization](customization.md) · **Setup**

[Requirements](#requirements) · [Sensors](#sensors) · [Your hardware](#your-hardware) · [Batteries](#batteries) · [Internet connection](#internet-connection) · [Corsair water cooler](#corsair-water-cooler) · [Updates](#updates) · [Problems](#problems)

## Requirements

[Rainmeter 5](https://www.rainmeter.net/) or newer (tested with 5.0.3 on Windows 11). With Rainmeter 4.5 and older, special characters such as `°` are shown wrong and the size of the skins cannot be changed.

Weather, music, date, notes, network, batteries and most of the RAM skin work without any other program for sensors.

## Sensors

CPU, GPU, drives, cooling and the temperature of the RAM need [LibreHardwareMonitor](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor) with its web server running (Options > Remote Web Server > Run, port 8085). No plugin is needed.

HWiNFO is no longer supported since every PC needed its own sensor IDs for it. If you have used it, install LibreHardwareMonitor instead.

## Your hardware

All skins find their sensors by themselves: CPUs of Intel and AMD, graphics cards of NVIDIA, AMD and Intel, all drives, fans and RAM modules. A value your hardware does not have is shown as `-` or left out.

Names and meaning of the mainboard sensors come from LibreHardwareMonitor. If it does not know your mainboard, the sensors are only numbered. You can correct this and a few other things:

1. Open `UserSettings.inc` in the folder of FrostDash and write the option below `[Variables]`, e.g. `GPU0-PowerLimit=300`.
2. Choose Refresh all in the menu of the Rainmeter tray icon.

| Option | |
| --- | --- |
| `BoardTempNames`, `BoardFanNames` | names of the mainboard sensors in the order of LibreHardwareMonitor, separated by <code>&#124;</code>. `-` hides one, an empty name keeps the original |
| `LHM-MOBO-PUMP-Fan`, `LHM-MOBO-SYS1-Fan` | pump and fan in the CPU skin, if the wrong one is shown. Use the `SensorId` from http://localhost:8085/data.json |
| `PumpRpmFactor` | 0.5 if your mainboard shows twice the speed of the pump |
| `GPUName` | part of the name of the graphics card to show, if you have several |
| `GPU0-PowerLimit` | highest power of the graphics card in watts, only needed for AMD and Intel |
| `CPU-PowerLimit` | highest power of the CPU in watts, top of the graph in the details window |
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

The settings window shows your version at the top. When it opens, it asks GitHub for the latest release. If there is a newer one, a green button opens its page. Nothing is downloaded or installed by itself.

Open the `.rmskin` file of the new release. Your notes and `UserSettings.inc` are kept, but `Variables.inc` is replaced. So put values that you change by hand into `UserSettings.inc`, below `[Variables]`.

## Problems

- **`FrostDash settings` does nothing:** choose Refresh all in the menu of the Rainmeter tray icon once.
- **Temperatures, clocks or fans are missing or 0:** check that LibreHardwareMonitor and its web server are running (http://localhost:8085 opens in the browser), then see [Your hardware](#your-hardware). A `-` means that LibreHardwareMonitor has no such sensor for your hardware.
- **Something else:** open an [issue](https://github.com/borsTiHD/FrostDash/issues).
